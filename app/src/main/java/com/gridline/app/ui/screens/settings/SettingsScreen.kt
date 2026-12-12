package com.gridline.app.ui.screens.settings

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Check
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.Search
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import androidx.lifecycle.viewmodel.compose.viewModel
import com.gridline.app.domain.model.Constructor
import com.gridline.app.domain.model.Driver
import com.gridline.app.ui.components.AccentBar
import com.gridline.app.ui.theme.*

@Composable
fun SettingsScreen(
    onNavigateToWidgetStudio: () -> Unit,
    viewModel: SettingsViewModel = viewModel()
) {
    val uiState by viewModel.uiState.collectAsState()

    var showDriverPicker by remember { mutableStateOf(false) }
    var showTeamPicker by remember { mutableStateOf(false) }

    Column {
        Text(
            text = "Settings",
            style = MaterialTheme.typography.headlineMedium,
            color = GridlineTextPrimary,
            modifier = Modifier.padding(horizontal = 16.dp, vertical = 16.dp)
        )
        AccentBar()

        Column(
            modifier = Modifier
                .fillMaxSize()
                .verticalScroll(rememberScrollState())
                .padding(vertical = 8.dp)
        ) {
            // Favorites Section
            SettingsSectionHeader("Favorites")

            SettingsItem(
                title = "Favorite Driver",
                subtitle = uiState.favoriteDriverName ?: "Tap to select",
                onClick = { showDriverPicker = true }
            )

            SettingsItem(
                title = "Favorite Team",
                subtitle = uiState.favoriteConstructorName ?: "Tap to select",
                onClick = { showTeamPicker = true }
            )

            HorizontalDivider(color = GridlineBorder, modifier = Modifier.padding(vertical = 8.dp))

            // Widget Studio
            SettingsSectionHeader("Widgets")

            SettingsItem(
                title = "Widget Studio",
                subtitle = "Customize your home screen widgets",
                onClick = onNavigateToWidgetStudio
            )

            HorizontalDivider(color = GridlineBorder, modifier = Modifier.padding(vertical = 8.dp))

            // Notifications
            SettingsSectionHeader("Notifications")

            SwitchSettingItem(
                title = "Race Reminders",
                subtitle = "Get notified before race start",
                checked = uiState.raceReminderEnabled,
                onCheckedChange = { viewModel.setRaceReminder(it) }
            )

            SwitchSettingItem(
                title = "Qualifying Reminders",
                subtitle = "Get notified before qualifying",
                checked = uiState.qualifyingReminderEnabled,
                onCheckedChange = { viewModel.setQualifyingReminder(it) }
            )

            HorizontalDivider(color = GridlineBorder, modifier = Modifier.padding(vertical = 8.dp))

            // About
            SettingsSectionHeader("About")

            SettingsItem(
                title = "Version",
                subtitle = "1.0.0"
            )

            SettingsItem(
                title = "Data Provider",
                subtitle = "Jolpica F1 API (Free)"
            )

            Spacer(modifier = Modifier.height(32.dp))
        }
    }

    if (showDriverPicker) {
        DriverPickerDialog(
            primaryDrivers = uiState.primaryDrivers,
            reserveDrivers = uiState.reserveDrivers,
            selectedDriverId = uiState.favoriteDriverId,
            onDriverSelected = { driver ->
                viewModel.setFavoriteDriver(driver.driverId)
                showDriverPicker = false
            },
            onClear = {
                viewModel.clearFavoriteDriver()
                showDriverPicker = false
            },
            onDismiss = { showDriverPicker = false }
        )
    }

    if (showTeamPicker) {
        TeamPickerDialog(
            teams = uiState.availableTeams,
            selectedTeamId = uiState.favoriteConstructorId,
            onTeamSelected = { team ->
                viewModel.setFavoriteTeam(team.constructorId)
                showTeamPicker = false
            },
            onClear = {
                viewModel.clearFavoriteTeam()
                showTeamPicker = false
            },
            onDismiss = { showTeamPicker = false }
        )
    }
}

