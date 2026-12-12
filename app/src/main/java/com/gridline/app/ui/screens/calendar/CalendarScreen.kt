package com.gridline.app.ui.screens.calendar

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import com.gridline.app.ui.components.*
import com.gridline.app.ui.theme.*

@Composable
fun CalendarScreen(
    onRaceClick: (String, Int) -> Unit,
    viewModel: CalendarViewModel = viewModel()
) {
    val uiState by viewModel.uiState.collectAsState()
    val today = java.time.LocalDate.now().toString()

    // Find the next race
    val nextRaceRound = uiState.races.firstOrNull { it.date >= today }?.round

    Column {
        Text(
            text = "Calendar",
            style = MaterialTheme.typography.headlineMedium,
            color = GridlineTextPrimary,
            modifier = Modifier.padding(horizontal = 16.dp, vertical = 16.dp)
        )
        AccentBar()

        if (uiState.isLoading) {
            LoadingScreen()
        } else if (uiState.error != null && uiState.races.isEmpty()) {
            ErrorScreen(
                message = uiState.error!!,
                onRetry = { viewModel.refresh() }
            )
        } else {
            LazyColumn(
                contentPadding = PaddingValues(vertical = 8.dp)
            ) {
                items(uiState.races, key = { "${it.season}_${it.round}" }) { race ->
                    RaceCard(
                        race = race,
                        onClick = { onRaceClick(race.season, race.round) },
                        isNext = race.round == nextRaceRound,
                        modifier = Modifier.padding(horizontal = 16.dp, vertical = 4.dp)
                    )
                }
            }
        }
    }
}
