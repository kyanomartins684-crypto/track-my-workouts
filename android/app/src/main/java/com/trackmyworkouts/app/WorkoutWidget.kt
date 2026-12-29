package com.trackmyworkouts.app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale

/**
 * Stores the latest real saved-workout summary for the home screen widget.
 * No health data and no made-up values: if there are no saved workouts,
 * the widget shows a clean empty state.
 */
object WidgetDataStore {
    private const val PREFS = "tmw_widget"
    private const val KEY_HAS_DATA = "has_data"
    private const val KEY_LABEL = "label"
    private const val KEY_TITLE = "title"
    private const val KEY_DETAIL = "detail"
    private const val KEY_WEEK = "week"

    data class Snapshot(
        val hasData: Boolean,
        val label: String,
        val title: String,
        val detail: String,
        val week: String,
    )

    fun save(context: Context, workouts: List<WorkoutEntity>) {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val sorted = workouts.sortedByDescending { it.dateMs }
        if (sorted.isEmpty()) {
            prefs.edit()
                .putBoolean(KEY_HAS_DATA, false)
                .putString(KEY_LABEL, "LAST WORKOUT")
                .putString(KEY_TITLE, "No workouts yet")
                .putString(KEY_DETAIL, "Open the app and add a workout to see it here.")
                .putString(KEY_WEEK, "")
                .apply()
            return
        }
        val last = sorted.first()
        val date = SimpleDateFormat("EEE, d MMM", Locale.getDefault()).format(Date(last.dateMs))
        val detail = "$date • ${last.durationMinutes} min • ${last.sets.size} sets"
        val weekStart = startOfWeekMs(System.currentTimeMillis())
        val thisWeek = sorted.filter { it.dateMs >= weekStart }
        val minutes = thisWeek.sumOf { it.durationMinutes }
        val weekText = if (thisWeek.isEmpty()) {
            "No workouts this week"
        } else {
            "This week: ${thisWeek.size} workouts • $minutes min"
        }
        prefs.edit()
            .putBoolean(KEY_HAS_DATA, true)
            .putString(KEY_LABEL, "LAST WORKOUT")
            .putString(KEY_TITLE, last.title)
            .putString(KEY_DETAIL, detail)
            .putString(KEY_WEEK, weekText)
            .apply()
    }

    fun read(context: Context): Snapshot {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        return Snapshot(
            hasData = prefs.getBoolean(KEY_HAS_DATA, false),
            label = prefs.getString(KEY_LABEL, "LAST WORKOUT") ?: "LAST WORKOUT",
            title = prefs.getString(KEY_TITLE, "No workouts yet") ?: "No workouts yet",
            detail = prefs.getString(KEY_DETAIL, "Open the app and add a workout to see it here.")
                ?: "Open the app and add a workout to see it here.",
            week = prefs.getString(KEY_WEEK, "") ?: "",
        )
    }

    private fun startOfWeekMs(now: Long): Long {
        val cal = Calendar.getInstance()
        cal.timeInMillis = now
        cal.set(Calendar.HOUR_OF_DAY, 0)
        cal.set(Calendar.MINUTE, 0)
        cal.set(Calendar.SECOND, 0)
        cal.set(Calendar.MILLISECOND, 0)
        val startOfDay = cal.timeInMillis
        return startOfDay - ((cal.get(Calendar.DAY_OF_WEEK) + 5) % 7) * 86_400_000L
    }
}

class WorkoutWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
        updateAll(context)
    }

    companion object {
        fun updateAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context) ?: return
            val ids = manager.getAppWidgetIds(ComponentName(context, WorkoutWidgetProvider::class.java))
            if (ids.isEmpty()) return
            val snapshot = WidgetDataStore.read(context)
            val views = RemoteViews(context.packageName, R.layout.widget_workouts)
            views.setTextViewText(R.id.widget_label, snapshot.label)
            views.setTextViewText(R.id.widget_title, snapshot.title)
            views.setTextViewText(R.id.widget_detail, snapshot.detail)
            views.setTextViewText(R.id.widget_week, snapshot.week)
            val intent = Intent(context, MainActivity::class.java)
            val flags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            val pending = PendingIntent.getActivity(context, 0, intent, flags)
            views.setOnClickPendingIntent(R.id.widget_root, pending)
            manager.updateAppWidget(ids, views)
        }
    }
}
