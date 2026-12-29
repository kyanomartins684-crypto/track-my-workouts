package com.trackmyworkouts.app

import android.content.Context
import androidx.room.Dao
import androidx.room.Database
import androidx.room.Delete
import androidx.room.Entity
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.PrimaryKey
import androidx.room.Query
import androidx.room.Room
import androidx.room.RoomDatabase
import androidx.room.Update
import kotlinx.coroutines.flow.Flow
import org.json.JSONArray
import org.json.JSONObject
import java.util.UUID

data class WorkoutSet(
    val exercise: String,
    val reps: Int,
    val weightKg: Double,
    val rpe: Double,
)

fun encodeSets(sets: List<WorkoutSet>): String {
    val arr = JSONArray()
    for (s in sets) {
        val obj = JSONObject()
        obj.put("exercise", s.exercise)
        obj.put("reps", s.reps)
        obj.put("weightKg", s.weightKg)
        obj.put("rpe", s.rpe)
        arr.put(obj)
    }
    return arr.toString()
}

fun decodeSets(data: String): List<WorkoutSet> {
    if (data.isBlank()) return emptyList()
    return try {
        val arr = JSONArray(data)
        (0 until arr.length()).map { i ->
            val obj = arr.getJSONObject(i)
            WorkoutSet(
                exercise = obj.optString("exercise", "Exercise"),
                reps = obj.optInt("reps", 0),
                weightKg = obj.optDouble("weightKg", 0.0),
                rpe = obj.optDouble("rpe", 0.0),
            )
        }
    } catch (e: Exception) {
        emptyList()
    }
}

@Entity(tableName = "workouts")
data class WorkoutEntity(
    @PrimaryKey(autoGenerate = true) val id: Long = 0,
    val title: String,
    val discipline: String,
    val dateMs: Long,
    val durationMinutes: Int,
    val setsData: String,
    val notes: String = "",
) {
    val sets: List<WorkoutSet> get() = decodeSets(setsData)
    val totalVolumeKg: Double get() = sets.sumOf { it.weightKg * it.reps }
}

@Dao
interface WorkoutDao {
    @Query("SELECT * FROM workouts ORDER BY dateMs DESC")
    fun observeAll(): Flow<List<WorkoutEntity>>

    @Query("SELECT * FROM workouts ORDER BY dateMs DESC")
    suspend fun getAll(): List<WorkoutEntity>

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insert(workout: WorkoutEntity): Long

    @Update
    suspend fun update(workout: WorkoutEntity)

    @Delete
    suspend fun delete(workout: WorkoutEntity)
}

@Database(entities = [WorkoutEntity::class], version = 1, exportSchema = false)
abstract class AppDatabase : RoomDatabase() {
    abstract fun workoutDao(): WorkoutDao
}

object DbProvider {
    @Volatile
    private var instance: AppDatabase? = null

    fun db(context: Context): AppDatabase {
        return instance ?: synchronized(this) {
            instance ?: Room.databaseBuilder(
                context.applicationContext,
                AppDatabase::class.java,
                "trackmyworkouts.db",
            ).build().also { instance = it }
        }
    }
}

object DisciplineList {
    val all = listOf("Strength", "Power", "HIIT", "Cardio", "Mobility")

    fun icon(discipline: String): String = when (discipline) {
        "Strength" -> "dumbbell"
        "Power" -> "bolt"
        "HIIT" -> "flame"
        "Cardio" -> "run"
        "Mobility" -> "self_improvement"
        else -> "fitness_center"
    }
}

fun newWorkoutId(): String = UUID.randomUUID().toString()
