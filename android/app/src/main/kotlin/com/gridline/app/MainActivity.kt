package com.gridline.app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.BitmapFactory
import android.util.AtomicFile
import android.view.View
import android.widget.RemoteViews
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

private fun snapshot(context: Context) = AtomicFile(File(context.filesDir, "widget.png"))

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        MethodChannel(engine.dartExecutor.binaryMessenger, "com.gridline.app/custom")
            .setMethodCallHandler { call, result ->
                val file = snapshot(this)
                try {
                    when (call.method) {
                        "clear" -> file.delete()
                        "publish" -> {
                            val output = file.startWrite()
                            try {
                                output.write(call.arguments as ByteArray)
                                file.finishWrite(output)
                            } catch (error: Exception) {
                                file.failWrite(output)
                                throw error
                            }
                        }
                        else -> return@setMethodCallHandler result.notImplemented()
                    }
                    val manager = AppWidgetManager.getInstance(this)
                    val ids = manager.getAppWidgetIds(ComponentName(this, CustomWidget::class.java))
                    CustomWidget().onUpdate(this, manager, ids)
                    result.success(null)
                } catch (error: Exception) {
                    result.error("widget", error.message, null)
                }
            }
    }
}

class CustomWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        if (ids.isEmpty()) return
        val views = RemoteViews(context.packageName, R.layout.custom_widget)
        val image = runCatching { snapshot(context).openRead().use { BitmapFactory.decodeStream(it) } }.getOrNull()
        views.setViewVisibility(R.id.prompt, if (image == null) View.VISIBLE else View.GONE)
        views.setImageViewBitmap(R.id.board, image)
        val launch = Intent(context, MainActivity::class.java)
        views.setOnClickPendingIntent(R.id.widget_root,
            PendingIntent.getActivity(context, 0, launch, PendingIntent.FLAG_IMMUTABLE))
        manager.updateAppWidget(ids, views)
    }
}
