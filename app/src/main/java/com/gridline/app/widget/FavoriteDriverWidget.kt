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
import com.gridline.app.util.formatPoints
import com.gridline.app.util.toOrdinal
import kotlinx.coroutines.flow.first

class FavoriteDriverWidget : GlanceAppWidget() {

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        val app = context.applicationContext as GridLineApplication
        val preferences = app.appModule.preferences
        val driverRepo = app.appModule.driverRepository

        val favoriteId = preferences.favoriteDriverId.first()
        val driver = favoriteId?.let { driverRepo.getDriverById(it) }

        provideContent {
            FavoriteDriverContent(driver)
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
private fun FavoriteDriverContent(driver: Driver?) {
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
            Row(
                modifier = GlanceModifier.fillMaxSize(),
                verticalAlignment = Alignment.CenterVertically
            ) {
                Column(
                    modifier = GlanceModifier.width(60.dp),
                    horizontalAlignment = Alignment.CenterHorizontally
                ) {
                    Text(
                        text = driver.displayNumber,
                        style = TextStyle(color = r, fontSize = 36.sp, fontWeight = FontWeight.Bold)
                    )
                }
                Column(modifier = GlanceModifier.defaultWeight()) {
                    Text(
                        text = "FAVORITE DRIVER",
                        style = TextStyle(color = r, fontSize = 10.sp, fontWeight = FontWeight.Bold)
                    )
                    Spacer(modifier = GlanceModifier.height(2.dp))
                    Text(
                        text = driver.fullName,
                        style = TextStyle(color = w, fontSize = 16.sp, fontWeight = FontWeight.Bold),
                        maxLines = 1
                    )
                    driver.constructorName?.let {
                        Text(text = it, style = TextStyle(color = g, fontSize = 12.sp), maxLines = 1)
                    }
                    val info = buildString {
                        driver.position?.let { append("P${it.toOrdinal()}") }
                        if (driver.position != null && driver.points != null) append(" · ")
                        driver.points?.let { append("${it.formatPoints()} pts") }
                    }
                    if (info.isNotEmpty()) {
                        Spacer(modifier = GlanceModifier.height(2.dp))
                        Text(text = info, style = TextStyle(color = w, fontSize = 12.sp))
                    }
                }
            }
        }
    }
}
