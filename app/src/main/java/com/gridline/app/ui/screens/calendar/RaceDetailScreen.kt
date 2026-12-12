package com.gridline.app.ui.screens.calendar

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.gridline.app.GridLineApplication
import com.gridline.app.domain.model.Race
import com.gridline.app.ui.components.*
import com.gridline.app.ui.theme.*
import com.gridline.app.util.formatRaceDate
import com.gridline.app.util.formatSessionDateTime

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun RaceDetailScreen(
    season: String,
    round: Int,
    onBack: () -> Unit
) {
    val app = androidx.compose.ui.platform.LocalContext.current.applicationContext as GridLineApplication
    var race by remember { mutableStateOf<Race?>(null) }

    LaunchedEffect(season, round) {
        race = app.appModule.raceRepository.getRaceByRound(season, round)
    }

    Scaffold(
        topBar = {
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 8.dp, vertical = 8.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                IconButton(onClick = onBack) {
                    Icon(Icons.AutoMirrored.Filled.ArrowBack, "Back", tint = GridlineTextPrimary)
                }
                Text("Race Weekend", style = MaterialTheme.typography.titleMedium, color = GridlineTextPrimary)
            }
        }
    ) { paddingValues ->
        val r = race
        if (r == null) {
            LoadingScreen(modifier = Modifier.padding(paddingValues))
        } else {
            Column(
                modifier = Modifier
                    .padding(paddingValues)
                    .verticalScroll(rememberScrollState())
            ) {
                // Race header
                Column(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(16.dp)
                ) {
                    Text(
                        text = "Round ${r.round}",
                        style = MaterialTheme.typography.labelMedium,
                        color = GridlineAccent
                    )
                    Text(
                        text = r.raceName,
                        style = MaterialTheme.typography.headlineMedium,
                        fontWeight = FontWeight.Bold,
                        color = GridlineTextPrimary
                    )
                    Text(
                        text = r.circuit.circuitName,
                        style = MaterialTheme.typography.titleSmall,
                        color = GridlineTextSecondary
                    )
                    Text(
                        text = r.circuit.location,
                        style = MaterialTheme.typography.bodySmall,
                        color = GridlineTextTertiary
                    )
                    Spacer(modifier = Modifier.height(4.dp))
                    Text(
                        text = r.date.formatRaceDate(),
                        style = MaterialTheme.typography.bodyMedium,
                        color = GridlineTextPrimary
                    )
                }

                AccentBar(modifier = Modifier.padding(horizontal = 16.dp))
                Spacer(modifier = Modifier.height(16.dp))

                // Circuit info
                GridLineCard {
                    Text(
                        text = "Circuit",
                        style = MaterialTheme.typography.titleSmall,
                        fontWeight = FontWeight.Bold,
                        color = GridlineTextPrimary
                    )
                    Spacer(modifier = Modifier.height(8.dp))
                    InfoRow("Name", r.circuit.circuitName)
                    InfoRow("Location", r.circuit.location)
                    r.circuit.lat?.let { lat ->
                        r.circuit.lng?.let { lng ->
                            InfoRow("Coordinates", "%.4f, %.4f".format(lat, lng))
                        }
                    }
                }

                Spacer(modifier = Modifier.height(16.dp))

                // Session schedule
                if (r.sessions.isNotEmpty()) {
                    SectionHeader(title = "Session Schedule")
                    GridLineCard {
                        r.sessions.forEachIndexed { index, session ->
                            Row(
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .padding(vertical = 8.dp),
                                verticalAlignment = Alignment.CenterVertically
                            ) {
                                Text(
                                    text = session.type.shortName,
                                    style = MaterialTheme.typography.labelSmall,
                                    fontWeight = FontWeight.Bold,
                                    color = GridlineAccent,
                                    modifier = Modifier.width(40.dp)
                                )
                                Column(modifier = Modifier.weight(1f)) {
                                    Text(
                                        text = session.type.displayName,
                                        style = MaterialTheme.typography.bodyMedium,
                                        color = GridlineTextPrimary
                                    )
                                    Text(
                                        text = formatSessionDateTime(session.date, session.time),
                                        style = MaterialTheme.typography.bodySmall,
                                        color = GridlineTextSecondary
                                    )
                                }
                            }
                            if (index < r.sessions.lastIndex) {
                                HorizontalDivider(color = GridlineBorder.copy(alpha = 0.3f))
                            }
                        }
                    }
                }

                Spacer(modifier = Modifier.height(24.dp))
            }
        }
    }
}

@Composable
private fun InfoRow(label: String, value: String) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .padding(vertical = 4.dp),
        horizontalArrangement = Arrangement.SpaceBetween
    ) {
        Text(text = label, style = MaterialTheme.typography.bodySmall, color = GridlineTextSecondary)
        Text(text = value, style = MaterialTheme.typography.bodySmall, color = GridlineTextPrimary)
    }
}
