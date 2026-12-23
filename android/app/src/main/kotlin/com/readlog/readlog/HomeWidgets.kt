package com.readlog.readlog

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.RectF
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import java.util.Calendar
import java.util.Locale
import org.json.JSONObject

const val EXTRA_WIDGET_ROUTE = "readlog.widget.route"

// Color de acento del texto principal de cada widget de texto.
private val ACCENT_QUOTE = 0xFFFFD54F.toInt()
private val ACCENT_TIMER = 0xFFBA68C8.toInt()
private val ACCENT_PROGRESS = 0xFF4FC3F7.toInt()
private val ACCENT_GOAL = 0xFF66BB6A.toInt()
private val ACCENT_DAY_READ = 0xFFFF9600.toInt()

// Colores de los lomos en el modo "Lomos" de la estantería.
private val SPINE_COLORS = intArrayOf(
    0xFF5C6BC0.toInt(),
    0xFF26A69A.toInt(),
    0xFFEF6C00.toInt(),
    0xFF8E24AA.toInt(),
)

/** Base común: lee los datos guardados por la app y redibuja el widget. */
abstract class ReadlogWidget : AppWidgetProvider() {
    /** Clave de este widget dentro de los datos. */
    protected abstract val key: String

    protected abstract fun render(context: Context, data: JSONObject): RemoteViews

    /** Variante que conoce el id del widget (para los que se configuran uno a uno). */
    protected open fun render(
        context: Context,
        data: JSONObject,
        appWidgetId: Int,
    ): RemoteViews = render(context, data)

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val saved = HomeWidgets.load(context)?.optJSONObject(key)
        for (id in ids) {
            val views = if (saved == null) {
                RemoteViews(context.packageName, R.layout.widget_text).apply {
                    setTextViewText(R.id.widget_title, context.getString(R.string.app_widget_name))
                    setTextViewText(R.id.widget_value, context.getString(R.string.widget_open_app))
                    setViewVisibility(R.id.widget_detail, View.GONE)
                    setViewVisibility(R.id.widget_bar, View.GONE)
                    open(context, this, R.id.widget_root, "/library")
                }
            } else {
                render(context, saved, id)
            }
            HomeWidgets.applyBackground(context, views)
            manager.updateAppWidget(id, views)
        }
    }

    /** Abre la app en [route] al tocar [viewId]. */
    protected fun open(
        context: Context,
        views: RemoteViews,
        viewId: Int,
        route: String,
        salt: Int = 0,
    ) {
        val intent = Intent(context, MainActivity::class.java)
            .setAction(Intent.ACTION_MAIN)
            .addCategory(Intent.CATEGORY_LAUNCHER)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
            .putExtra(EXTRA_WIDGET_ROUTE, route)
        val pending = PendingIntent.getActivity(
            context,
            "$key:$viewId:$salt".hashCode(),
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        views.setOnClickPendingIntent(viewId, pending)
    }

    /** Título, texto principal, detalle opcional y barra opcional. */
    protected fun textViews(
        context: Context,
        title: String,
        value: String,
        detail: String,
        percent: Int?,
        route: String,
        valueColor: Int? = null,
    ): RemoteViews = RemoteViews(context.packageName, R.layout.widget_text).apply {
        setTextViewText(R.id.widget_title, title)
        setTextViewText(R.id.widget_value, value)
        if (valueColor != null) setTextColor(R.id.widget_value, valueColor)
        setTextViewText(R.id.widget_detail, detail)
        setViewVisibility(R.id.widget_detail, if (detail.isEmpty()) View.GONE else View.VISIBLE)
        setViewVisibility(R.id.widget_bar, if (percent == null) View.GONE else View.VISIBLE)
        if (percent != null) setProgressBar(R.id.widget_bar, 100, percent, false)
        open(context, this, R.id.widget_root, route)
    }
}

