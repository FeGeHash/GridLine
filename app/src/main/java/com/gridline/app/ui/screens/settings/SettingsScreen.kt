package com.gridline.app.ui.screens.settings

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Palette
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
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
                subtitle = uiState.favoriteDriverName ?: "Not set"
            )

            SettingsItem(
                title = "Favorite Team",
                subtitle = uiState.favoriteConstructorName ?: "Not set"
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
