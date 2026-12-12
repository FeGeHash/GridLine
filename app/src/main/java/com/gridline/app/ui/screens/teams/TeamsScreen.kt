package com.gridline.app.ui.screens.teams

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import com.gridline.app.ui.components.*
import com.gridline.app.ui.theme.*

@Composable
fun TeamsScreen(
    onTeamClick: (String) -> Unit,
    viewModel: TeamsViewModel = viewModel()
) {
    val uiState by viewModel.uiState.collectAsState()

    Column {
        Text(
            text = "Teams",
            style = MaterialTheme.typography.headlineMedium,
            color = GridlineTextPrimary,
            modifier = Modifier.padding(horizontal = 16.dp, vertical = 16.dp)
        )
        AccentBar()

        if (uiState.isLoading) {
            LoadingScreen()
        } else if (uiState.standings.isNotEmpty()) {
            // Show standings-based list
            LazyColumn(
                contentPadding = PaddingValues(vertical = 8.dp)
            ) {
                items(uiState.standings, key = { it.constructorId }) { standing ->
                    StandingsRow(
                        position = standing.position,
                        name = standing.constructorName,
                        subtitle = standing.nationality,
                        points = standing.points,
                        constructorId = standing.constructorId,
                        onClick = { onTeamClick(standing.constructorId) }
                    )
                    HorizontalDivider(color = GridlineBorder.copy(alpha = 0.3f))
                }
            }
        } else if (uiState.constructors.isNotEmpty()) {
            // Fallback: show constructors without standings
            LazyColumn(
                contentPadding = PaddingValues(vertical = 8.dp)
            ) {
                items(uiState.constructors, key = { it.constructorId }) { constructor ->
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clickable { onTeamClick(constructor.constructorId) }
                            .padding(horizontal = 16.dp, vertical = 12.dp),
                        horizontalArrangement = Arrangement.spacedBy(12.dp)
                    ) {
                        Box(
                            modifier = Modifier
                                .size(32.dp)
                                .clip(RoundedCornerShape(6.dp))
                                .background(getTeamColor(constructor.constructorId))
                        )
                        Column {
                            Text(
                                text = constructor.name,
                                style = MaterialTheme.typography.bodyLarge,
                                color = GridlineTextPrimary
                            )
                            constructor.nationality?.let {
                                Text(
                                    text = it,
                                    style = MaterialTheme.typography.bodySmall,
                                    color = GridlineTextSecondary
                                )
                            }
                        }
                    }
                    HorizontalDivider(color = GridlineBorder.copy(alpha = 0.3f))
                }
            }
        } else {
            EmptyState(message = "No teams available")
        }
    }
}
