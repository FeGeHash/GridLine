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
import com.gridline.app.domain.model.Driver
import com.gridline.app.domain.model.DriverStanding
import com.gridline.app.util.formatPoints
import kotlinx.coroutines.flow.first

class FavoriteDriverWidget : GlanceAppWidget() {

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        val app = context.applicationContext as GridLineApplication
        val preferences = app.appModule.preferences
        val driverRepo = app.appModule.driverRepository
        val standingsRepo = app.appModule.standingsRepository

        val favoriteId = preferences.favoriteDriverId.first()
        val driver = favoriteId?.let { driverRepo.getDriverById(it) }

        // Get standings for position and points
        var driverStanding: DriverStanding? = null
        if (favoriteId != null) {
            val season = preferences.currentSeason.first()
            val standings = standingsRepo.getDriverStandingsFlow(season).first()
            driverStanding = standings.firstOrNull { it.driverId == favoriteId }
        }

        provideContent {
            FavoriteDriverContent(driver, driverStanding)
        }
    }

    companion object {
        suspend fun updateAll(context: Context) {
            val manager = GlanceAppWidgetManager(context)
            val widget = FavoriteDriverWidget()
            val glanceIds = manager.getGlanceIds(FavoriteDriverWidget::class.java)
            glanceIds.forEach { glanceId ->
                widget.update(context, glanceId)
            }
        }
    }
}

@Composable
private fun FavoriteDriverContent(driver: Driver?, standing: DriverStanding?) {
    val w = ColorProvider(Color.White)
    val r = ColorProvider(Color(0xFFE10600))
    val g = ColorProvider(Color(0xFF929292))
    val cardBg = Color(0xFF151515)

    Box(
        modifier = GlanceModifier
            .fillMaxSize()
            .background(Color(0xFF090909))
            .cornerRadius(16.dp)
            .padding(14.dp)
    ) {
        if (driver == null) {
            Column(
                modifier = GlanceModifier.fillMaxSize(),
                verticalAlignment = Alignment.CenterVertically,
                horizontalAlignment = Alignment.CenterHorizontally
            ) {
                Text(text = "No favorite driver", style = TextStyle(color = g, fontSize = 14.sp))
                Text(text = "Set one in Settings", style = TextStyle(color = g, fontSize = 12.sp))
            }
        } else {
            Column(modifier = GlanceModifier.fillMaxSize()) {
                // Top row: header + number
                Row(
                    modifier = GlanceModifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    // "Photo" placeholder - stylized driver number in colored box
                    Box(
                        modifier = GlanceModifier
                            .size(56.dp)
                            .cornerRadius(12.dp)
                            .background(cardBg)
                            .padding(4.dp),
                        contentAlignment = Alignment.Center
                    ) {
                        Column(horizontalAlignment = Alignment.CenterHorizontally) {
                            Text(
                                text = "R${standing?.position ?: "?"}",
                                style = TextStyle(color = r, fontSize = 10.sp, fontWeight = FontWeight.Bold)
                            )
                            Text(
                                text = driver.displayNumber,
                                style = TextStyle(color = Color.White, fontSize = 24.sp, fontWeight = FontWeight.Bold)
                            )
                        }
                    }

                    Spacer(modifier = GlanceModifier.width(10.dp))

                    Column(modifier = GlanceModifier.defaultWeight()) {
                        Text(
                            text = "FAVORITE DRIVER",
                            style = TextStyle(color = r, fontSize = 9.sp, fontWeight = FontWeight.Bold)
                        )
                        Spacer(modifier = GlanceModifier.height(2.dp))
                        Text(
                            text = driver.fullName,
                            style = TextStyle(color = Color.White, fontSize = 15.sp, fontWeight = FontWeight.Bold),
                            maxLines = 1
                        )
                        driver.constructorName?.let {
                            Text(text = it, style = TextStyle(color = g, fontSize = 11.sp), maxLines = 1)
                        }
                    }
                }

                Spacer(modifier = GlanceModifier.height(10.dp))

                // Stats row: Position + Points
                Row(
                    modifier = GlanceModifier
                        .fillMaxWidth()
                        .cornerRadius(10.dp)
                        .background(cardBg)
                        .padding(10.dp),
                    horizontalAlignment = Alignment.CenterVertically
                ) {
                    // Position
                    Column(modifier = GlanceModifier.defaultWeight(), horizontalAlignment = Alignment.CenterHorizontally) {
                        Text(text = "POSITION", style = TextStyle(color = g, fontSize = 8.sp, fontWeight = FontWeight.Bold))
                        Spacer(modifier = GlanceModifier.height(2.dp))
                        Text(
                            text = if (standing != null) "P${standing.position}" else "—",
                            style = TextStyle(color = Color.White, fontSize = 18.sp, fontWeight = FontWeight.Bold)
                        )
                    }

                    Spacer(modifier = GlanceModifier.width(1.dp).height(30.dp).background(Color(0xFF292929)))

                    // Points
                    Column(modifier = GlanceModifier.defaultWeight(), horizontalAlignment = Alignment.CenterHorizontally) {
                        Text(text = "POINTS", style = TextStyle(color = g, fontSize = 8.sp, fontWeight = FontWeight.Bold))
                        Spacer(modifier = GlanceModifier.height(2.dp))
                        Text(
                            text = standing?.points?.formatPoints() ?: "—",
                            style = TextStyle(color = Color.White, fontSize = 18.sp, fontWeight = FontWeight.Bold)
                        )
                    }

                    Spacer(modifier = GlanceModifier.width(1.dp).height(30.dp).background(Color(0xFF292929)))

                    // Wins
                    Column(modifier = GlanceModifier.defaultWeight(), horizontalAlignment = Alignment.CenterHorizontally) {
                        Text(text = "WINS", style = TextStyle(color = g, fontSize = 8.sp, fontWeight = FontWeight.Bold))
                        Spacer(modifier = GlanceModifier.height(2.dp))
                        Text(
                            text = standing?.wins?.toString() ?: "—",
                            style = TextStyle(color = r, fontSize = 18.sp, fontWeight = FontWeight.Bold)
                        )
                    }
                }
            }
        }
    }
}