object HomeWidgets {
    private const val PREFS = "readlog_widgets"
    private const val DATA = "data"
    private const val UI_PREFS = "ui_prefs"
    private const val ALARM_REQ = 2100

    private val providers = listOf(
        ShelfWidget::class.java,
        QuoteWidget::class.java,
        TimerWidget::class.java,
        ProgressWidget::class.java,
        GoalWidget::class.java,
        StreakWidget::class.java,
        CalendarWidget::class.java,
    )

    fun save(context: Context, json: String) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit().putString(DATA, json).apply()
        refreshAll(context)
        scheduleStreakRiskAlarm(context)
    }

    fun refreshAll(context: Context) {
        val manager = AppWidgetManager.getInstance(context)
        for (provider in providers) {
            val ids = manager.getAppWidgetIds(ComponentName(context, provider))
            if (ids.isEmpty()) continue
            context.sendBroadcast(
                Intent(context, provider)
                    .setAction(AppWidgetManager.ACTION_APPWIDGET_UPDATE)
                    .putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids),
            )
        }
    }

    fun timerWidgetIds(context: Context): IntArray =
        AppWidgetManager.getInstance(context)
            .getAppWidgetIds(ComponentName(context, TimerWidget::class.java))

    fun loadPrefsJson(context: Context): String? =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString(UI_PREFS, null)

    fun savePrefsJson(context: Context, json: String) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit().putString(UI_PREFS, json).apply()
        refreshAll(context)
    }

    fun loadPrefs(context: Context): JSONObject {
        val raw = loadPrefsJson(context) ?: return JSONObject()
        return try {
            JSONObject(raw)
        } catch (_: Exception) {
            JSONObject()
        }
    }

    fun isDiscreet(context: Context): Boolean =
        loadPrefs(context).optBoolean("discreet", false)

    fun isCompact(context: Context): Boolean =
        loadPrefs(context).optBoolean("compact", false)

    fun isDark(context: Context): Boolean {
        val theme = loadPrefs(context).optString("theme", "system")
        val isNight = (context.resources.configuration.uiMode and
            android.content.res.Configuration.UI_MODE_NIGHT_MASK) ==
            android.content.res.Configuration.UI_MODE_NIGHT_YES
        return when (theme) {
            "dark" -> true
            "light" -> false
            else -> isNight
        }
    }

    /** Aplica opacidad, tema (system/dark/light) al fondo del widget. */
    fun applyBackground(context: Context, views: RemoteViews) {
        val prefs = loadPrefs(context)
        val opacity = prefs.optDouble("opacity", 0.92).coerceIn(0.2, 1.0)
        val dark = isDark(context)
        val baseRgb = if (dark) 0x161922 else 0xF5F6FA
        val alpha = (opacity * 255).toInt().coerceIn(51, 255)
        val color = (alpha shl 24) or baseRgb
        views.setInt(R.id.widget_root, "setBackgroundColor", color)

        val primaryText = if (dark) 0xFFF3F4F6.toInt() else 0xFF1A1D24.toInt()
        val mutedText = if (dark) 0xFF9CA3AF.toInt() else 0xFF525866.toInt()
        val accentText = if (dark) 0xFF7CB8FF.toInt() else 0xFF1D4ED8.toInt()
        for (id in listOf(
            R.id.widget_value,
            R.id.progress_title,
            R.id.goal_value,
            R.id.goal_books_num,
            R.id.goal_pages_num,
            R.id.goal_minutes_num,
            R.id.timer_title,
        )) {
            views.setTextColor(id, primaryText)
        }
        for (id in listOf(
            R.id.widget_detail,
            R.id.progress_author,
            R.id.timer_author,
        )) {
            views.setTextColor(id, mutedText)
        }
        for (id in listOf(
            R.id.widget_title,
            R.id.streak_title,
            R.id.goal_title,
        )) {
            views.setTextColor(id, accentText)
        }
    }

    /** Programa una alarma local diaria a las 21:00 para actualizar la racha. */
    fun scheduleStreakRiskAlarm(context: Context) {
        val alarm = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return
        val ids = AppWidgetManager.getInstance(context)
            .getAppWidgetIds(ComponentName(context, StreakWidget::class.java))
        if (ids.isEmpty()) return
        val intent = Intent(context, StreakWidget::class.java)
            .setAction(AppWidgetManager.ACTION_APPWIDGET_UPDATE)
            .putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
        val pending = PendingIntent.getBroadcast(
            context,
            ALARM_REQ,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val trigger = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, 21)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
            if (timeInMillis <= System.currentTimeMillis()) add(Calendar.DAY_OF_MONTH, 1)
        }
        alarm.setInexactRepeating(
            AlarmManager.RTC,
            trigger.timeInMillis,
            AlarmManager.INTERVAL_DAY,
            pending,
        )
    }

    fun load(context: Context): JSONObject? {
        val json = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString(DATA, null) ?: return null
        return try {
            JSONObject(json)
        } catch (_: Exception) {
            null
        }
    }

    /** Libro elegido para un widget de temporizador, o null si aún no eligió. */
    fun selectedBook(context: Context, widgetId: Int): String? =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString("timer_book_$widgetId", null)

    fun selectBook(context: Context, widgetId: Int, bookId: String) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit().putString("timer_book_$widgetId", bookId).apply()
    }

    fun clearSelection(context: Context, widgetIds: IntArray) {
        val editor = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
        for (id in widgetIds) editor.remove("timer_book_$id")
        editor.apply()
    }

    /** Miniatura pequeña: RemoteViews limita el tamaño de las imágenes. */
    fun thumbnail(path: String): Bitmap? {
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeFile(path, bounds)
        if (bounds.outWidth <= 0 || bounds.outHeight <= 0) return null
        val source = BitmapFactory.decodeFile(
            path,
            BitmapFactory.Options().apply {
                inSampleSize = maxOf(1, bounds.outWidth / 160)
            },
        ) ?: return null
        val width = minOf(160, source.width)
        val height = maxOf(1, source.height * width / source.width)
        return Bitmap.createScaledBitmap(source, width, minOf(height, 260), true)
    }

    fun dayKey(date: Calendar): String = String.format(
        Locale.US,
        "%04d-%02d-%02d",
        date.get(Calendar.YEAR),
        date.get(Calendar.MONTH) + 1,
        date.get(Calendar.DAY_OF_MONTH),
    )
}

