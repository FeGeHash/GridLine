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
import com.gridline.app.util.formatShortDate
import com.gridline.app.util.utcToLocalTime
import kotlinx.coroutines.flow.first

class RaceWeekendWidget : GlanceAppWidget() {

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        val app = context.applicationContext as GridLineApplication
        val raceRepo = app.appModule.raceRepository

        try {
            val season = app.appModule.preferences.currentSeason.first()
            raceRepo.refreshRaces(season)
        } catch (_: Exception) {}

        val nextRace = raceRepo.getNextRace()

        provideContent {
            RaceWeekendContent(nextRace)
        }
    }

    companion object {
        suspend fun updateAll(context: Context) {
            val manager = GlanceAppWidgetManager(context)
            val widget = RaceWeekendWidget()
            val glanceIds = manager.getGlanceIds(RaceWeekendWidget::class.java)
            glanceIds.forEach { glanceId ->
                widget.update(context, glanceId)
            }
        }
    }
}

@Composable
private fun RaceWeekendContent(race: Race?) {
    val w = ColorProvider(Color.White, Color.White)
    val r = ColorProvider(Color(0xFFE10600), Color(0xFFE10600))
    val g = ColorProvider(Color(0xFF929292), Color(0xFF929292))

    Box(
        modifier = GlanceModifier
            .fillMaxSize()
            .background(Color(0xFF090909))
            .cornerRadius(16.dp)
            .padding(16.dp)
    ) {
        if (race == null) {
            Column(
                modifier = GlanceModifier.fillMaxSize(),
                verticalAlignment = Alignment.CenterVertically,
                horizontalAlignment = Alignment.CenterHorizontally
            ) {
                Text(text = "No upcoming race", style = TextStyle(color = g, fontSize = 14.sp))
            }
        } else {
            Column(modifier = GlanceModifier.fillMaxSize()) {
                Text(
                    text = "RACE WEEKEND",
                    style = TextStyle(color = r, fontSize = 10.sp, fontWeight = FontWeight.Bold)
                )
                Text(
                    text = race.raceName,
                    style = TextStyle(color = w, fontSize = 16.sp, fontWeight = FontWeight.Bold),
                    maxLines = 1
                )
                Spacer(modifier = GlanceModifier.height(8.dp))

                race.sessions.forEach { session ->
                    Row(
                        modifier = GlanceModifier
                            .fillMaxWidth()
                            .padding(vertical = 3.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text(
                            text = session.type.shortName,
                            style = TextStyle(color = r, fontSize = 10.sp, fontWeight = FontWeight.Bold),
                            modifier = GlanceModifier.width(28.dp)
                        )
                        Text(
                            text = session.date.formatShortDate(),
                            style = TextStyle(color = w, fontSize = 11.sp),
                            modifier = GlanceModifier.width(52.dp)
                        )
                        session.time?.let { time ->
                            Text(
                                text = time.utcToLocalTime(),
                                style = TextStyle(color = g, fontSize = 11.sp)
                            )
                        }
                    }
                }
            }
        }
    }
}
