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
import com.gridline.app.domain.model.Race
import com.gridline.app.util.calculateCountdown
import com.gridline.app.util.formatRaceDate
import kotlinx.coroutines.flow.first

class NextRaceWidget : GlanceAppWidget() {

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        val app = context.applicationContext as GridLineApplication
        val raceRepo = app.appModule.raceRepository

        try {
            val season = app.appModule.preferences.currentSeason.first()
            raceRepo.refreshRaces(season)
        } catch (_: Exception) {}

        val nextRace = raceRepo.getNextRace()

        provideContent {
            NextRaceContent(nextRace)
        }
    }

    companion object {
        suspend fun updateAll(context: Context) {
            val manager = GlanceAppWidgetManager(context)
            val widget = NextRaceWidget()
            val glanceIds = manager.getGlanceIds(NextRaceWidget::class.java)
            glanceIds.forEach { glanceId ->
                widget.update(context, glanceId)
            }
        }
    }
}

private val BgColor = Color(0xFF090909)
private val AccentColor = Color(0xFFE10600)
private val TextPrimary = Color.White
private val TextSecondary = Color(0xFF929292)

@Composable
private fun NextRaceContent(race: Race?) {
    Box(
        modifier = GlanceModifier
            .fillMaxSize()
            .background(BgColor)
            .cornerRadius(16.dp)
            .padding(16.dp)
    ) {
        if (race == null) {
            Column(
                modifier = GlanceModifier.fillMaxSize(),
                verticalAlignment = Alignment.CenterVertically,
                horizontalAlignment = Alignment.CenterHorizontally
            ) {
                Text(
                    text = "No upcoming race",
                    style = TextStyle(color = ColorProvider(TextSecondary), fontSize = 14.sp)
                )
            }
        } else {
            Column(modifier = GlanceModifier.fillMaxSize()) {
                Text(
                    text = "NEXT RACE",
                    style = TextStyle(color = ColorProvider(AccentColor), fontSize = 10.sp, fontWeight = FontWeight.Bold)
                )
                Spacer(modifier = GlanceModifier.height(4.dp))
                Text(
                    text = race.raceName,
                    style = TextStyle(color = ColorProvider(TextPrimary), fontSize = 18.sp, fontWeight = FontWeight.Bold),
                    maxLines = 1
                )
                Text(
                    text = race.circuit.circuitName,
                    style = TextStyle(color = ColorProvider(TextSecondary), fontSize = 12.sp),
                    maxLines = 1
                )
                Spacer(modifier = GlanceModifier.height(8.dp))
                Text(
                    text = race.date.formatRaceDate(),
                    style = TextStyle(color = ColorProvider(TextPrimary), fontSize = 12.sp)
                )
                Spacer(modifier = GlanceModifier.height(8.dp))
                val countdown = calculateCountdown(race.date, race.time)
                if (countdown != null) {
                    Text(
                        text = countdown,
                        style = TextStyle(color = ColorProvider(AccentColor), fontSize = 24.sp, fontWeight = FontWeight.Bold)
                    )
                } else {
                    Text(
                        text = "Race started",
                        style = TextStyle(color = ColorProvider(TextSecondary), fontSize = 14.sp)
                    )
                }
            }
        }
    }
}