class ShelfWidget : ReadlogWidget() {
    override val key = "shelf"

    override fun render(context: Context, data: JSONObject): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_shelf)
        val books = data.getJSONArray("books")
        val spines = HomeWidgets.loadPrefs(context).optString("shelfStyle", "covers") == "spines"
        val slots = listOf(
            Triple(R.id.slot_1, R.id.cover_1, R.id.name_1),
            Triple(R.id.slot_2, R.id.cover_2, R.id.name_2),
            Triple(R.id.slot_3, R.id.cover_3, R.id.name_3),
            Triple(R.id.slot_4, R.id.cover_4, R.id.name_4),
        )
        views.setTextViewText(
            R.id.widget_title,
            data.getString(if (books.length() == 0) "empty" else "title"),
        )
        open(context, views, R.id.widget_root, "/library")
        slots.forEachIndexed { index, (slot, cover, name) ->
            if (index >= books.length()) {
                views.setViewVisibility(slot, View.INVISIBLE)
                return@forEachIndexed
            }
            val book = books.getJSONObject(index)
            val bitmap = if (spines || book.isNull("cover")) null else HomeWidgets.thumbnail(book.getString("cover"))?.let { boxed(it, 120, 180) }
            views.setViewVisibility(slot, View.VISIBLE)
            views.setViewVisibility(cover, if (bitmap == null) View.GONE else View.VISIBLE)
            views.setViewVisibility(name, if (bitmap == null) View.VISIBLE else View.GONE)
            if (bitmap == null) {
                views.setTextViewText(name, book.getString("title"))
                if (spines) {
                    views.setInt(name, "setBackgroundColor", SPINE_COLORS[index % SPINE_COLORS.size])
                    views.setTextColor(name, 0xFFFFFFFF.toInt())
                }
            } else {
                views.setImageViewBitmap(cover, bitmap)
                views.setContentDescription(cover, book.getString("title"))
            }
            open(context, views, slot, book.getString("route"))
        }
        return views
    }

    /** Centra la portada dentro de una caja fija (2:3) para que todas midan igual. */
    private fun boxed(src: Bitmap, width: Int, height: Int): Bitmap {
        val out = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val scale = minOf(width.toFloat() / src.width, height.toFloat() / src.height)
        val w = src.width * scale
        val h = src.height * scale
        val left = (width - w) / 2f
        val top = (height - h) / 2f
        Canvas(out).drawBitmap(
            src,
            null,
            RectF(left, top, left + w, top + h),
            Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG),
        )
        return out
    }
}

