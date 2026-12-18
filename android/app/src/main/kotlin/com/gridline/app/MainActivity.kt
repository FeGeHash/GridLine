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
import io.flutter.plugin.common.StandardMethodCodec
import java.io.File


private fun snapshot(context: Context, key: String) =
    AtomicFile(File(context.filesDir, "widget-$key.png"))

private val providers = listOf(
    DriverWidget(),
    ApexDriverWidget(),
    TeamPortraitWidget(),
    VelocitySquareWidget(),
    VelocityWideWidget(),
    TimingSquareWidget(),
    TimingWideWidget(),
    HeritageSquareWidget(),
    HeritageWideWidget(),
    HaloSquareWidget(),
    CareerWidget(),
    HaloWideWidget(),
    RaceWidget(),
    SessionsWidget(),
    StandingsWidget(),
    CustomWidget(),
    CustomWidget2(),
    CustomWidget3(),
    CustomWidget4(),
)

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        val messenger = engine.dartExecutor.binaryMessenger
        registerPitWall(messenger)
        MethodChannel(messenger, "com.gridline.app/pin").setMethodCallHandler { call, result ->
            val provider = providers.firstOrNull { it.key == call.arguments }
            val manager = AppWidgetManager.getInstance(this)
            val requested = android.os.Build.VERSION.SDK_INT >= 26 && provider != null &&
                manager.isRequestPinAppWidgetSupported && runCatching {
                    manager.requestPinAppWidget(ComponentName(this, provider.javaClass), null, null)
                }.getOrDefault(false)
            result.success(requested)
        }
        // Serialize snapshot I/O and bitmap decoding off the Android UI thread.
        MethodChannel(messenger, "com.gridline.app/custom", StandardMethodCodec.INSTANCE,
            messenger.makeBackgroundTaskQueue())
            .setMethodCallHandler { call, result ->
                if (call.method != "patch" && call.method != "clear") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val batch = call.arguments as? Map<*, *>
                val manager = AppWidgetManager.getInstance(this)
                try {
                    for (provider in providers) {
                        if (call.method == "clear" && !provider.key.startsWith("custom")) continue
                        if (call.method == "patch" && batch?.containsKey(provider.key) != true) continue
                        val file = snapshot(this, provider.key)
                        val bytes = batch?.get(provider.key) as? ByteArray
                        if (bytes == null) {
                            file.delete()
                        } else {
                            val output = file.startWrite()
                            try {
                                output.write(bytes)
                                file.finishWrite(output)
                            } catch (error: Exception) {
                                file.failWrite(output)
                                throw error
                            }
                        }
                        val ids = manager.getAppWidgetIds(ComponentName(this, provider.javaClass))
                        provider.onUpdate(this, manager, ids)
                    }
                    result.success(null)
                } catch (error: Exception) {
                    result.error("widget", error.message, null)
                }
            }
    }
}

abstract class GridWidget(val key: String, private val teamDesign: Boolean = false) : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        if (ids.isEmpty()) return
        val views = RemoteViews(context.packageName, R.layout.custom_widget)
        val image = runCatching { snapshot(context, key).openRead().use { BitmapFactory.decodeStream(it) } }.getOrNull()
        views.setViewVisibility(R.id.prompt, if (image == null) View.VISIBLE else View.GONE)
        views.setTextViewText(R.id.prompt, when {
            teamDesign -> "Open GridLine Pro for team widgets"
            key.startsWith("custom") -> "Customize in GridLine Pro"
            else -> "Open GridLine to update"
        })
        views.setImageViewBitmap(R.id.board, image)
        val launch = Intent(context, MainActivity::class.java)
        views.setOnClickPendingIntent(R.id.widget_root,
            PendingIntent.getActivity(context, 0, launch, PendingIntent.FLAG_IMMUTABLE))
        manager.updateAppWidget(ids, views)
    }
}

class CareerWidget : GridWidget("career", true)
class HaloWideWidget : GridWidget("haloWide", true)
class HaloSquareWidget : GridWidget("haloSquare", true)
class HeritageWideWidget : GridWidget("heritageWide", true)
class HeritageSquareWidget : GridWidget("heritageSquare", true)
class TimingWideWidget : GridWidget("timingWide", true)
class TimingSquareWidget : GridWidget("timingSquare", true)
class VelocityWideWidget : GridWidget("velocityWide", true)
class VelocitySquareWidget : GridWidget("velocitySquare", true)
class DriverWidget : GridWidget("driver")
class ApexDriverWidget : GridWidget("apexDriver", true)
class TeamPortraitWidget : GridWidget("teamPortrait", true)
class RaceWidget : GridWidget("race")
class SessionsWidget : GridWidget("sessions")
class StandingsWidget : GridWidget("standings")
class CustomWidget : GridWidget("custom0")
class CustomWidget2 : GridWidget("custom1")
class CustomWidget3 : GridWidget("custom2")
class CustomWidget4 : GridWidget("custom3")
