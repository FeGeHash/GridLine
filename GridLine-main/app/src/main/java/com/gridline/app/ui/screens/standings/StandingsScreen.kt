package com.gridline.app.ui.screens.standings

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

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun StandingsScreen(
    viewModel: StandingsViewModel = viewModel()
) {
    val uiState by viewModel.uiState.collectAsState()

    Column {
        Text(
            text = "Standings",
            style = MaterialTheme.typography.headlineMedium,
            color = GridlineTextPrimary,
            modifier = Modifier.padding(horizontal = 16.dp, vertical = 16.dp)
        )
        AccentBar()

        // Tabs
        TabRow(
            selectedTabIndex = uiState.selectedTab,
            containerColor = GridlineBackgroundPrimary,
            contentColor = GridlineTextPrimary,
            divider = {}
        ) {
            Tab(
                selected = uiState.selectedTab == 0,
                onClick = { viewModel.selectTab(0) },
                text = {
                    Text(
                        "Drivers",
                        color = if (uiState.selectedTab == 0) GridlineAccent else GridlineTextSecondary
                    )
                }
            )
            Tab(
                selected = uiState.selectedTab == 1,
                onClick = { viewModel.selectTab(1) },
                text = {
                    Text(
                        "Constructors",
                        color = if (uiState.selectedTab == 1) GridlineAccent else GridlineTextSecondary
                    )
                }
            )
        }

        if (uiState.isLoading) {
            LoadingScreen()
        } else if (uiState.selectedTab == 0) {
            // Driver standings
            LazyColumn(contentPadding = PaddingValues(vertical = 8.dp)) {
                items(uiState.driverStandings, key = { it.driverId }) { standing ->
                    StandingsRow(
                        position = standing.position,
                        name = standing.driverName,
                        subtitle = standing.constructorName,
                        points = standing.points,
                        constructorId = standing.constructorId
                    )
                    HorizontalDivider(color = GridlineBorder.copy(alpha = 0.3f))
                }
            }
        } else {
            // Constructor standings
            LazyColumn(contentPadding = PaddingValues(vertical = 8.dp)) {
                items(uiState.constructorStandings, key = { it.constructorId }) { standing ->
                    StandingsRow(
                        position = standing.position,
                        name = standing.constructorName,
                        subtitle = standing.nationality,
                        points = standing.points,
                        constructorId = standing.constructorId
                    )
                    HorizontalDivider(color = GridlineBorder.copy(alpha = 0.3f))
                }
            }
        }
    }
}