@Composable
private fun DriverPickerDialog(
    primaryDrivers: List<Driver>,
    reserveDrivers: List<Driver>,
    selectedDriverId: String?,
    onDriverSelected: (Driver) -> Unit,
    onClear: () -> Unit,
    onDismiss: () -> Unit
) {
    var searchQuery by remember { mutableStateOf("") }
    val allDrivers = primaryDrivers + reserveDrivers
    val filteredPrimary = remember(primaryDrivers, searchQuery) {
        if (searchQuery.isBlank()) primaryDrivers else primaryDrivers.filterMatches(searchQuery)
    }
    val filteredReserve = remember(reserveDrivers, searchQuery) {
        if (searchQuery.isBlank()) reserveDrivers else reserveDrivers.filterMatches(searchQuery)
    }

    Dialog(onDismissRequest = onDismiss) {
        Surface(
            modifier = Modifier
                .fillMaxWidth()
                .fillMaxHeight(0.8f),
            shape = RoundedCornerShape(16.dp),
            color = GridlineBackgroundSecondary
        ) {
            Column(modifier = Modifier.fillMaxSize().padding(16.dp)) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Column(modifier = Modifier.weight(1f)) {
                        Text(
                            text = "Select Favorite Driver",
                            style = MaterialTheme.typography.titleMedium,
                            fontWeight = FontWeight.Bold,
                            color = GridlineTextPrimary
                        )
                        if (allDrivers.isNotEmpty()) {
                            Text(
                                text = "${filteredPrimary.size + filteredReserve.size} of ${allDrivers.size} drivers",
                                style = MaterialTheme.typography.bodySmall,
                                color = GridlineTextSecondary
                            )
                        }
                    }
                    IconButton(onClick = onDismiss) {
                        Icon(Icons.Default.Close, "Close", tint = GridlineTextSecondary)
                    }
                }

                Spacer(modifier = Modifier.height(8.dp))

                OutlinedTextField(
                    value = searchQuery,
                    onValueChange = { searchQuery = it },
                    modifier = Modifier.fillMaxWidth(),
                    placeholder = { Text("Search drivers…", color = GridlineTextTertiary) },
                    leadingIcon = {
                        Icon(Icons.Default.Search, contentDescription = null, tint = GridlineTextSecondary)
                    },
                    trailingIcon = {
                        if (searchQuery.isNotEmpty()) {
                            IconButton(onClick = { searchQuery = "" }) {
                                Icon(Icons.Default.Close, contentDescription = "Clear search", tint = GridlineTextSecondary)
                            }
                        }
                    },
                    colors = OutlinedTextFieldDefaults.colors(
                        focusedBorderColor = GridlineAccent,
                        unfocusedBorderColor = GridlineBorder,
                        cursorColor = GridlineAccent,
                        focusedTextColor = GridlineTextPrimary,
                        unfocusedTextColor = GridlineTextPrimary
                    ),
                    singleLine = true
                )

                Spacer(modifier = Modifier.height(8.dp))

                if (allDrivers.isEmpty()) {
                    Box(
                        modifier = Modifier
                            .fillMaxWidth()
                            .weight(1f),
                        contentAlignment = Alignment.Center
                    ) {
                        Text("No drivers loaded yet", color = GridlineTextSecondary)
                    }
                } else {
                    LazyColumn(
                        modifier = Modifier
                            .fillMaxWidth()
                            .weight(1f),
                        contentPadding = PaddingValues(vertical = 4.dp)
                    ) {
                        if (searchQuery.isBlank()) {
                            item(key = "none_option") {
                                Row(
                                    modifier = Modifier
                                        .fillMaxWidth()
                                        .clickable { onClear() }
                                        .padding(vertical = 12.dp, horizontal = 8.dp),
                                    verticalAlignment = Alignment.CenterVertically
                                ) {
                                    Text(
                                        text = "None",
                                        style = MaterialTheme.typography.bodyLarge,
                                        color = GridlineTextSecondary,
                                        modifier = Modifier.weight(1f)
                                    )
                                    if (selectedDriverId == null) {
                                        Icon(Icons.Default.Check, "Selected", tint = GridlineAccent)
                                    }
                                }
                                HorizontalDivider(color = GridlineBorder.copy(alpha = 0.4f))
                            }
                        }

                        // Current Drivers section
                        if (filteredPrimary.isNotEmpty()) {
                            item(key = "current_header") {
                                SectionHeader("Current Drivers")
                            }
                            items(filteredPrimary, key = { "p_${it.driverId}" }) { driver ->
                                DriverPickerRow(
                                    driver = driver,
                                    isSelected = driver.driverId == selectedDriverId,
                                    onClick = { onDriverSelected(driver) }
                                )
                            }
                        }

                        // Reserve Drivers section
                        if (filteredReserve.isNotEmpty()) {
                            item(key = "reserve_header") {
                                SectionHeader("Reserve Drivers")
                            }
                            items(filteredReserve, key = { "r_${it.driverId}" }) { driver ->
                                DriverPickerRow(
                                    driver = driver,
                                    isSelected = driver.driverId == selectedDriverId,
                                    onClick = { onDriverSelected(driver) }
                                )
                            }
                        }

                        if (filteredPrimary.isEmpty() && filteredReserve.isEmpty()) {
                            item(key = "no_results") {
                                Box(
                                    modifier = Modifier
                                        .fillMaxWidth()
                                        .padding(vertical = 24.dp),
                                    contentAlignment = Alignment.Center
                                ) {
                                    Text("No matching drivers", color = GridlineTextSecondary)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun DriverPickerRow(
    driver: Driver,
    isSelected: Boolean,
    onClick: () -> Unit
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .clickable(onClick = onClick)
            .padding(vertical = 12.dp, horizontal = 8.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        if (driver.constructorId != null) {
            Box(
                modifier = Modifier
                    .size(10.dp)
                    .clip(CircleShape)
                    .background(getTeamColor(driver.constructorId))
            )
            Spacer(modifier = Modifier.width(10.dp))
        }
        Column(modifier = Modifier.weight(1f)) {
            Text(
                text = driver.fullName,
                style = MaterialTheme.typography.bodyLarge,
                fontWeight = if (isSelected) FontWeight.Bold else FontWeight.Normal,
                color = if (isSelected) GridlineAccent else GridlineTextPrimary
            )
            val subtitle = listOfNotNull(
                driver.permanentNumber?.let { "#$it" },
                driver.constructorName
            ).joinToString(" · ")
            if (subtitle.isNotEmpty()) {
                Text(
                    text = subtitle,
                    style = MaterialTheme.typography.bodySmall,
                    color = GridlineTextSecondary
                )
            }
        }
        if (isSelected) {
            Icon(Icons.Default.Check, "Selected", tint = GridlineAccent)
        }
    }
}

@Composable
private fun SectionHeader(title: String) {
    Text(
        text = title,
        style = MaterialTheme.typography.labelMedium,
        fontWeight = FontWeight.Bold,
        color = GridlineAccent,
        modifier = Modifier.padding(horizontal = 8.dp, vertical = 8.dp)
    )
}

private fun List<Driver>.filterMatches(query: String): List<Driver> {
    val q = query.trim()
    return filter {
        it.fullName.contains(q, ignoreCase = true) ||
            it.code?.contains(q, ignoreCase = true) == true ||
            it.constructorName?.contains(q, ignoreCase = true) == true ||
            it.permanentNumber?.contains(q, ignoreCase = true) == true
    }
}

@Composable
private fun TeamPickerDialog(
    teams: List<Constructor>,
    selectedTeamId: String?,
    onTeamSelected: (Constructor) -> Unit,
    onClear: () -> Unit,
    onDismiss: () -> Unit
) {
    AlertDialog(
        onDismissRequest = onDismiss,
        containerColor = GridlineBackgroundSecondary,
        title = {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(
                    text = "Select Favorite Team",
                    style = MaterialTheme.typography.titleMedium,
                    fontWeight = FontWeight.Bold,
                    color = GridlineTextPrimary
                )
                IconButton(onClick = onDismiss) {
                    Icon(Icons.Default.Close, "Close", tint = GridlineTextSecondary)
                }
            }
        },
        text = {
            if (teams.isEmpty()) {
                Box(
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(120.dp),
                    contentAlignment = Alignment.Center
                ) {
                    Text("No teams loaded yet", color = GridlineTextSecondary)
                }
            } else {
                LazyColumn(
                    modifier = Modifier
                        .fillMaxWidth()
                        .heightIn(max = 400.dp),
                    contentPadding = PaddingValues(vertical = 4.dp)
                ) {
                    item {
                        Row(
                            modifier = Modifier
                                .fillMaxWidth()
                                .clickable { onClear() }
                                .padding(vertical = 12.dp, horizontal = 8.dp),
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Text(
                                text = "None",
                                style = MaterialTheme.typography.bodyLarge,
                                color = GridlineTextSecondary,
                                modifier = Modifier.weight(1f)
                            )
                            if (selectedTeamId == null) {
                                Icon(Icons.Default.Check, "Selected", tint = GridlineAccent)
                            }
                        }
                    }

                    items(teams, key = { it.constructorId }) { team ->
                        val isSelected = team.constructorId == selectedTeamId
                        Row(
                            modifier = Modifier
                                .fillMaxWidth()
                                .clickable { onTeamSelected(team) }
                                .padding(vertical = 12.dp, horizontal = 8.dp),
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Box(
                                modifier = Modifier
                                    .size(12.dp)
                                    .clip(RoundedCornerShape(3.dp))
                                    .background(getTeamColor(team.constructorId))
                            )
                            Spacer(modifier = Modifier.width(10.dp))
                            Column(modifier = Modifier.weight(1f)) {
                                Text(
                                    text = team.name,
                                    style = MaterialTheme.typography.bodyLarge,
                                    fontWeight = if (isSelected) FontWeight.Bold else FontWeight.Normal,
                                    color = if (isSelected) GridlineAccent else GridlineTextPrimary
                                )
                                team.nationality?.let {
                                    Text(
                                        text = it,
                                        style = MaterialTheme.typography.bodySmall,
                                        color = GridlineTextSecondary
                                    )
                                }
                            }
                            if (isSelected) {
                                Icon(Icons.Default.Check, "Selected", tint = GridlineAccent)
                            }
                        }
                    }
                }
            }
        },
        confirmButton = {},
        dismissButton = {}
    )
}

@Composable
private fun SettingsSectionHeader(title: String) {
    Text(
        text = title.uppercase(),
        style = MaterialTheme.typography.labelMedium,
        color = GridlineAccent,
        modifier = Modifier.padding(horizontal = 16.dp, vertical = 8.dp)
    )
}

@Composable
private fun SettingsItem(
    title: String,
    subtitle: String,
    onClick: (() -> Unit)? = null
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .then(if (onClick != null) Modifier.clickable(onClick = onClick) else Modifier)
            .padding(horizontal = 16.dp, vertical = 12.dp),
        horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = Alignment.CenterVertically
    ) {
        Column(modifier = Modifier.weight(1f)) {
            Text(text = title, style = MaterialTheme.typography.bodyLarge, color = GridlineTextPrimary)
            Text(
                text = subtitle,
                style = MaterialTheme.typography.bodySmall,
                color = if (onClick != null) GridlineAccent else GridlineTextSecondary
            )
        }
        if (onClick != null) {
            Text(
                text = "›",
                style = MaterialTheme.typography.titleLarge,
                color = GridlineAccent
            )
        }
    }
}

@Composable
private fun SwitchSettingItem(
    title: String,
    subtitle: String,
    checked: Boolean,
    onCheckedChange: (Boolean) -> Unit
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .clickable { onCheckedChange(!checked) }
            .padding(horizontal = 16.dp, vertical = 8.dp),
        horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = Alignment.CenterVertically
    ) {
        Column(modifier = Modifier.weight(1f)) {
            Text(text = title, style = MaterialTheme.typography.bodyLarge, color = GridlineTextPrimary)
            Text(text = subtitle, style = MaterialTheme.typography.bodySmall, color = GridlineTextSecondary)
        }
        Switch(
            checked = checked,
            onCheckedChange = onCheckedChange,
            colors = SwitchDefaults.colors(
                checkedThumbColor = GridlineAccent,
                checkedTrackColor = GridlineAccent.copy(alpha = 0.3f)
            )
        )
    }
}
