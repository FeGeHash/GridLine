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
import com.gridline.app.domain.model.DriverStanding
import com.gridline.app.util.formatPoints
import kotlinx.coroutines.flow.first

class ChampionshipWidget : GlanceAppWidget() {

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        val app = context.applicationContext as GridLineApplication
        val standingsRepo = app.appModule.standingsRepository

        try {
            val season = app.appModule.preferences.currentSeason.first()
            standingsRepo.refreshDriverStandings(season)
        } catch (_: Exception) {}

        val standings = standingsRepo.getDriverStandingsFlow().first().take(5)

        provideContent {
            ChampionshipContent(standings)
        }
    }

    companion object {
        suspend fun updateAll(context: Context) {
            val manager = GlanceAppWidgetManager(context)
            val widget = ChampionshipWidget()
            val glanceIds = manager.getGlanceIds(ChampionshipWidget::class.java)
            glanceIds.forEach { glanceId ->
                widget.update(context, glanceId)
            }
        }
    }
}

@Composable
private fun ChampionshipContent(standings: List<DriverStanding>) {
    val w = ColorProvider(Color.White, Color.White)
    val r = ColorProvider(Color(0xFFE10600), Color(0xFFE10600))
    val g = ColorProvider(Color(0xFF929292), Color(0xFF929292))
    val divider = Color(0xFF292929)

    Box(
        modifier = GlanceModifier
            .fillMaxSize()
            .background(Color(0xFF090909))
            .cornerRadius(16.dp)
            .padding(16.dp)
    ) {
        Column(modifier = GlanceModifier.fillMaxSize()) {
            Text(
                text = "CHAMPIONSHIP",
                style = TextStyle(color = r, fontSize = 10.sp, fontWeight = FontWeight.Bold)
            )
            Spacer(modifier = GlanceModifier.height(8.dp))

            if (standings.isEmpty()) {
                Text(text = "No standings data", style = TextStyle(color = g, fontSize = 12.sp))
            } else {
                standings.forEachIndexed { index, standing ->
                    Row(
                        modifier = GlanceModifier
                            .fillMaxWidth()
                            .padding(vertical = 3.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text(
                            text = "${standing.position}",
                            style = TextStyle(
                                color = if (standing.position == 1) r else w,
                                fontSize = 14.sp,
                                fontWeight = FontWeight.Bold
                            ),
                            modifier = GlanceModifier.width(24.dp)
                        )
                        Column(modifier = GlanceModifier.defaultWeight()) {
                            Text(
                                text = standing.driverName,
                                style = TextStyle(color = w, fontSize = 12.sp),
                                maxLines = 1
                            )
                            standing.constructorName?.let {
                                Text(text = it, style = TextStyle(color = g, fontSize = 10.sp), maxLines = 1)
                            }
                        }
                        Text(
                            text = standing.points.formatPoints(),
                            style = TextStyle(color = w, fontSize = 12.sp, fontWeight = FontWeight.Bold)
                        )
                    }
                    if (index < standings.lastIndex) {
                        Spacer(
                            modifier = GlanceModifier
                                .fillMaxWidth()
                                .height(1.dp)
                                .background(divider)
                        )
                    }
                }
            }
        }
    }
}
