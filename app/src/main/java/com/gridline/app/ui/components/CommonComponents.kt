package com.gridline.app.ui.components

import androidx.compose.animation.core.*
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.gridline.app.domain.model.Driver
import com.gridline.app.domain.model.Race
import com.gridline.app.ui.theme.*
import com.gridline.app.util.calculateCountdown
import com.gridline.app.util.formatPoints
import com.gridline.app.util.formatRaceDate
import com.gridline.app.util.toOrdinal

/**
 * Loading indicator shown while data is being fetched.
 */
@Composable
fun LoadingScreen(modifier: Modifier = Modifier) {
    Box(
        modifier = modifier.fillMaxSize(),
        contentAlignment = Alignment.Center
    ) {
        Column(horizontalAlignment = Alignment.CenterHorizontally) {
            CircularProgressIndicator(
                color = GridlineAccent,
                modifier = Modifier.size(48.dp)
            )
            Spacer(modifier = Modifier.height(16.dp))
            Text(
                text = "Loading…",
                style = MaterialTheme.typography.bodyMedium,
                color = GridlineTextSecondary
            )
        }
    }
}

/**
 * Error screen with retry button.
 */
@Composable
fun ErrorScreen(
    message: String = "Failed to load data",
    onRetry: (() -> Unit)? = null,
    modifier: Modifier = Modifier
) {
    Box(
        modifier = modifier.fillMaxSize(),
        contentAlignment = Alignment.Center
    ) {
        Column(horizontalAlignment = Alignment.CenterHorizontally) {
            Text(
                text = "⚠",
                style = MaterialTheme.typography.headlineLarge,
                color = GridlineAccent
            )
            Spacer(modifier = Modifier.height(12.dp))
            Text(
                text = message,
                style = MaterialTheme.typography.bodyLarge,
                color = GridlineTextSecondary
            )
            if (onRetry != null) {
                Spacer(modifier = Modifier.height(16.dp))
                Button(
                    onClick = onRetry,
                    colors = ButtonDefaults.buttonColors(
                        containerColor = GridlineAccent,
                        contentColor = GridlineTextPrimary
                    ),
                    shape = RoundedCornerShape(8.dp)
                ) {
                    Text("Retry")
                }
            }
        }
    }
}

/**
 * Empty state screen.
 */
@Composable
fun EmptyState(
    message: String = "No data available",
    modifier: Modifier = Modifier
) {
    Box(
        modifier = modifier.fillMaxSize(),
        contentAlignment = Alignment.Center
    ) {
        Text(
            text = message,
            style = MaterialTheme.typography.bodyLarge,
            color = GridlineTextSecondary
        )
    }
}

/**
 * Section header used across screens.
 */
@Composable
fun SectionHeader(
    title: String,
    modifier: Modifier = Modifier,
    actionLabel: String? = null,
    onAction: (() -> Unit)? = null
) {
    Row(
        modifier = modifier
            .fillMaxWidth()
            .padding(horizontal = 16.dp, vertical = 12.dp),
        horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = Alignment.CenterVertically
    ) {
        Text(
            text = title,
            style = MaterialTheme.typography.titleMedium,
            color = GridlineTextPrimary,
            fontWeight = FontWeight.Bold
        )
        if (actionLabel != null && onAction != null) {
            Text(
                text = actionLabel,
                style = MaterialTheme.typography.labelMedium,
                color = GridlineAccent,
                modifier = Modifier.clickable(onClick = onAction)
            )
        }
    }
}

/**
 * Card container used throughout the app.
 */
@Composable
fun GridLineCard(
    modifier: Modifier = Modifier,
    content: @Composable ColumnScope.() -> Unit
) {
    Column(
        modifier = modifier
            .fillMaxWidth()
            .padding(horizontal = 16.dp)
            .clip(RoundedCornerShape(12.dp))
            .background(GridlineBackgroundSecondary)
            .border(1.dp, GridlineBorder, RoundedCornerShape(12.dp))
            .padding(16.dp),
        content = content
    )
}

/**
 * Countdown display widget.
 */
@Composable
fun CountdownDisplay(
    targetDate: String,
    targetTime: String?,
    modifier: Modifier = Modifier,
    theme: AppTheme = LocalAppTheme.current
) {
    var countdown by remember { mutableStateOf(calculateCountdown(targetDate, targetTime)) }

    // Recompose every minute for countdown update
    LaunchedEffect(targetDate, targetTime) {
        while (true) {
            countdown = calculateCountdown(targetDate, targetTime)
            kotlinx.coroutines.delay(60_000)
        }
    }

    if (countdown != null) {
        Row(
            modifier = modifier,
            horizontalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            val parts = countdown!!.split(" ")
            parts.forEachIndexed { index, part ->
                if (index > 0) {
                    Text(
                        text = "·",
                        style = MaterialTheme.typography.bodySmall,
                        color = GridlineTextTertiary
                    )
                }
                Text(
                    text = part,
                    style = MaterialTheme.typography.titleMedium,
                    fontWeight = FontWeight.Bold,
                    color = GridlineAccent
                )
            }
        }
    } else {
        Text(
            text = "Race started",
            style = MaterialTheme.typography.bodyMedium,
            color = GridlineTextSecondary
        )
    }
}

/**
 * Driver list item card.
 */
