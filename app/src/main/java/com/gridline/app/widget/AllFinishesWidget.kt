package com.gridline.app.widget

import android.content.Context
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.glance.*
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.GlanceAppWidgetManager
import androidx.glance.appwidget.provideContent
import androidx.glance.appwidget.cornerRadius
import androidx.glance.color.ColorProvider
import androidx.glance.layout.*
import androidx.glance.text.*
import com.gridline.app.GridLineApplication
import com.gridline.app.domain.model.DriverRaceResult
import com.gridline.app.util.toOrdinal
import kotlinx.coroutines.flow.first

class AllFinishesWidget : GlanceAppWidget() {

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        val app = context.applicationContext as GridLineApplication
        val preferences = app.appModule.preferences
        val driverRepo = app.appModule.driverRepository

        val favoriteId = preferences.favoriteDriverId.first()

        var results: List<DriverRaceResult> = emptyList()
        if (favoriteId != null) {
            val season = preferences.currentSeason.first()
            try {
                driverRepo.refreshDriverResults(favoriteId, season)
            } catch (_: Exception) {}
            results = driverRepo.getCachedResults(favoriteId, season)
        }

        provideContent {
            AllFinishesContent(favoriteId, results)
        }
    }

    companion object {
        suspend fun updateAll(context: Context) {
            val manager = GlanceAppWidgetManager(context)
            val widget = AllFinishesWidget()
            val glanceIds = manager.getGlanceIds(AllFinishesWidget::class.java)
            glanceIds.forEach { glanceId ->
                widget.update(context, glanceId)
            }
        }
    }
}

@Composable
private fun AllFinishesContent(favoriteId: String?, results: List<DriverRaceResult>) {
    val w = ColorProvider(Color.White)
    val r = ColorProvider(Color(0xFFE10600))
    val g = ColorProvider(Color(0xFF929292))
    val divider = Color(0xFF292929)
    val cardBg = Color(0xFF151515)

    Box(
        modifier = GlanceModifier
            .fillMaxSize()
            .background(Color(0xFF090909))
            .cornerRadius(16.dp)
            .padding(14.dp)
    ) {
        if (favoriteId == null) {
            Column(
                modifier = GlanceModifier.fillMaxSize(),
                verticalAlignment = Alignment.CenterVertically,
                horizontalAlignment = Alignment.CenterHorizontally
            ) {
                Text(text = "No favorite driver", style = TextStyle(color = g, fontSize = 14.sp))
                Text(text = "Set one in Settings", style = TextStyle(color = g, fontSize = 12.sp))
            }
        } else if (results.isEmpty()) {
            Column(
                modifier = GlanceModifier.fillMaxSize(),
                verticalAlignment = Alignment.CenterVertically,
                horizontalAlignment = Alignment.CenterHorizontally
            ) {
                Text(text = "Loading race results…", style = TextStyle(color = g, fontSize = 14.sp))
            }
        } else {
            Column(modifier = GlanceModifier.fillMaxSize()) {
                Text(
                    text = "ALL FINISHES · ${results.first().season}",
                    style = TextStyle(color = r, fontSize = 9.sp, fontWeight = FontWeight.Bold)
                )
                Spacer(modifier = GlanceModifier.height(8.dp))

                // Total points and average
                val totalPoints = results.sumOf { it.points ?: 0.0 }
                val finishes = results.filter { it.position != null && it.position > 0 }
                val avgFinish = if (finishes.isNotEmpty()) {
                    finishes.mapNotNull { it.position }.average()
                } else 0.0

                Row(
                    modifier = GlanceModifier
                        .fillMaxWidth()
                        .cornerRadius(8.dp)
                        .background(cardBg)
                        .padding(8.dp),
                    horizontalAlignment = Alignment.CenterVertically
                ) {
                    Column(modifier = GlanceModifier.defaultWeight(), horizontalAlignment = Alignment.CenterHorizontally) {
                        Text(text = "TOTAL PTS", style = TextStyle(color = g, fontSize = 7.sp))
                        Text(text = totalPoints.toInt().toString(), style = TextStyle(color = w, fontSize = 14.sp, fontWeight = FontWeight.Bold))
                    }
                    Column(modifier = GlanceModifier.defaultWeight(), horizontalAlignment = Alignment.CenterHorizontally) {
                        Text(text = "RACES", style = TextStyle(color = g, fontSize = 7.sp))
                        Text(text = results.size.toString(), style = TextStyle(color = w, fontSize = 14.sp, fontWeight = FontWeight.Bold))
                    }
                    Column(modifier = GlanceModifier.defaultWeight(), horizontalAlignment = Alignment.CenterHorizontally) {
                        Text(text = "AVG FINISH", style = TextStyle(color = g, fontSize = 7.sp))
                        Text(text = if (avgFinish > 0) "P${String.format("%.1f", avgFinish)}" else "—", style = TextStyle(color = r, fontSize = 14.sp, fontWeight = FontWeight.Bold))
                    }
                }

                Spacer(modifier = GlanceModifier.height(8.dp))

                // Race results list
                results.forEachIndexed { index, result ->
                    Row(
                        modifier = GlanceModifier
                            .fillMaxWidth()
                            .padding(vertical = 3.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text(
                            text = "R${result.round}",
                            style = TextStyle(color = g, fontSize = 9.sp),
                            modifier = GlanceModifier.width(22.dp)
                        )
                        Text(
                            text = result.raceName.replace("Grand Prix", "GP").take(22),
                            style = TextStyle(color = w, fontSize = 10.sp),
                            modifier = GlanceModifier.defaultWeight()
                        )
                        val posText = result.position?.let { "P${it.toOrdinal()}" } ?: result.positionText ?: "—"
                        val posColor = if (result.position == 1) r else w
                        Text(
                            text = posText,
                            style = TextStyle(color = posColor, fontSize = 11.sp, fontWeight = FontWeight.Bold),
                            modifier = GlanceModifier.width(36.dp)
                        )
                    }
                    if (index < results.lastIndex) {
                        Spacer(modifier = GlanceModifier.fillMaxWidth().height(1.dp).background(divider))
                    }
                }
            }
        }
    }
}
