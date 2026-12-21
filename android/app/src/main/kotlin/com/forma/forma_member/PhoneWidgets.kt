package com.forma.forma_member

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.RectF
import android.graphics.Typeface
import android.graphics.drawable.Drawable
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import org.json.JSONObject

/** What every home-screen widget shares: drawn again on each update and on each resize. */
abstract class PhoneWidget : AppWidgetProvider() {
    /** Every field, always: Android applies these over the views already on screen. */
    protected abstract fun views(context: Context, options: Bundle): RemoteViews

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) =
        ids.forEach { manager.updateAppWidget(it, views(context, manager.getAppWidgetOptions(it))) }

    override fun onAppWidgetOptionsChanged(context: Context, manager: AppWidgetManager, id: Int, options: Bundle) =
        manager.updateAppWidget(id, views(context, options))
}

/** Opens the app; with a [section], at that screen (home_shell.dart). */
fun openApp(context: Context, section: String? = null): PendingIntent {
    if (section != null) {
        val open = Intent(context, MainActivity::class.java)
            .setAction("com.forma.forma_member.OPEN_$section")
            .putExtra(MainActivity.SECTION, section)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        return PendingIntent.getActivity(context, 0, open, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
    }
    val open = Intent(context, MainActivity::class.java)
        .setAction(Intent.ACTION_MAIN)
        .addCategory(Intent.CATEGORY_LAUNCHER)
        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
    return PendingIntent.getActivity(context, 0, open, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
}

/** A widget showing one part of what lib/core/phone_widget.dart saved: its content, or its "empty" text. */
abstract class PartWidget(private val key: String, private val layout: Int) : PhoneWidget() {
    /** [part] is null when there is nothing to show; [message] then says why. */
    protected abstract fun fill(context: Context, views: RemoteViews, part: JSONObject?, message: String, look: Look)

    protected class Look(val color: Int, val ink: Int, val accent: Int, val rtl: Boolean)

    override fun views(context: Context, options: Bundle): RemoteViews {
        val saved = FormaWidget.prefs(context)
        val part = JSONObject(saved.getString(key, "{}")!!)
        fun color(name: String, fallback: String) = Color.parseColor(part.optString(name, fallback))
        // The app's language can differ from the phone's.
        val rtl = saved.getString("look", null)?.let { JSONObject(it).getBoolean("rtl") }
            ?: (context.resources.configuration.layoutDirection == View.LAYOUT_DIRECTION_RTL)
        val dark = this is PackageWidget
        val look = Look(
            color("color", if (dark) "#142843" else "#FFFFFF"),
            color("ink", if (dark) "#FFFFFF" else "#142843"),
            color("accent", "#142843"),
            rtl,
        )
        val views = RemoteViews(context.packageName, layout)
        views.setOnClickPendingIntent(android.R.id.background, openApp(context))
        views.setInt(android.R.id.background, "setLayoutDirection", if (rtl) View.LAYOUT_DIRECTION_RTL else View.LAYOUT_DIRECTION_LTR)
        views.setInt(R.id.widget_color, "setColorFilter", look.color)
        val message = part.optString("empty")
        val content = part.takeIf { it.length() > 0 && message.isEmpty() }
        fill(context, views, content, message.ifEmpty { context.getString(R.string.widget_open) }, look)
        return views
    }

    protected fun faint(color: Int) = Color.argb(48, Color.red(color), Color.green(color), Color.blue(color))

    protected fun bar(full: Float, look: Look): Bitmap {
        val (width, height) = 600f to 16f
        val bitmap = Bitmap.createBitmap(width.toInt(), height.toInt(), Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        if (look.rtl) canvas.scale(-1f, 1f, width / 2, 0f)
        val paint = Paint(Paint.ANTI_ALIAS_FLAG)
        canvas.drawRoundRect(0f, 0f, width, height, height / 2, height / 2, paint.apply { color = faint(look.ink) })
        canvas.drawRoundRect(0f, 0f, width * full, height, height / 2, height / 2, paint.apply { color = look.accent })
        return bitmap
    }

    /** [goal] 0: unlimited check-ins, so a full ring and just the count. The number is drawn in, so it scales with the ring; an [icon] takes its place, a [label] goes under it. */
    protected fun ring(count: Int, goal: Int, look: Look, icon: Drawable? = null, label: String = ""): Bitmap {
        val size = 360f
        val stroke = 34f
        val bitmap = Bitmap.createBitmap(size.toInt(), size.toInt(), Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val line = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE
            strokeWidth = stroke
            strokeCap = Paint.Cap.ROUND
        }
        val arc = RectF(stroke / 2, stroke / 2, size - stroke / 2, size - stroke / 2)
        canvas.drawOval(arc, line.apply { color = faint(look.ink) })
        val part = if (goal == 0) 1f else (count.toFloat() / goal).coerceAtMost(1f)
        if (part > 0) canvas.drawArc(arc, -90f, 360 * part, false, line.apply { color = look.accent })

        if (icon != null) {
            icon.mutate().setTint(look.ink)
            icon.setBounds(100, 100, 260, 260)
            icon.draw(canvas)
            return bitmap
        }
        val number = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = look.ink
            typeface = Typeface.DEFAULT_BOLD
            textSize = 130f
        }
        val of = Paint(number).apply { textSize = 56f; alpha = 180 }
        val ofText = if (goal == 0) "" else "/$goal"
        val start = (size - number.measureText("$count") - of.measureText(ofText)) / 2
        val base = size / 2 - (number.ascent() + number.descent()) / 2 - if (label.isEmpty()) 0f else 22f
        canvas.drawText("$count", start, base, number)
        canvas.drawText(ofText, start + number.measureText("$count"), base, of)
        val under = Paint(number).apply { textSize = 38f; textAlign = Paint.Align.CENTER }
        under.textSize *= (220f / under.measureText(label).coerceAtLeast(1f)).coerceAtMost(1f)
        canvas.drawText(label, size / 2, base + 58f, under)
        return bitmap
    }
}

/** The check-in QR on white in every gym, so any scanner reads it. */
class PassWidget : PartWidget("pass", R.layout.pass_widget) {
    override fun fill(context: Context, views: RemoteViews, part: JSONObject?, message: String, look: Look) {
        views.setTextColor(R.id.pass_text, look.ink)
        // The marks around it keep "#1042" left to right in Arabic too.
        views.setTextViewText(R.id.pass_text, part?.let { "\u2066${it.getString("code")}\u2069" } ?: message)
        views.setContentDescription(R.id.pass_text, part?.let { "${it.getString("label")}, ${it.getString("code")}" } ?: message)
        if (part == null) {
            views.setImageViewResource(R.id.pass_qr, R.drawable.ic_widget_qr)
        } else {
            views.setImageViewBitmap(R.id.pass_qr, qr(part.getJSONArray("rows").let { r -> List(r.length(), r::getString) }, look.ink))
        }
    }

    private fun qr(rows: List<String>, ink: Int): Bitmap {
        val dot = 16
        val bitmap = Bitmap.createBitmap(rows.size * dot, rows.size * dot, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val paint = Paint().apply { color = ink }
        rows.forEachIndexed { y, row ->
            row.forEachIndexed { x, module ->
                if (module == '1') {
                    canvas.drawRect(x * dot.toFloat(), y * dot.toFloat(), (x + 1) * dot.toFloat(), (y + 1) * dot.toFloat(), paint)
                }
            }
        }
        return bitmap
    }
}

/** Visits this month in a ring, on a light card. */
class MonthWidget : PartWidget("month", R.layout.month_widget) {
    override fun fill(context: Context, views: RemoteViews, part: JSONObject?, message: String, look: Look) {
        views.setTextColor(R.id.month_text, look.ink)
        views.setTextViewText(R.id.month_text, part?.getString("label") ?: message)
        if (part == null) {
            views.setContentDescription(R.id.month_text, message)
            views.setImageViewResource(R.id.month_ring, R.drawable.ic_widget_ring)
            return
        }
        // A new month started since the app was last open.
        val count = if (part.getLong("until") > System.currentTimeMillis()) part.getInt("count") else 0
        views.setContentDescription(R.id.month_text, "$count ${part.getString("label")}")
        views.setImageViewBitmap(R.id.month_ring, ring(count, part.getInt("goal"), look))
    }
}

/** Sessions and days left with a bar, on the app's dark bar colour. */
class PackageWidget : PartWidget("package", R.layout.package_widget) {
    override fun fill(context: Context, views: RemoteViews, part: JSONObject?, message: String, look: Look) {
        for (id in intArrayOf(
            R.id.package_name, R.id.package_sessions_value, R.id.package_sessions_label,
            R.id.package_days_value, R.id.package_days_label, R.id.package_detail,
        )) {
            views.setTextColor(id, look.ink)
        }
        val limit = part?.optInt("limit") ?: 0
        val end = part?.optLong("end") ?: 0
        val left = (end - System.currentTimeMillis()).coerceAtLeast(0)
        views.setTextViewText(R.id.package_name, part?.getString("name") ?: context.getString(R.string.widget_package_name))
        views.setTextViewText(R.id.package_detail, part?.getString("detail") ?: message)
        views.setTextViewText(R.id.package_sessions_value, "${part?.optInt("left") ?: 0}/$limit")
        views.setTextViewText(R.id.package_sessions_label, part?.optString("leftLabel").orEmpty())
        // Whole hours, then days rounded up: the same count as daysLeft in the app.
        views.setTextViewText(R.id.package_days_value, "${(left / 3_600_000 + 23) / 24}")
        views.setTextViewText(R.id.package_days_label, part?.optString("daysLabel").orEmpty())
        fun show(id: Int, on: Boolean) = views.setViewVisibility(id, if (on) View.VISIBLE else View.GONE)
        show(R.id.package_sessions, limit > 0)
        show(R.id.package_days, end > 0)
        show(R.id.package_stats, limit > 0 || end > 0)
        show(R.id.package_bar, limit > 0 || end > 0)
        val full = if (limit > 0) {
            part!!.getInt("left").toFloat() / limit
        } else {
            left.toFloat() / (end - (part?.optLong("start") ?: 0)).coerceAtLeast(1)
        }
        views.setImageViewBitmap(R.id.package_bar, bar(full.coerceIn(0f, 1f), look))
    }
}

/** Today's workout from the coach's plan: the sets done in a ring and the days ahead, on the gym's gradient. A tap opens it. */
class WorkoutWidget : PartWidget("workout", R.layout.workout_widget) {
    /** The days ahead need room: 0 when the launcher does not say. */
    override fun views(context: Context, options: Bundle): RemoteViews = super.views(context, options).apply {
        val height = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT)
        if (height in 1 until 130) setViewVisibility(R.id.workout_week, View.GONE)
    }

    override fun fill(context: Context, views: RemoteViews, part: JSONObject?, message: String, look: Look) {
        views.setOnClickPendingIntent(android.R.id.background, openApp(context, "workout"))
        for (id in intArrayOf(R.id.workout_label, R.id.workout_name, R.id.workout_detail)) {
            views.setTextColor(id, look.ink)
        }
        views.setInt(R.id.workout_glow, "setColorFilter", part?.let { Color.parseColor(it.optString("glow", "#142843")) } ?: look.color)
        val days = part?.getJSONArray("days")?.let { (0 until it.length()).map(it::getJSONObject) }.orEmpty()
            .filter { it.getLong("until") > System.currentTimeMillis() }
        val day = days.firstOrNull()
        val title = part?.getString("label") ?: context.getString(R.string.widget_workout_name)
        // Nothing to name: the title takes the big line.
        views.setTextViewText(R.id.workout_label, if (day != null) title else "")
        views.setTextViewText(R.id.workout_name, day?.getString("name") ?: title)
        views.setTextViewText(R.id.workout_detail, day?.getString("detail") ?: part?.getString("stale") ?: message)
        val total = day?.getInt("total") ?: 0
        val done = day?.getInt("done") ?: 0
        val sets = part?.optString("setsLabel").orEmpty()
        views.setContentDescription(R.id.workout_ring, if (total > 0) "$done/$total $sets" else "")
        fun show(id: Int, on: Boolean) = views.setViewVisibility(id, if (on) View.VISIBLE else View.GONE)
        show(R.id.workout_label, day != null)
        show(R.id.workout_week, days.size > 1)
        val icon = when {
            day?.optBoolean("rest") == true -> R.drawable.ic_widget_moon
            total == 0 -> R.drawable.ic_widget_workout
            done == total -> R.drawable.ic_widget_check
            else -> null
        }
        views.setImageViewBitmap(R.id.workout_ring, ring(done, total.coerceAtLeast(1), look, icon?.let(context::getDrawable), sets))
        views.setImageViewBitmap(R.id.workout_week, week(days, look))
    }

    /** A circle per day from today on: today solid, training days tinted, rest days just the letter. */
    private fun week(days: List<JSONObject>, look: Look): Bitmap {
        val (size, step) = 64f to 86f
        val width = step * 6 + size
        val bitmap = Bitmap.createBitmap(width.toInt(), size.toInt(), Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val fill = Paint(Paint.ANTI_ALIAS_FLAG)
        val letter = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            textSize = 32f
            typeface = Typeface.DEFAULT_BOLD
            textAlign = Paint.Align.CENTER
        }
        val base = size / 2 - (letter.ascent() + letter.descent()) / 2
        days.forEachIndexed { i, day ->
            val x = (size / 2 + i * step).let { if (look.rtl) width - it else it }
            if (i == 0 || !day.optBoolean("rest")) {
                canvas.drawCircle(x, size / 2, size / 2, fill.apply { color = if (i == 0) look.ink else faint(look.ink) })
            }
            canvas.drawText(day.optString("day"), x, base, letter.apply { color = if (i == 0) look.color else look.ink })
        }
        return bitmap
    }
}

/** Buttons straight to a screen of the app: check-in QR, scan a class, book, workout. */
class ActionsWidget : PartWidget("actions", R.layout.actions_widget) {
    override fun fill(context: Context, views: RemoteViews, part: JSONObject?, message: String, look: Look) {
        views.setTextColor(R.id.actions_message, look.ink)
        views.setTextViewText(R.id.actions_message, message)
        views.setViewVisibility(R.id.actions_message, if (part == null) View.VISIBLE else View.GONE)
        views.removeAllViews(R.id.actions_row)
        val items = part?.getJSONArray("items") ?: return
        for (i in 0 until items.length()) {
            val item = items.getJSONObject(i)
            val section = item.getString("section")
            val button = RemoteViews(context.packageName, R.layout.action_button)
            button.setInt(R.id.action_circle, "setColorFilter", look.accent)
            button.setInt(R.id.action_icon, "setColorFilter", Color.parseColor(part.getString("onAccent")))
            button.setImageViewResource(
                R.id.action_icon,
                when (section) {
                    "qr" -> R.drawable.ic_widget_qr
                    "scan" -> R.drawable.ic_widget_scan
                    "schedule" -> R.drawable.ic_widget_book
                    else -> R.drawable.ic_widget_workout
                },
            )
            button.setTextViewText(R.id.action_label, item.getString("label"))
            button.setTextColor(R.id.action_label, look.ink)
            button.setOnClickPendingIntent(R.id.action_button, openApp(context, section))
            views.addView(R.id.actions_row, button)
        }
    }
}
