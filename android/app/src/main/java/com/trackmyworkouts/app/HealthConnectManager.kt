package com.trackmyworkouts.app

import android.content.Context
import androidx.health.connect.client.HealthConnectClient
import androidx.health.connect.client.PermissionController
import androidx.health.connect.client.permission.HealthPermission
import androidx.health.connect.client.records.ActiveCaloriesBurnedRecord
import androidx.health.connect.client.records.HeartRateRecord
import androidx.health.connect.client.records.SleepSessionRecord
import androidx.health.connect.client.records.StepsRecord
import androidx.health.connect.client.request.ReadRecordsRequest
import androidx.health.connect.client.time.TimeRangeFilter
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId
import java.time.temporal.ChronoUnit

data class HealthSummary(
    val steps: Int? = null,
    val sleepHours: Double? = null,
    val heartRate: Int? = null,
    val activeKcal: Double? = null,
)

object HealthConnectManager {
    val permissions: Set<String> = setOf(
        HealthPermission.getReadPermission(StepsRecord::class),
        HealthPermission.getReadPermission(HeartRateRecord::class),
        HealthPermission.getReadPermission(SleepSessionRecord::class),
        HealthPermission.getReadPermission(ActiveCaloriesBurnedRecord::class),
    )

    /** Returns HealthConnectClient.SDK_AVAILABLE, SDK_UNAVAILABLE or SDK_UNAVAILABLE_PROVIDER_UPDATE_REQUIRED. */
    fun sdkStatus(context: Context): Int = HealthConnectClient.getSdkStatus(context)

    fun isAvailable(context: Context): Boolean =
        sdkStatus(context) == HealthConnectClient.SDK_AVAILABLE

    suspend fun hasAllPermissions(context: Context): Boolean {
        if (!isAvailable(context)) return false
        return try {
            val client = HealthConnectClient.getOrCreate(context)
            val granted = client.permissionController.getGrantedPermissions()
            granted.containsAll(permissions)
        } catch (e: Exception) {
            false
        }
    }

    suspend fun readSummary(context: Context): HealthSummary? {
        if (!isAvailable(context)) return null
        return try {
            val client = HealthConnectClient.getOrCreate(context)
            val granted = client.permissionController.getGrantedPermissions()
            val zone = ZoneId.systemDefault()
            val now = Instant.now()
            val startOfDay = LocalDate.now(zone).atStartOfDay(zone).toInstant()
            val last24h = now.minus(24, ChronoUnit.HOURS)

            val steps = if (granted.contains(HealthPermission.getReadPermission(StepsRecord::class))) {
                try {
                    val res = client.readRecords(
                        ReadRecordsRequest(
                            recordType = StepsRecord::class,
                            timeRangeFilter = TimeRangeFilter.between(startOfDay, now),
                        ),
                    )
                    res.records.sumOf { it.count }.toInt()
                } catch (e: Exception) {
                    null
                }
            } else null

            val heartRate = if (granted.contains(HealthPermission.getReadPermission(HeartRateRecord::class))) {
                try {
                    val res = client.readRecords(
                        ReadRecordsRequest(
                            recordType = HeartRateRecord::class,
                            timeRangeFilter = TimeRangeFilter.between(last24h, now),
                        ),
                    )
                    res.records.flatMap { it.samples }.maxByOrNull { it.time }?.beatsPerMinute?.toInt()
                } catch (e: Exception) {
                    null
                }
            } else null

            val sleepHours = if (granted.contains(HealthPermission.getReadPermission(SleepSessionRecord::class))) {
                try {
                    val res = client.readRecords(
                        ReadRecordsRequest(
                            recordType = SleepSessionRecord::class,
                            timeRangeFilter = TimeRangeFilter.between(now.minus(36, ChronoUnit.HOURS), now),
                        ),
                    )
                    val seconds = res.records.sumOf {
                        ChronoUnit.SECONDS.between(it.startTime, it.endTime)
                    }
                    if (seconds > 0) seconds / 3600.0 else null
                } catch (e: Exception) {
                    null
                }
            } else null

            val kcal = if (granted.contains(HealthPermission.getReadPermission(ActiveCaloriesBurnedRecord::class))) {
                try {
                    val res = client.readRecords(
                        ReadRecordsRequest(
                            recordType = ActiveCaloriesBurnedRecord::class,
                            timeRangeFilter = TimeRangeFilter.between(startOfDay, now),
                        ),
                    )
                    res.records.sumOf { it.energy.inKilocalories }
                } catch (e: Exception) {
                    null
                }
            } else null

            HealthSummary(steps = steps, sleepHours = sleepHours, heartRate = heartRate, activeKcal = kcal)
        } catch (e: Exception) {
            null
        }
    }

    fun requestContract() = PermissionController.createRequestPermissionResultContract()
}