@Composable
fun DriverListItem(
    driver: Driver,
    onClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    Row(
        modifier = modifier
            .fillMaxWidth()
            .clickable(onClick = onClick)
            .padding(horizontal = 16.dp, vertical = 12.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        // Driver number
        Text(
            text = driver.displayNumber,
            style = MaterialTheme.typography.titleLarge,
            fontWeight = FontWeight.Bold,
            color = if (driver.constructorId != null) getTeamColor(driver.constructorId) else GridlineTextSecondary,
            modifier = Modifier.width(40.dp)
        )

        Spacer(modifier = Modifier.width(12.dp))

        // Driver info
        Column(modifier = Modifier.weight(1f)) {
            Text(
                text = driver.fullName,
                style = MaterialTheme.typography.bodyLarge,
                fontWeight = FontWeight.SemiBold,
                color = GridlineTextPrimary,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis
            )
            if (driver.constructorName != null) {
                Text(
                    text = driver.constructorName,
                    style = MaterialTheme.typography.bodySmall,
                    color = GridlineTextSecondary,
                    maxLines = 1
                )
            }
        }

        // Team color indicator
        if (driver.constructorId != null) {
            Box(
                modifier = Modifier
                    .width(4.dp)
                    .height(32.dp)
                    .clip(RoundedCornerShape(2.dp))
                    .background(getTeamColor(driver.constructorId))
            )
        }
    }
}

/**
 * Race card for calendar list.
 */
@Composable
fun RaceCard(
    race: Race,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    isNext: Boolean = false
) {
    Row(
        modifier = modifier
            .fillMaxWidth()
            .clickable(onClick = onClick)
            .clip(RoundedCornerShape(12.dp))
            .background(
                if (isNext) GridlineBackgroundTertiary
                else GridlineBackgroundSecondary
            )
            .then(
                if (isNext) Modifier.border(1.dp, GridlineAccent.copy(alpha = 0.5f), RoundedCornerShape(12.dp))
                else Modifier.border(1.dp, GridlineBorder, RoundedCornerShape(12.dp))
            )
            .padding(16.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        // Round number
        Box(
            modifier = Modifier
                .size(40.dp)
                .clip(RoundedCornerShape(8.dp))
                .background(
                    if (isNext) GridlineAccent
                    else GridlineBackgroundPrimary
                ),
            contentAlignment = Alignment.Center
        ) {
            Text(
                text = "R${race.round}",
                style = MaterialTheme.typography.labelMedium,
                fontWeight = FontWeight.Bold,
                color = GridlineTextPrimary
            )
        }

        Spacer(modifier = Modifier.width(12.dp))

        Column(modifier = Modifier.weight(1f)) {
            Text(
                text = race.raceName,
                style = MaterialTheme.typography.bodyLarge,
                fontWeight = FontWeight.SemiBold,
                color = GridlineTextPrimary,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis
            )
            Text(
                text = race.circuit.location,
                style = MaterialTheme.typography.bodySmall,
                color = GridlineTextSecondary,
                maxLines = 1
            )
            Text(
                text = race.date.formatRaceDate(),
                style = MaterialTheme.typography.bodySmall,
                color = if (isNext) GridlineAccent else GridlineTextTertiary
            )
        }

        if (isNext) {
            Spacer(modifier = Modifier.width(8.dp))
            CountdownDisplay(
                targetDate = race.date,
                targetTime = race.time
            )
        }
    }
}

/**
 * Standings row for driver or constructor.
 */
@Composable
fun StandingsRow(
    position: Int,
    name: String,
    subtitle: String?,
    points: Double,
    constructorId: String?,
    modifier: Modifier = Modifier,
    onClick: (() -> Unit)? = null
) {
    Row(
        modifier = modifier
            .fillMaxWidth()
            .then(if (onClick != null) Modifier.clickable(onClick = onClick) else Modifier)
            .padding(horizontal = 16.dp, vertical = 10.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Text(
            text = position.toOrdinal(),
            style = MaterialTheme.typography.bodyMedium,
            fontWeight = FontWeight.Bold,
            color = when (position) {
                1 -> GridlineAccent
                2, 3 -> GridlineTextPrimary
                else -> GridlineTextSecondary
            },
            modifier = Modifier.width(36.dp)
        )

        // Team color indicator
        if (constructorId != null) {
            Box(
                modifier = Modifier
                    .width(3.dp)
                    .height(24.dp)
                    .clip(RoundedCornerShape(1.5.dp))
                    .background(getTeamColor(constructorId))
            )
            Spacer(modifier = Modifier.width(10.dp))
        }

        Column(modifier = Modifier.weight(1f)) {
            Text(
                text = name,
                style = MaterialTheme.typography.bodyMedium,
                fontWeight = FontWeight.Medium,
                color = GridlineTextPrimary,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis
            )
            if (subtitle != null) {
                Text(
                    text = subtitle,
                    style = MaterialTheme.typography.bodySmall,
                    color = GridlineTextSecondary,
                    maxLines = 1
                )
            }
        }

        Text(
            text = points.formatPoints(),
            style = MaterialTheme.typography.bodyMedium,
            fontWeight = FontWeight.Bold,
            color = GridlineTextPrimary
        )
        Text(
            text = " pts",
            style = MaterialTheme.typography.bodySmall,
            color = GridlineTextSecondary
        )
    }
}

/**
 * Gradient accent bar for visual interest.
 */
@Composable
fun AccentBar(
    modifier: Modifier = Modifier,
    height: androidx.compose.ui.unit.Dp = 3.dp
) {
    Box(
        modifier = modifier
            .fillMaxWidth()
            .height(height)
            .background(
                Brush.horizontalGradient(
                    colors = listOf(
                        GridlineAccent,
                        GridlineAccent.copy(alpha = 0.3f),
                        Color.Transparent
                    )
                )
            )
    )
}