class QuoteWidget : ReadlogWidget() {
    override val key = "quote"

    override fun render(context: Context, data: JSONObject): RemoteViews {
        val title = data.getString("title")
        val items = data.getJSONArray("items")
        if (items.length() == 0) {
            return textViews(context, title, data.getString("empty"), "", null, "/library/quotes")
        }
        val now = Calendar.getInstance()
        val day = now.get(Calendar.YEAR) * 366 + now.get(Calendar.DAY_OF_YEAR)
        val item = items.getJSONObject(day % items.length())
        if (HomeWidgets.isDiscreet(context)) {
            return textViews(
                context,
                title,
                "•••",
                "",
                null,
                "/library/quotes",
                valueColor = ACCENT_QUOTE,
            )
        }
        return textViews(
            context,
            title,
            item.getString("text"),
            item.getString("source"),
            null,
            item.optString("route", "/library/quotes"),
            valueColor = ACCENT_QUOTE,
        )
    }
}

class TimerWidget : ReadlogWidget() {
    override val key = "timer"

    override fun render(context: Context, data: JSONObject): RemoteViews =
        render(context, data, AppWidgetManager.INVALID_APPWIDGET_ID)

    override fun render(context: Context, data: JSONObject, appWidgetId: Int): RemoteViews {
        val bookId = HomeWidgets.selectedBook(context, appWidgetId)
        val book = bookId?.let { findBook(data, it) }
        if (book == null) return pickerPrompt(context, appWidgetId)

        val views = RemoteViews(context.packageName, R.layout.widget_timer)
        views.setTextViewText(R.id.timer_title, book.getString("title"))
        views.setTextViewText(R.id.timer_author, book.optString("author", ""))
        val bitmap = if (book.isNull("cover")) null else HomeWidgets.thumbnail(book.getString("cover"))
        views.setViewVisibility(R.id.timer_cover, if (bitmap == null) View.GONE else View.VISIBLE)
        views.setViewVisibility(
            R.id.timer_cover_placeholder,
            if (bitmap == null) View.VISIBLE else View.GONE,
        )
        if (bitmap != null) views.setImageViewBitmap(R.id.timer_cover, bitmap)
        open(
            context,
            views,
            R.id.widget_root,
            "/book/" + book.getString("id") + "?timer=1",
            salt = appWidgetId,
        )
        return views
    }

    override fun onDeleted(context: Context, appWidgetIds: IntArray) {
        HomeWidgets.clearSelection(context, appWidgetIds)
    }

    private fun findBook(data: JSONObject, bookId: String): JSONObject? {
        val books = data.optJSONArray("books") ?: return null
        for (i in 0 until books.length()) {
            val book = books.getJSONObject(i)
            if (book.getString("id") == bookId) return book
        }
        return null
    }

