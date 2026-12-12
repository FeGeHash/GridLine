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

    Scaffold(
        topBar = {
            Column {
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(horizontal = 16.dp, vertical = 16.dp),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Column {
                        Text(
                            text = "GRIDLINE",
                            style = MaterialTheme.typography.headlineMedium,
                            fontWeight = FontWeight.Bold,
                            color = GridlineTextPrimary
                        )
                        Text(
                            text = "YOUR RACE. YOUR GRID.",
                            style = MaterialTheme.typography.labelSmall,
                            color = GridlineTextSecondary
                        )
                    }
                }
                AccentBar()
            }
        }
    ) { paddingValues ->
        if (uiState.isLoading) {
            LoadingScreen(modifier = Modifier.padding(paddingValues))
        } else if (uiState.error != null) {
            ErrorScreen(
                message = uiState.error!!,
                onRetry = { viewModel.refresh() },
                modifier = Modifier.padding(paddingValues)
            )
        } else {
            Column(
                modifier = Modifier
                    .padding(paddingValues)
                    .verticalScroll(rememberScrollState())
            ) {
                // Next Race Section
                uiState.nextRace?.let { race ->
                    SectionHeader(title = "Next Race")
                    GridLineCard {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Column(modifier = Modifier.weight(1f)) {
                                Text(
                                    text = race.raceName,
                                    style = MaterialTheme.typography.titleMedium,
                                    fontWeight = FontWeight.Bold,
                                    color = GridlineTextPrimary
                                )
                                Text(
                                    text = race.circuit.circuitName,
                                    style = MaterialTheme.typography.bodySmall,
                                    color = GridlineTextSecondary
                                )
                                Text(
                                    text = race.date.formatRaceDate(),
                                    style = MaterialTheme.typography.bodySmall,
                                    color = GridlineTextTertiary
                                )
                                Spacer(modifier = Modifier.height(8.dp))
                                CountdownDisplay(
                                    targetDate = race.date,
                                    targetTime = race.time
                                )
                            }
                        }
                    }
                    Spacer(modifier = Modifier.height(8.dp))
                }

                // Favorite Driver Section
                SectionHeader(title = "Favorite Driver")
                uiState.favoriteDriver?.let { driver ->
                    GridLineCard(
                        modifier = Modifier.clickable { onNavigateToDriver(driver.driverId) }
                    ) {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Text(
                                text = driver.displayNumber,
                                style = MaterialTheme.typography.headlineLarge,
                                fontWeight = FontWeight.Bold,
                                color = if (driver.constructorId != null) getTeamColor(driver.constructorId) else GridlineAccent
                            )
                            Spacer(modifier = Modifier.width(16.dp))
                            Column {
                                Text(
                                    text = driver.fullName,
                                    style = MaterialTheme.typography.titleMedium,
                                    fontWeight = FontWeight.SemiBold,
                                    color = GridlineTextPrimary
                                )
                                if (driver.constructorName != null) {
                                    Text(
                                        text = driver.constructorName,
                                        style = MaterialTheme.typography.bodySmall,
                                        color = GridlineTextSecondary
                                    )
                                }
                            }
                        }
                    }
                } ?: run {
                    GridLineCard {
                        Text(
                            text = "Select a favorite driver in Settings",
                            style = MaterialTheme.typography.bodyMedium,
                            color = GridlineTextSecondary
                        )
                    }
                }
                Spacer(modifier = Modifier.height(8.dp))

                // Championship Section
                if (uiState.driverStandings.isNotEmpty()) {
                    SectionHeader(
                        title = "Championship",
                        actionLabel = "View All",
                        onAction = onNavigateToStandings
                    )
                    GridLineCard {
                        uiState.driverStandings.forEach { standing ->
                            StandingsRow(
                                position = standing.position,
                                name = standing.driverName,
                                subtitle = standing.constructorName,
                                points = standing.points,
                                constructorId = standing.constructorId,
                                onClick = { onNavigateToDriver(standing.driverId) }
                            )
                            if (standing != uiState.driverStandings.last()) {
                                HorizontalDivider(color = GridlineBorder.copy(alpha = 0.5f))
                            }
                        }
                    }
                    Spacer(modifier = Modifier.height(8.dp))
                }

                // Upcoming Sessions Section
                if (uiState.upcomingSessions.isNotEmpty()) {
                    SectionHeader(
                        title = "Upcoming Sessions",
                        actionLabel = "Calendar",
                        onAction = onNavigateToCalendar
                    )
                    GridLineCard {
                        uiState.upcomingSessions.forEach { (race, session) ->
                            Row(
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .clickable { onNavigateToRace(race.season, race.round) }
                                    .padding(vertical = 8.dp),
                                verticalAlignment = Alignment.CenterVertically
                            ) {
                                Text(
                                    text = session.type.shortName,
                                    style = MaterialTheme.typography.labelSmall,
                                    fontWeight = FontWeight.Bold,
                                    color = GridlineAccent,
                                    modifier = Modifier.width(36.dp)
                                )
                                Column(modifier = Modifier.weight(1f)) {
                                    Text(
                                        text = race.raceName,
                                        style = MaterialTheme.typography.bodySmall,
                                        color = GridlineTextPrimary,
                                        maxLines = 1
                                    )
                                    Text(
                                        text = formatSessionDateTime(session.date, session.time),
                                        style = MaterialTheme.typography.bodySmall,
                                        color = GridlineTextSecondary
                                    )
                                }
                            }
                        }
                    }
                }

                Spacer(modifier = Modifier.height(24.dp))
            }
        }
    }
}
