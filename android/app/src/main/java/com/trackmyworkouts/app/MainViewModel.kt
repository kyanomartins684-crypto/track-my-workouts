package com.trackmyworkouts.app

import android.app.Application
import android.content.Context
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import kotlinx.coroutines.launch

class MainViewModel(app: Application) : AndroidViewModel(app) {
    private val dao = DbProvider.db(app).workoutDao()
    private val prefs = app.getSharedPreferences("tmw_prefs", Context.MODE_PRIVATE)

    val workouts = mutableStateListOf<WorkoutEntity>()

    var onboarded by mutableStateOf(prefs.getBoolean("onboarded", false))
    var healthAvailable by mutableStateOf(HealthConnectManager.isAvailable(app))
    var healthGranted by mutableStateOf(false)
    var healthLoading by mutableStateOf(true)
    var summary by mutableStateOf<HealthSummary?>(null)
    var healthMessage by mutableStateOf<String?>(null)

    init {
        viewModelScope.launch {
            dao.observeAll().collect { list ->
                workouts.clear()
                workouts.addAll(list)
                val app = getApplication<Application>()
                WidgetDataStore.save(app, list)
                WorkoutWidgetProvider.updateAll(app)
            }
        }
        refreshHealth()
    }

    fun refreshHealth() {
        viewModelScope.launch {
            healthLoading = true
            val app = getApplication<Application>()
            healthAvailable = HealthConnectManager.isAvailable(app)
            if (!healthAvailable) {
                healthGranted = false
                summary = null
                healthMessage = "Health Connect is not installed on this phone. You can still log workouts manually."
            } else {
                val granted = HealthConnectManager.hasAllPermissions(app)
                healthGranted = granted
                if (granted) {
                    val s = HealthConnectManager.readSummary(app)
                    summary = s
                    healthMessage = if (s == null) {
                        "Could not read Health Connect data. Try again."
                    } else if (s.steps == null && s.sleepHours == null && s.heartRate == null && s.activeKcal == null) {
                        "No health data yet. Add data in Health Connect or log a workout manually."
                    } else {
                        null
                    }
                } else {
                    summary = null
                    healthMessage = "Health Connect permission is off. Allow it to see steps, heart rate, sleep and active energy."
                }
            }
            healthLoading = false
        }
    }

    fun completeOnboarding() {
        prefs.edit().putBoolean("onboarded", true).apply()
        onboarded = true
    }

    fun saveWorkout(entity: WorkoutEntity) {
        viewModelScope.launch {
            if (entity.id == 0L) {
                dao.insert(entity)
            } else {
                dao.update(entity)
            }
        }
    }

    fun deleteWorkout(entity: WorkoutEntity) {
        viewModelScope.launch { dao.delete(entity) }
    }
}
