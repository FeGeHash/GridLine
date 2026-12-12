package com.gridline.app.ui.components

import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.*
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.gridline.app.ui.theme.*

/**
 * Premium grid-line background effect for cards and surfaces.
 */
@Composable
fun GridBackground(
    modifier: Modifier = Modifier,
    theme: AppTheme = LocalAppTheme.current,
    content: @Composable BoxScope.() -> Unit
) {
    val accent = theme.accentPrimary
    val accentAlpha = accent.copy(alpha = 0.08f)

    Box(
        modifier = modifier
            .fillMaxWidth()
            .drawBehind {
                // Subtle grid lines
                val strokeWidth = 1.dp.toPx()
                val gridSize = 24.dp.toPx()
                val width = size.width
                val height = size.height

                // Vertical lines
                var x = gridSize
                while (x < width) {
                    drawLine(
                        color = accentAlpha,
                        start = Offset(x, 0f),
                        end = Offset(x, height),
                        strokeWidth = strokeWidth
                    )
                    x += gridSize
                }
                // Horizontal lines
                var y = gridSize
                while (y < height) {
                    drawLine(
                        color = accentAlpha,
                        start = Offset(0f, y),
                        end = Offset(width, y),
                        strokeWidth = strokeWidth
                    )
                    y += gridSize
                }
            }
    ) {
        content()
    }
}

/**
 * Premium card with gradient border effect.
 */
@Composable
fun PremiumCard(
    modifier: Modifier = Modifier,
    theme: AppTheme = LocalAppTheme.current,
    cornerRadius: Dp = 16.dp,
    showGrid: Boolean = true,
    content: @Composable ColumnScope.() -> Unit
) {
    val surface = ThemeManager.backgroundFor(theme, SurfaceLevel.Elevated)
    val border = theme.borderSubtle
    val accent = theme.accentPrimary

    Column(
        modifier = modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(cornerRadius))
            .background(surface)
            .border(1.dp, border, RoundedCornerShape(cornerRadius))
            .padding(16.dp)
    ) {
        if (showGrid) {
            // Subtle top accent line
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(2.dp)
                    .background(
                        Brush.horizontalGradient(
                            colors = listOf(
                                accent.copy(alpha = 0.6f),
                                accent.copy(alpha = 0.1f),
                                Color.Transparent
                            )
                        )
                    )
            )
            Spacer(modifier = Modifier.height(12.dp))
        }
        content()
    }
}

/**
 * Section header with accent underline.
 */
@Composable
fun PremiumSectionHeader(
    title: String,
    theme: AppTheme = LocalAppTheme.current,
    subtitle: String? = null,
    actionLabel: String? = null,
    onAction: (() -> Unit)? = null
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .padding(horizontal = 16.dp, vertical = 12.dp),
        horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = Alignment.CenterVertically
    ) {
        Column {
            Text(
                text = title.uppercase(),
                style = MaterialTheme.typography.labelMedium,
                fontWeight = FontWeight.Bold,
                color = theme.accentPrimary
            )
            if (subtitle != null) {
                Spacer(modifier = Modifier.height(2.dp))
                Text(
                    text = subtitle,
                    style = MaterialTheme.typography.bodySmall,
                    color = TextSecondary
                )
            }
        }
        if (actionLabel != null && onAction != null) {
            TextButton(onClick = onAction) {
                Text(
                    text = actionLabel,
                    style = MaterialTheme.typography.labelMedium,
                    color = theme.accentPrimary
                )
            }
        }
    }
}

/**
 * Animated driver number display with team color.
 */
@Composable
fun DriverNumberDisplay(
    number: String,
    constructorId: String?,
    theme: AppTheme = LocalAppTheme.current,
    modifier: Modifier = Modifier,
    size: Dp = 64.dp
) {
    val teamColor = if (constructorId != null) getTeamColor(constructorId) else theme.accentPrimary

    Box(
        modifier = modifier
            .size(size)
            .clip(RoundedCornerShape(12.dp))
            .background(
                Brush.verticalGradient(
                    colors = listOf(
                        teamColor.copy(alpha = 0.2f),
                        teamColor.copy(alpha = 0.05f)
                    )
                )
            )
            .border(1.dp, teamColor.copy(alpha = 0.3f), RoundedCornerShape(12.dp)),
        contentAlignment = Alignment.Center
    ) {
        Text(
            text = number,
            style = MaterialTheme.typography.displayMedium,
            fontWeight = FontWeight.ExtraBold,
            color = teamColor
        )
    }
}

/**
 * Premium stat row with divider.
 */
@Composable
fun StatRow(
    stats: List<Pair<String, String>>,
    theme: AppTheme = LocalAppTheme.current,
    modifier: Modifier = Modifier
) {
    Row(
        modifier = modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.SpaceEvenly
    ) {
        stats.forEachIndexed { index, (label, value) ->
            Column(
                horizontalAlignment = Alignment.CenterHorizontally,
                modifier = Modifier.weight(1f)
            ) {
                Text(
                    text = value,
                    style = MaterialTheme.typography.titleLarge,
                    fontWeight = FontWeight.Bold,
                    color = TextPrimary
                )
                Text(
                    text = label.uppercase(),
                    style = MaterialTheme.typography.labelSmall,
                    color = TextMuted
                )
            }
            if (index < stats.lastIndex) {
                Box(
                    modifier = Modifier
                        .width(1.dp)
                        .height(32.dp)
                        .background(theme.borderSubtle)
                )
            }
        }
    }
}

/**
 * Animated loading shimmer effect.
 */
@Composable
fun ShimmerEffect(modifier: Modifier = Modifier) {
    val shimmerProgress = remember { androidx.compose.animation.core.MutableTransitionState(false).apply { targetState = true } }
    val progress by animateFloatAsState(
        targetValue = if (shimmerProgress.currentState) 1f else 0f,
        animationSpec = tween(durationMillis = 1500, delayMillis = 500),
        label = "shimmer"
    )

    Box(
        modifier = modifier
            .background(
                Brush.horizontalGradient(
                    colors = listOf(
                        DarkTitanium.copy(alpha = 0.5f),
                        Graphite.copy(alpha = 0.8f),
                        DarkTitanium.copy(alpha = 0.5f)
                    ),
                    startX = 0f,
                    endX = 1000f
                )
            )
    )
}

/**
 * Position badge for standings.
 */
@Composable
fun PositionBadge(
    position: Int,
    theme: AppTheme = LocalAppTheme.current,
    modifier: Modifier = Modifier
) {
    val (bgColor, textColor) = when (position) {
        1 -> theme.accentPrimary to TextPrimary
        2 -> theme.accentSecondary to TextPrimary
        3 -> theme.accentTertiary to TextPrimary
        else -> Graphite to TextSecondary
    }

    Box(
        modifier = modifier
            .size(32.dp)
            .clip(RoundedCornerShape(8.dp))
            .background(bgColor),
        contentAlignment = Alignment.Center
    ) {
        Text(
            text = "$position",
            style = MaterialTheme.typography.titleMedium,
            fontWeight = FontWeight.Bold,
            color = textColor
        )
    }
}
