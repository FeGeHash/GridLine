package com.gridline.app.ui.screens.drivers

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Search
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import com.gridline.app.ui.components.*
import com.gridline.app.ui.theme.*

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun DriversScreen(
    onDriverClick: (String) -> Unit,
    onNavigateToTeams: () -> Unit = {},
    viewModel: DriversViewModel = viewModel()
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
                    Text(
                        text = "Drivers",
                        style = MaterialTheme.typography.headlineMedium,
                        color = GridlineTextPrimary
                    )
                    TextButton(onClick = onNavigateToTeams) {
                        Text("Teams", color = GridlineAccent)
                    }
                }
                AccentBar()
                // Search bar
                OutlinedTextField(
                    value = uiState.searchQuery,
                    onValueChange = { viewModel.updateSearchQuery(it) },
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(horizontal = 16.dp, vertical = 8.dp),
                    placeholder = { Text("Search drivers…", color = GridlineTextTertiary) },
                    leadingIcon = { Icon(Icons.Default.Search, contentDescription = null, tint = GridlineTextSecondary) },
                    colors = OutlinedTextFieldDefaults.colors(
                        focusedBorderColor = GridlineAccent,
                        unfocusedBorderColor = GridlineBorder,
                        cursorColor = GridlineAccent,
                        focusedTextColor = GridlineTextPrimary,
                        unfocusedTextColor = GridlineTextPrimary
                    ),
                    singleLine = true
                )
            }
        }
    ) { paddingValues ->
        if (uiState.isLoading) {
            LoadingScreen(modifier = Modifier.padding(paddingValues))
        } else if (uiState.error != null && uiState.drivers.isEmpty()) {
            ErrorScreen(
                message = uiState.error!!,
                onRetry = { viewModel.refresh() },
                modifier = Modifier.padding(paddingValues)
            )
        } else {
            LazyColumn(
                modifier = Modifier.padding(paddingValues),
                contentPadding = PaddingValues(vertical = 8.dp)
            ) {
                items(uiState.filteredDrivers, key = { it.driverId }) { driver ->
                    DriverListItem(
                        driver = driver,
                        onClick = { onDriverClick(driver.driverId) }
                    )
                    HorizontalDivider(color = GridlineBorder.copy(alpha = 0.3f))
                }
            }
        }
    }
}
