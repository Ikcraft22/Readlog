package com.readlog.readlog

import android.app.Activity
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.os.Bundle
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.BaseAdapter
import android.widget.ImageView
import android.widget.ListView
import android.widget.TextView

/** Pantalla que se abre al añadir (o reconfigurar) un widget de temporizador. */
class TimerConfigActivity : Activity() {
    private class Item(val id: String, val title: String, val author: String, val cover: String?)

    private var widgetId = AppWidgetManager.INVALID_APPWIDGET_ID

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        widgetId = intent?.getIntExtra(
            AppWidgetManager.EXTRA_APPWIDGET_ID,
            AppWidgetManager.INVALID_APPWIDGET_ID,
        ) ?: AppWidgetManager.INVALID_APPWIDGET_ID
        // Si el usuario sale sin elegir, Android descarta el widget.
        setResult(RESULT_CANCELED, Intent().putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId))
        if (widgetId == AppWidgetManager.INVALID_APPWIDGET_ID) {
            finish()
            return
        }
        setContentView(R.layout.widget_timer_picker)

        val items = loadItems()
        val list = findViewById<ListView>(R.id.picker_list)
        val empty = findViewById<TextView>(R.id.picker_empty)
        if (items.isEmpty()) {
            list.visibility = View.GONE
            empty.visibility = View.VISIBLE
            return
        }
        list.adapter = Adapter(this, items)
        list.setOnItemClickListener { _, _, position, _ -> choose(items[position]) }
    }

    private fun loadItems(): List<Item> {
        val books = HomeWidgets.load(this)?.optJSONObject("timer")?.optJSONArray("books")
            ?: return emptyList()
        return (0 until books.length()).map { index ->
            val book = books.getJSONObject(index)
            Item(
                id = book.getString("id"),
                title = book.getString("title"),
                author = book.optString("author", ""),
                cover = if (book.isNull("cover")) null else book.getString("cover"),
            )
        }
    }

    private fun choose(item: Item) {
        HomeWidgets.selectBook(this, widgetId, item.id)
        TimerWidget().onUpdate(this, AppWidgetManager.getInstance(this), intArrayOf(widgetId))
        setResult(
            RESULT_OK,
            Intent().putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId),
        )
        finish()
    }

    private class Adapter(
        private val context: Context,
        private val items: List<Item>,
    ) : BaseAdapter() {
        private val covers = HashMap<String, Bitmap?>()

        override fun getCount() = items.size
        override fun getItem(position: Int) = items[position]
        override fun getItemId(position: Int) = position.toLong()

        override fun getView(position: Int, convertView: View?, parent: ViewGroup?): View {
            val view = convertView ?: LayoutInflater.from(context)
                .inflate(R.layout.widget_timer_picker_item, parent, false)
            val item = items[position]
            view.findViewById<TextView>(R.id.picker_title).text = item.title
            view.findViewById<TextView>(R.id.picker_author).text = item.author
            val image = view.findViewById<ImageView>(R.id.picker_cover)
            val path = item.cover
            val bitmap = if (path == null) null else covers.getOrPut(item.id) {
                HomeWidgets.thumbnail(path)
            }
            if (bitmap == null) image.setImageDrawable(null) else image.setImageBitmap(bitmap)
            return view
        }
    }
}
