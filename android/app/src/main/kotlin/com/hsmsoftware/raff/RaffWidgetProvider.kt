package com.hsmsoftware.raff

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

class RaffWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.raff_widget).apply {
                setTextViewText(
                    R.id.widget_book,
                    widgetData.getString("current_book", "Raff — رفّ")
                )
                setTextViewText(
                    R.id.widget_goal,
                    widgetData.getString("goal_text", "")
                )
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