    /** Widget sin libro (o con un libro que ya no existe): al tocarlo abre el selector. */
    private fun pickerPrompt(context: Context, appWidgetId: Int): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_text)
        views.setTextViewText(R.id.widget_title, context.getString(R.string.widget_timer_label))
        views.setTextViewText(R.id.widget_value, context.getString(R.string.widget_timer_pick_title))
        views.setTextColor(R.id.widget_value, ACCENT_TIMER)
        views.setTextViewText(R.id.widget_detail, context.getString(R.string.widget_timer_pick_hint))
        views.setViewVisibility(R.id.widget_detail, View.VISIBLE)
        views.setViewVisibility(R.id.widget_bar, View.GONE)
        val intent = Intent(context, TimerConfigActivity::class.java)
            .putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, appWidgetId)
            .setData(Uri.parse("readlog://timer/" + appWidgetId))
        val pending = PendingIntent.getActivity(
            context,
            appWidgetId,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        views.setOnClickPendingIntent(R.id.widget_root, pending)
        return views
    }
}

class ProgressWidget : ReadlogWidget() {
    override val key = "progress"

    override fun render(context: Context, data: JSONObject): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_progress)
        val discreet = HomeWidgets.isDiscreet(context)
        views.setTextViewText(R.id.progress_title, if (discreet) "Readlog" else data.getString("title"))
        val author = if (discreet) "" else data.optString("author", "")
        views.setTextViewText(R.id.progress_author, author)
        views.setViewVisibility(R.id.progress_author, if (author.isEmpty()) View.GONE else View.VISIBLE)
        val value = data.optString("value", "")
        views.setTextViewText(R.id.progress_value, value)
        views.setViewVisibility(R.id.progress_value, if (value.isEmpty()) View.GONE else View.VISIBLE)
        views.setViewVisibility(R.id.progress_bar, if (value.isEmpty()) View.GONE else View.VISIBLE)
        if (value.isNotEmpty()) views.setProgressBar(R.id.progress_bar, 100, data.optInt("percent", 0), false)
        val bitmap = if (data.isNull("cover")) null else HomeWidgets.thumbnail(data.getString("cover"))
        views.setViewVisibility(R.id.progress_cover, if (bitmap == null) View.GONE else View.VISIBLE)
        if (bitmap != null) views.setImageViewBitmap(R.id.progress_cover, bitmap)
        open(context, views, R.id.widget_root, data.getString("route"))
        return views
    }
}

class GoalWidget : ReadlogWidget() {
    override val key = "goal"

