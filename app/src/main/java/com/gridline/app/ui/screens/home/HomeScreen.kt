package com.gridline.app.ui.screens.home

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import com.gridline.app.ui.components.*
import com.gridline.app.ui.theme.*
import com.gridline.app.util.formatRaceDate
import com.gridline.app.util.formatSessionDateTime
import com.gridline.app.util.formatPoints
import com.gridline.app.util.toOrdinal

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun HomeScreen(
    onNavigateToDriver: (String) -> Unit,
    onNavigateToRace: (String, Int) -> Unit,
    onNavigateToCalendar: () -> Unit,
    onNavigateToStandings: () -> Unit,
    viewModel: HomeViewModel = viewModel()
) {
    val uiState by viewModel.uiState.collectAsState()
    val theme = viewModel.theme.collectAsState(initial = AppTheme.CARBON).value

    Scaffold(
        topBar = {
            Column(
                modifier = Modifier.background(ObsidianBlack)
            ) {
                // Premium header
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(horizontal = 20.dp, vertical = 24.dp),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Column {
                        Text(
                            text = "GRIDLINE",
                            style = MaterialTheme.typography.headlineMedium,
                            fontWeight = FontWeight.ExtraBold,
                            color = TextPrimary
                        )
                        Text(
                            text = "YOUR RACE. YOUR GRID.",
                            style = MaterialTheme.typography.labelSmall,
                            color = theme.accentPrimary,
                            fontWeight = FontWeight.Medium
                        )
                    }
                }
                // Gradient accent bar
                Box(
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(2.dp)
                        .background(
                            Brush.horizontalGradient(
                                colors = listOf(
                                    theme.accentPrimary,
                                    theme.accentPrimary.copy(alpha = 0.5f),
                                    Color.Transparent
                                )
                            )
                        )
                )
            }
        }
    ) { paddingValues ->
        if (uiState.isLoading) {
            LoadingScreen(modifier = Modifier.padding(paddingValues))
        } else {
            Column(
                modifier = Modifier
                    .padding(paddingValues)
                    .verticalScroll(rememberScrollState())
                    .background(ObsidianBlack)
            ) {
                // Favorite Driver Section - Premium Card
                PremiumSectionHeader(
                    title = "Favorite Driver",
                    subtitle = uiState.favoriteDriver?.fullName ?: "Select in Settings",
                    actionLabel = "View Profile",
                    onAction = { uiState.favoriteDriver?.let { onNavigateToDriver(it.driverId) } }
                )
                uiState.favoriteDriver?.let { driver ->
                    val standing = uiState.favoriteDriverStanding
                    PremiumCard(theme = theme) {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            // Large driver portrait
                            DriverPortrait(
                                driver = driver,
                                size = 88.dp,
                                cropStyle = PortraitCrop.ROUNDED
                            )
                            Spacer(modifier = Modifier.width(16.dp))
                            Column(modifier = Modifier.weight(1f)) {
                                Text(
                                    text = driver.fullName,
                                    style = MaterialTheme.typography.titleLarge,
                                    fontWeight = FontWeight.Bold,
                                    color = TextPrimary
                                )
                                if (driver.constructorName != null) {
                                    Row(verticalAlignment = Alignment.CenterVertically) {
                                        Box(
                                            modifier = Modifier
                                                .size(8.dp)
                                                .background(getTeamColor(driver.constructorId))
                                        )
                                        Spacer(modifier = Modifier.width(6.dp))
                                        Text(
                                            text = driver.constructorName,
                                            style = MaterialTheme.typography.bodySmall,
                                            color = TextSecondary
                                        )
                                    }
                                }
                                // Standing stats
                                if (standing != null) {
                                    Spacer(modifier = Modifier.height(8.dp))
                                    Row(
                                        horizontalArrangement = Arrangement.spacedBy(16.dp)
                                    ) {
                                        StatPill(
                                            label = "POS",
                                            value = "P${standing.position}",
                                            theme = theme
                                        )
                                        StatPill(
                                            label = "PTS",
                                            value = standing.points.formatPoints(),
                                            theme = theme
                                        )
                                        StatPill(
                                            label = "WINS",
                                            value = "${standing.wins}",
                                            theme = theme
                                        )
                                    }
                                }
                            }
                        }
                    }
                } ?: run {
                    PremiumCard(theme = theme) {
                        Text(
                            text = "Select a favorite driver in Settings",
                            style = MaterialTheme.typography.bodyMedium,
                            color = TextSecondary,
                            modifier = Modifier.padding(vertical = 16.dp)
                        )
                    }
                }
                Spacer(modifier = Modifier.height(8.dp))

                // Next Race Section
                uiState.nextRace?.let { race ->
                    PremiumSectionHeader(title = "Next Race")
                    PremiumCard(theme = theme) {
                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.SpaceBetween,
                            verticalAlignment = Alignment.Top
                        ) {
                            Column(modifier = Modifier.weight(1f)) {
                                Text(
                                    text = "R${race.round}",
                                    style = MaterialTheme.typography.labelMedium,
                                    fontWeight = FontWeight.Bold,
                                    color = theme.accentPrimary
                                )
                                Spacer(modifier = Modifier.height(4.dp))
                                Text(
                                    text = race.raceName,
                                    style = MaterialTheme.typography.titleLarge,
                                    fontWeight = FontWeight.Bold,
                                    color = TextPrimary
                                )
                                Spacer(modifier = Modifier.height(4.dp))
                                Text(
                                    text = race.circuit.circuitName,
                                    style = MaterialTheme.typography.bodyMedium,
                                    color = TextSecondary
                                )
                                Text(
                                    text = race.circuit.location,
                                    style = MaterialTheme.typography.bodySmall,
                                    color = TextMuted
                                )
                                Spacer(modifier = Modifier.height(8.dp))
                                Text(
                                    text = race.date.formatRaceDate(),
                                    style = MaterialTheme.typography.labelLarge,
                                    color = TextPrimary
                                )
                            }
                            // Countdown
                            Column(horizontalAlignment = Alignment.End) {
                                CountdownDisplay(
                                    targetDate = race.date,
                                    targetTime = race.time,
                                    theme = theme
                                )
                            }
                        }
                    }
                    Spacer(modifier = Modifier.height(8.dp))
                }

                // Championship Section
                if (uiState.driverStandings.isNotEmpty()) {
                    PremiumSectionHeader(
                        title = "Championship",
                        subtitle = "${uiState.driverStandings.size} drivers",
                        actionLabel = "View All",
                        onAction = onNavigateToStandings
                    )
                    PremiumCard(theme = theme, cornerRadius = 12.dp) {
                        uiState.driverStandings.forEachIndexed { index, standing ->
                            Row(
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .clickable { onNavigateToDriver(standing.driverId) }
                                    .padding(vertical = 12.dp),
                                verticalAlignment = Alignment.CenterVertically
                            ) {
                                PositionBadge(position = standing.position, theme = theme)
                                Spacer(modifier = Modifier.width(12.dp))
                                Column(modifier = Modifier.weight(1f)) {
                                    Text(
                                        text = standing.driverName,
                                        style = MaterialTheme.typography.bodyLarge,
                                        fontWeight = FontWeight.SemiBold,
                                        color = TextPrimary
                                    )
                                    standing.constructorName?.let {
                                        Row(verticalAlignment = Alignment.CenterVertically) {
                                            Box(
                                                modifier = Modifier
                                                    .size(6.dp)
                                                    .background(getTeamColor(standing.constructorId))
                                            )
                                            Spacer(modifier = Modifier.width(4.dp))
                                            Text(
                                                text = it,
                                                style = MaterialTheme.typography.bodySmall,
                                                color = TextSecondary
                                            )
                                        }
                                    }
                                }
                                Text(
                                    text = standing.points.formatPoints(),
                                    style = MaterialTheme.typography.titleMedium,
                                    fontWeight = FontWeight.Bold,
                                    color = TextPrimary
                                )
                            }
                            if (index < uiState.driverStandings.lastIndex) {
                                HorizontalDivider(color = theme.borderSubtle)
                            }
                        }
                    }
                    Spacer(modifier = Modifier.height(8.dp))
                }

                // Upcoming Sessions
                if (uiState.upcomingSessions.isNotEmpty()) {
                    PremiumSectionHeader(
                        title = "Upcoming Sessions",
                        actionLabel = "Calendar",
                        onAction = onNavigateToCalendar
                    )
                    PremiumCard(theme = theme, cornerRadius = 12.dp) {
                        uiState.upcomingSessions.forEach { (race, session) ->
                            Row(
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .clickable { onNavigateToRace(race.season, race.round) }
                                    .padding(vertical = 10.dp),
                                verticalAlignment = Alignment.CenterVertically
                            ) {
                                // Session type badge
                                Box(
                                    modifier = Modifier
                                        .width(44.dp)
                                        .height(28.dp)
                                        .clip(RoundedCornerShape(6.dp))
                                        .background(theme.accentPrimary.copy(alpha = 0.15f)),
                                    contentAlignment = Alignment.Center
                                ) {
                                    Text(
                                        text = session.type.shortName,
                                        style = MaterialTheme.typography.labelSmall,
                                        fontWeight = FontWeight.Bold,
                                        color = theme.accentPrimary
                                    )
                                }
                                Spacer(modifier = Modifier.width(12.dp))
                                Column(modifier = Modifier.weight(1f)) {
                                    Text(
                                        text = race.raceName,
                                        style = MaterialTheme.typography.bodyMedium,
                                        color = TextPrimary
                                    )
                                    Text(
                                        text = formatSessionDateTime(session.date, session.time),
                                        style = MaterialTheme.typography.bodySmall,
                                        color = TextSecondary
                                    )
                                }
                            }
                            HorizontalDivider(color = theme.borderSubtle)
                        }
                    }
                }

                Spacer(modifier = Modifier.height(32.dp))
            }
        }
    }
}

@Composable
private fun StatPill(
    label: String,
    value: String,
    theme: AppTheme = LocalAppTheme.current
) {
    Column(horizontalAlignment = Alignment.CenterHorizontally) {
        Text(
            text = label,
            style = MaterialTheme.typography.labelSmall,
            color = TextMuted
        )
        Text(
            text = value,
            style = MaterialTheme.typography.titleSmall,
            fontWeight = FontWeight.Bold,
            color = theme.accentPrimary
        )
    }
}
