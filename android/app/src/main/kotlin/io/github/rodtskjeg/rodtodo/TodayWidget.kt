package io.github.rodtskjeg.rodtodo

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.os.Bundle
import android.text.format.DateFormat
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale
import org.json.JSONObject

/** Overdue and today's tasks. The app sends them, see home_widget_updater.dart. */
class TodayWidget : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val data = runCatching { JSONObject(widgetData.getString("today", null)!!) }
            .getOrDefault(JSONObject())
        for (id in appWidgetIds) {
            val options = appWidgetManager.getAppWidgetOptions(id)
            appWidgetManager.updateAppWidget(id, build(context, data, options))
        }
    }

    /** Another size has room for more or fewer rows. */
    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) = onUpdate(
        context,
        appWidgetManager,
        intArrayOf(appWidgetId),
        HomeWidgetPlugin.getData(context),
    )

    private fun build(context: Context, data: JSONObject, options: Bundle): RemoteViews {
        // The widget outlives midnight, so it picks today's tasks itself.
        // ISO days compare correctly as text.
        val today = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
        val all = data.optJSONArray("tasks")
        val tasks = (0 until (all?.length() ?: 0))
            .map { all!!.getJSONObject(it) }
            .filter { it.getString("day") <= today }

        val views = RemoteViews(context.packageName, R.layout.today_widget)
        val name = data.optString("title").ifEmpty { context.getString(R.string.widget_name) }
        views.setTextViewText(
            R.id.widget_title,
            if (tasks.isEmpty()) name else "$name · ${tasks.size}",
        )
        views.setViewVisibility(
            R.id.widget_empty,
            if (tasks.isEmpty()) View.VISIBLE else View.GONE,
        )
        views.setTextViewText(
            R.id.widget_empty,
            data.optString("empty").ifEmpty { context.getString(R.string.widget_description) },
        )
        views.removeAllViews(R.id.widget_rows)
        val height = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 110)
        val fontScale = context.resources.configuration.fontScale
        val rows = ((height - 24 - 26 * fontScale) / (26 * fontScale)).toInt().coerceIn(1, 12)
        for (task in tasks.take(rows)) {
            val row = RemoteViews(context.packageName, R.layout.today_widget_row)
            row.setTextViewText(R.id.row_title, task.getString("title"))
            val overdue = task.getString("day") < today
            val minutes = task.optInt("time", -1)
            // Colours stay in the layout, so they follow light and dark mode.
            if (!overdue && minutes >= 0) {
                row.setTextViewText(R.id.row_time, timeText(context, minutes))
            }
            row.setViewVisibility(R.id.row_overdue, if (overdue) View.VISIBLE else View.GONE)
            views.addView(R.id.widget_rows, row)
        }
        views.setOnClickPendingIntent(
            R.id.widget,
            HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java),
        )
        return views
    }

    private fun timeText(context: Context, minutes: Int): String {
        val time = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, minutes / 60)
            set(Calendar.MINUTE, minutes % 60)
        }
        return DateFormat.getTimeFormat(context).format(time.time)
    }
}