    override fun render(context: Context, data: JSONObject): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_goal)
        val goal = data.optJSONObject("current")
        val today = HomeWidgets.dayKey(Calendar.getInstance())
        val hasActiveGoal = goal != null && goal.getString("endDay") >= today

        if (hasActiveGoal && goal != null) {
            views.setTextViewText(R.id.goal_title, goal.getString("title"))
            views.setViewVisibility(R.id.goal_ring_container, View.VISIBLE)
            views.setViewVisibility(R.id.goal_summary_container, View.GONE)
            views.setTextViewText(R.id.goal_value, goal.getString("value"))
            val done = goal.optInt("done", 0)
            val target = goal.optInt("target", 0)
            val percent = goal.optInt("percent", 0)
            views.setImageViewBitmap(
                R.id.goal_ring,
                drawRing(done, target, percent, "$done/$target", HomeWidgets.isDark(context)),
            )
        } else {
            views.setTextViewText(R.id.goal_title, data.getString("title"))
            views.setViewVisibility(R.id.goal_ring_container, View.GONE)
            views.setViewVisibility(R.id.goal_summary_container, View.VISIBLE)
            val summary = data.optJSONObject("summary")
            views.setTextViewText(R.id.goal_books_num, (summary?.optInt("books", 0) ?: 0).toString())
            views.setTextViewText(R.id.goal_pages_num, (summary?.optInt("pages", 0) ?: 0).toString())
            views.setTextViewText(R.id.goal_minutes_num, (summary?.optInt("minutes", 0) ?: 0).toString())
        }
        open(context, views, R.id.widget_root, "/profile/goals")
        return views
    }

    private fun drawRing(
        done: Int,
        target: Int,
        percent: Int,
        centerText: String,
        dark: Boolean,
    ): Bitmap {
        val size = 144
        val bitmap = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val stroke = 14f
        val rect = RectF(stroke, stroke, size - stroke, size - stroke)
        val track = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = if (dark) 0x33FFFFFF else 0x33000000
            style = Paint.Style.STROKE
            strokeWidth = stroke
        }
        val fill = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = ACCENT_GOAL
            style = Paint.Style.STROKE
            strokeWidth = stroke
            strokeCap = Paint.Cap.BUTT
        }
        if (target in 2..36) {
            val gap = if (target <= 12) 6f else 3f
            val sweep = (360f / target) - gap
            val completed = done.coerceIn(0, target)
            for (i in 0 until target) {
                val start = -90f + i * (360f / target) + gap / 2f
                canvas.drawArc(rect, start, sweep.coerceAtLeast(1f), false, if (i < completed) fill else track)
            }
        } else {
            fill.strokeCap = Paint.Cap.ROUND
            canvas.drawOval(rect, track)
            canvas.drawArc(rect, -90f, (percent.coerceIn(0, 100) * 3.6f), false, fill)
        }
        val textPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = if (dark) 0xFFFFFFFF.toInt() else 0xFF1A1D24.toInt()
            textSize = 28f
            textAlign = Paint.Align.CENTER
            isFakeBoldText = true
        }
        val y = size / 2f - (textPaint.descent() + textPaint.ascent()) / 2f
        canvas.drawText(centerText, size / 2f, y, textPaint)
        return bitmap
    }
}

class StreakWidget : ReadlogWidget() {
    override val key = "streak"

    override fun render(context: Context, data: JSONObject): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_streak)
        val now = Calendar.getInstance()
        val yesterday = (now.clone() as Calendar).apply { add(Calendar.DAY_OF_MONTH, -1) }
        val last = if (data.isNull("lastDay")) null else data.getString("lastDay")
        val state = streakState(
            lastDay = last,
            today = HomeWidgets.dayKey(now),
            yesterday = HomeWidgets.dayKey(yesterday),
            hour = now.get(Calendar.HOUR_OF_DAY),
        )
        val alive = state != StreakState.BROKEN
        val color = when (state) {
            StreakState.DONE -> COLOR_DONE
            StreakState.RISK -> COLOR_RISK
            StreakState.PENDING -> COLOR_PENDING
            StreakState.BROKEN -> COLOR_BROKEN
        }
        views.setTextViewText(R.id.streak_title, data.getString("title"))
        views.setTextViewText(R.id.streak_value, "🔥 " + data.getString(if (alive) "value" else "zero"))
        views.setTextColor(R.id.streak_value, color)
        val dark = HomeWidgets.isDark(context)
        val dotOff = if (dark) COLOR_DOT_OFF else 0x33000000
        val labelColor = if (dark) 0xFF9CA3AF.toInt() else 0xFF525866.toInt()
        views.removeAllViews(R.id.streak_week)
        val weekDays = data.optJSONArray("weekDays")
        if (weekDays != null) {
            for (i in 0 until weekDays.length()) {
                val item = weekDays.getJSONObject(i)
                val dayView = RemoteViews(context.packageName, R.layout.widget_streak_day)
                dayView.setTextViewText(R.id.streak_day_label, item.optString("label", ""))
                dayView.setTextColor(R.id.streak_day_label, labelColor)
                dayView.setTextColor(
                    R.id.streak_day_dot,
                    if (item.optBoolean("read", false)) color else dotOff,
                )
                views.addView(R.id.streak_week, dayView)
            }
        }
        open(context, views, R.id.widget_root, "/stats")
        return views
    }

    private companion object {
        val COLOR_DONE = 0xFFFF9600.toInt()
        val COLOR_RISK = 0xFFFF4B4B.toInt()
        val COLOR_PENDING = 0xFFFFB74D.toInt()
        val COLOR_BROKEN = 0xFF8A8F98.toInt()
        val COLOR_DOT_OFF = 0x44FFFFFF
    }
}

