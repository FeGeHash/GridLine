package com.gridline.app.ui.screens.settings

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Check
import androidx.compose.material.icons.filled.Close
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import com.gridline.app.ui.components.AccentBar
import com.gridline.app.ui.theme.*

@Composable
fun SettingsScreen(
    onNavigateToWidgetStudio: () -> Unit,
    viewModel: SettingsViewModel = viewModel()
) {
    val uiState by viewModel.uiState.collectAsState()
    val currentTheme by viewModel.currentTheme.collectAsState(initial = AppTheme.CARBON)
    var showThemePicker by remember { mutableStateOf(false) }
    var showDriverPicker by remember { mutableStateOf(false) }
    var showTeamPicker by remember { mutableStateOf(false) }

    Column {
        Text(
            text = "Settings",
            style = MaterialTheme.typography.headlineMedium,
            fontWeight = FontWeight.Bold,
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
            // Appearance Section
            SettingsSectionHeader("Appearance")

            SettingsItem(
                title = "Theme",
                subtitle = currentTheme.displayName,
                onClick = { showThemePicker = true }
            )

            HorizontalDivider(color = GridlineBorder, modifier = Modifier.padding(vertical = 8.dp))

            // Favorites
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

            // Widgets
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

    // Theme Picker Dialog
    if (showThemePicker) {
        ThemePickerDialog(
            selectedTheme = currentTheme,
            onThemeSelected = { theme ->
                viewModel.setTheme(theme)
                showThemePicker = false
            },
            onDismiss = { showThemePicker = false }
        )
    }

    // Driver Picker Dialog
    if (showDriverPicker) {
        DriverPickerDialog(
            drivers = uiState.availableDrivers,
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

    // Team Picker Dialog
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
private fun ThemePickerDialog(
    selectedTheme: AppTheme,
    onThemeSelected: (AppTheme) -> Unit,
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
                    text = "Select Theme",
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
            Column(modifier = Modifier.padding(vertical = 8.dp)) {
                AppTheme.entries.forEach { theme ->
                    val isSelected = theme == selectedTheme
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clickable { onThemeSelected(theme) }
                            .padding(vertical = 12.dp, horizontal = 8.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        // Theme color preview
                        Box(
                            modifier = Modifier
                                .size(32.dp)
                                .clip(CircleShape)
                                .background(theme.accentPrimary)
                                .border(2.dp, if (isSelected) GridlineTextPrimary else Color.Transparent, CircleShape)
                        )
                        Spacer(modifier = Modifier.width(12.dp))
                        Column(modifier = Modifier.weight(1f)) {
                            Text(
                                text = theme.displayName,
                                style = MaterialTheme.typography.bodyLarge,
                                fontWeight = if (isSelected) FontWeight.Bold else FontWeight.Normal,
                                color = if (isSelected) theme.accentPrimary else GridlineTextPrimary
                            )
                            Text(
                                text = theme.description,
                                style = MaterialTheme.typography.bodySmall,
                                color = GridlineTextSecondary
                            )
                        }
                        if (isSelected) {
                            Icon(Icons.Default.Check, "Selected", tint = theme.accentPrimary)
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
            Text(text = subtitle, style = MaterialTheme.typography.bodySmall, color = GridlineTextSecondary)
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

@Composable
private fun DriverPickerDialog(
    drivers: List<Driver>,
    selectedDriverId: String?,
    onDriverSelected: (Driver) -> Unit,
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
                    text = "Select Favorite Driver",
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
            Column(modifier = Modifier.padding(vertical = 8.dp)) {
                // None option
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
                HorizontalDivider(color = GridlineBorder.copy(alpha = 0.5f))

                // Driver list
                drivers.forEach { driver ->
                    val isSelected = driver.driverId == selectedDriverId
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clickable { onDriverSelected(driver) }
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
                            driver.constructorName?.let {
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
        },
        confirmButton = {},
        dismissButton = {}
    )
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
            Column(modifier = Modifier.padding(vertical = 8.dp)) {
                // None option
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
                HorizontalDivider(color = GridlineBorder.copy(alpha = 0.5f))

                // Team list
                teams.forEach { team ->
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
                                .clip(CircleShape)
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
        },
        confirmButton = {},
        dismissButton = {}
    )
}
