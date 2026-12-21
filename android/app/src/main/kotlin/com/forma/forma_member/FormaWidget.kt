package com.forma.forma_member

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.graphics.Color
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import org.json.JSONArray
import org.json.JSONObject

/**
 * The first home-screen widget (the others are in PhoneWidgets.kt): the next class and the week streak, in the gym's colour. The app
 * (lib/core/phone_widget.dart) saves finished words and the time each stops being true.
 */
class FormaWidget : PhoneWidget() {
    override fun views(context: Context, options: Bundle) = nextClass(context, options)

    companion object {
        fun prefs(context: Context) = context.getSharedPreferences("forma_widget", Context.MODE_PRIVATE)

        fun save(context: Context, parts: Map<String, String>) {
            prefs(context).edit().apply { parts.forEach { (key, value) -> putString(key, value) } }.apply()
            refresh(context)
        }

        fun clear(context: Context) {
            prefs(context).edit().clear().apply()
            refresh(context)
        }

        private fun refresh(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            for (widget in listOf(FormaWidget(), PassWidget(), MonthWidget(), PackageWidget(), WorkoutWidget(), ActionsWidget())) {
                widget.onUpdate(context, manager, manager.getAppWidgetIds(ComponentName(context, widget.javaClass)))
            }
        }

        /**
         * Every field, not just the layout's defaults: Android applies an update over the views already
         * on screen, so a field left out would keep the last member's text.
         */
        private fun signedOut(context: Context) = JSONObject()
            .put("gym", "Forma")
            .put("color", "#142843")
            .put("ink", "#FFFFFF")
            .put("rtl", context.resources.configuration.layoutDirection == View.LAYOUT_DIRECTION_RTL)
            .put("emptyTitle", context.getString(R.string.widget_name))
            .put("emptyHint", context.getString(R.string.widget_signed_out))
            .put("startStreak", "")

        private fun nextClass(context: Context, options: Bundle): RemoteViews {
            val views = RemoteViews(context.packageName, R.layout.forma_widget)
            views.setOnClickPendingIntent(android.R.id.background, openApp(context))
            val saved = prefs(context)
            val now = System.currentTimeMillis()
            val look = saved.getString("look", null)?.let(::JSONObject) ?: signedOut(context)
            val classes = JSONArray(saved.getString("classes", "[]"))
            val next = (0 until classes.length()).map(classes::getJSONObject).firstOrNull { it.getLong("until") > now }
            val streak = JSONObject(saved.getString("streak", "{}")!!)
            val streakText = if (streak.optLong("until") > now) streak.getString("text") else look.getString("startStreak")

            val ink = Color.parseColor(look.getString("ink"))
            views.setInt(R.id.widget_color, "setColorFilter", Color.parseColor(look.getString("color")))
            views.setInt(R.id.widget_flame, "setColorFilter", ink)
            for (id in intArrayOf(R.id.widget_gym, R.id.widget_title, R.id.widget_detail, R.id.widget_streak_text)) {
                views.setTextColor(id, ink)
            }
            // The app's language can differ from the phone's.
            views.setInt(
                android.R.id.background,
                "setLayoutDirection",
                if (look.getBoolean("rtl")) View.LAYOUT_DIRECTION_RTL else View.LAYOUT_DIRECTION_LTR,
            )
            // A long class name takes a second line where the widget is tall enough for it.
            val tall = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT) >= 150
            views.setInt(R.id.widget_title, "setMaxLines", if (tall) 2 else 1)
            val gym = look.getString("gym")
            views.setTextViewText(R.id.widget_gym, if (next != null) "${look.getString("nextClass")} · $gym" else gym)
            views.setTextViewText(R.id.widget_title, next?.getString("name") ?: look.getString("emptyTitle"))
            views.setTextViewText(R.id.widget_detail, next?.getString("when") ?: look.getString("emptyHint"))
            views.setTextViewText(R.id.widget_streak_text, streakText)
            views.setViewVisibility(R.id.widget_streak, if (streakText.isEmpty()) View.GONE else View.VISIBLE)
            return views
        }
    }
}