class CalendarWidget : ReadlogWidget() {
    override val key = "calendar"

    override fun render(context: Context, data: JSONObject): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_calendar)
        val saved = data.getJSONArray("days")
        val read = (0 until saved.length()).map { saved.getString(it) }.toSet()
        val dayCovers = data.optJSONObject("dayCovers")
        val today = Calendar.getInstance()
        val date = (today.clone() as Calendar).apply { set(Calendar.DAY_OF_MONTH, 1) }
        val month = date.get(Calendar.MONTH)
        val title = data.getJSONArray("months").getString(month)
        views.setTextViewText(R.id.widget_title, "$title ${date.get(Calendar.YEAR)}")
        views.removeAllViews(R.id.calendar_grid)

        val weekdays = data.getJSONArray("weekdays")
        val header = RemoteViews(context.packageName, R.layout.widget_calendar_row)
        for (i in 0 until 7) {
            header.addView(R.id.calendar_row, cell(context, weekdays.getString(i), R.layout.widget_day))
        }
        views.addView(R.id.calendar_grid, header)

        // Semana de lunes a domingo.
        val offset = (date.get(Calendar.DAY_OF_WEEK) + 5) % 7
        val length = date.getActualMaximum(Calendar.DAY_OF_MONTH)
        var day = 1 - offset
        while (day <= length) {
            val row = RemoteViews(context.packageName, R.layout.widget_calendar_row)
            repeat(7) {
                var text = ""
                var layout = R.layout.widget_day
                var coverBitmap: Bitmap? = null
                if (day in 1..length) {
                    date.set(Calendar.DAY_OF_MONTH, day)
                    val key = HomeWidgets.dayKey(date)
                    text = day.toString()
                    val coverPath = dayCovers?.optString(key, "") ?: ""
                    if (coverPath.isNotEmpty()) {
                        coverBitmap = HomeWidgets.thumbnail(coverPath)
                    }
                    if (coverBitmap != null) {
                        layout = R.layout.widget_day_cover
                    } else if (key in read) {
                        layout = R.layout.widget_day_read
                    } else if (day == today.get(Calendar.DAY_OF_MONTH)) {
                        layout = R.layout.widget_day_today
                    }
                }
                if (layout == R.layout.widget_day_cover && coverBitmap != null) {
                    val coverCell = RemoteViews(context.packageName, R.layout.widget_day_cover)
                    coverCell.setImageViewBitmap(R.id.day_cover, coverBitmap)
                    coverCell.setTextViewText(R.id.day, text)
                    row.addView(R.id.calendar_row, coverCell)
                } else {
                    val color = if (layout == R.layout.widget_day_read) ACCENT_DAY_READ else null
                    row.addView(R.id.calendar_row, cell(context, text, layout, color))
                }
                day++
            }
            views.addView(R.id.calendar_grid, row)
        }
        open(context, views, R.id.widget_root, "/stats")
        return views
    }

    private fun cell(context: Context, text: String, layout: Int, color: Int? = null) =
        RemoteViews(context.packageName, layout).apply {
            setTextViewText(R.id.day, text)
            val fallback = if (HomeWidgets.isDark(context)) 0xFFF3F4F6.toInt() else 0xFF1A1D24.toInt()
            setTextColor(R.id.day, color ?: fallback)
        }
}
