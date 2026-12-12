package com.gridline.app.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.gridline.app.domain.model.Driver
import com.gridline.app.ui.theme.*

/**
 * Stylized driver portrait.
 * Since we cannot use copyrighted photographs, this creates a premium
 * motorsport-style portrait using:
 * - Team-colored gradient background
 * - Driver number
 * - Driver code
 * - Subtle grid pattern
 *
 * Designed so real photos can be plugged in later when licensed.
 */
@Composable
fun DriverPortrait(
    driver: Driver,
    modifier: Modifier = Modifier,
    size: Dp = 120.dp,
    showNumber: Boolean = true,
    cropStyle: PortraitCrop = PortraitCrop.CIRCLE,
    theme: AppTheme = LocalAppTheme.current
) {
    val teamColor = if (driver.constructorId != null) {
        getTeamColor(driver.constructorId)
    } else {
        theme.accentPrimary
    }

    val teamColorHex = if (driver.constructorId != null) {
        getTeamColorHex(driver.constructorId)
    } else {
        "#E10600"
    }

    val shape = when (cropStyle) {
        PortraitCrop.CIRCLE -> CircleShape
        PortraitCrop.SQUARE -> RoundedCornerShape(16.dp)
        PortraitCrop.ROUNDED -> RoundedCornerShape(24.dp)
    }

    Box(
        modifier = modifier
            .size(size)
            .clip(shape)
            .background(
                Brush.radialGradient(
                    colors = listOf(
                        teamColor.copy(alpha = 0.4f),
                        teamColor.copy(alpha = 0.15f),
                        ObsidianBlack
                    )
                )
            )
            .border(2.dp, teamColor.copy(alpha = 0.5f), shape),
        contentAlignment = Alignment.Center
    ) {
        // Grid pattern overlay
        GridBackground(modifier = Modifier.fillMaxSize()) {
            // Driver number
            Column(
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.Center
            ) {
                if (showNumber) {
                    Text(
                        text = driver.displayNumber,
                        style = MaterialTheme.typography.displayMedium,
                        fontWeight = FontWeight.ExtraBold,
                        color = teamColor,
                        modifier = Modifier.padding(bottom = 4.dp)
                    )
                }
                Text(
                    text = driver.shortName,
                    style = MaterialTheme.typography.labelLarge,
                    fontWeight = FontWeight.Bold,
                    color = TextPrimary,
                    textAlign = TextAlign.Center
                )
            }
        }
    }
}

enum class PortraitCrop {
    CIRCLE,
    SQUARE,
    ROUNDED
}

/**
 * Compact driver portrait for widgets and lists.
 */
@Composable
fun DriverPortraitCompact(
    driver: Driver,
    modifier: Modifier = Modifier,
    size: Dp = 48.dp
) {
    val teamColor = if (driver.constructorId != null) {
        getTeamColor(driver.constructorId)
    } else {
        LocalAppTheme.current.accentPrimary
    }

    Box(
        modifier = modifier
            .size(size)
            .clip(CircleShape)
            .background(
                Brush.verticalGradient(
                    colors = listOf(
                        teamColor.copy(alpha = 0.3f),
                        teamColor.copy(alpha = 0.1f)
                    )
                )
            )
            .border(1.5.dp, teamColor.copy(alpha = 0.4f), CircleShape),
        contentAlignment = Alignment.Center
    ) {
        Text(
            text = driver.displayNumber,
            style = MaterialTheme.typography.titleMedium,
            fontWeight = FontWeight.Bold,
            color = teamColor
        )
    }
}

/**
 * Team color indicator bar.
 */
@Composable
fun TeamColorBar(
    constructorId: String?,
    modifier: Modifier = Modifier,
    height: Dp = 4.dp
) {
    if (constructorId != null) {
        val teamColor = getTeamColor(constructorId)
        Box(
            modifier = modifier
                .fillMaxWidth()
                .height(height)
                .background(
                    Brush.horizontalGradient(
                        colors = listOf(
                            teamColor,
                            teamColor.copy(alpha = 0.5f),
                            Color.Transparent
                        )
                    )
                )
        )
    }
}
