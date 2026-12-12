package com.gridline.app.ui.screens.drivers

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.filled.Favorite
import androidx.compose.material.icons.filled.FavoriteBorder
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.gridline.app.GridLineApplication
import com.gridline.app.domain.model.Driver
import com.gridline.app.ui.components.*
import com.gridline.app.ui.theme.*
import com.gridline.app.widget.FavoriteDriverWidget
import kotlinx.coroutines.launch

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun DriverDetailScreen(
    driverId: String,
    onBack: () -> Unit
) {
    val app = androidx.compose.ui.platform.LocalContext.current.applicationContext as GridLineApplication
    val driverRepo = app.appModule.driverRepository
    val preferences = app.appModule.preferences
    val scope = rememberCoroutineScope()

    var driver by remember { mutableStateOf<Driver?>(null) }
    var isFavorite by remember { mutableStateOf(false) }

    LaunchedEffect(driverId) {
        driver = driverRepo.getDriverById(driverId)
        preferences.favoriteDriverId.collect { favId ->
            isFavorite = favId == driverId
        }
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
                    Icon(
                        Icons.AutoMirrored.Filled.ArrowBack,
                        contentDescription = "Back",
                        tint = GridlineTextPrimary
                    )
                }
                Text(
                    text = "Driver Profile",
                    style = MaterialTheme.typography.titleMedium,
                    color = GridlineTextPrimary,
                    modifier = Modifier.weight(1f)
                )
                IconButton(onClick = {
                    scope.launch {
                        if (isFavorite) {
                            preferences.setFavoriteDriver(null)
                        } else {
                            preferences.setFavoriteDriver(driverId)
                        }
                        try {
                            FavoriteDriverWidget.updateAll(app)
                        } catch (_: Exception) {}
                    }
                }) {
                    Icon(
                        if (isFavorite) Icons.Default.Favorite else Icons.Default.FavoriteBorder,
                        contentDescription = "Toggle Favorite",
                        tint = if (isFavorite) GridlineAccent else GridlineTextSecondary
                    )
                }
            }
        }
    ) { paddingValues ->
        val d = driver
        if (d == null) {
            LoadingScreen(modifier = Modifier.padding(paddingValues))
        } else {
            Column(
                modifier = Modifier
                    .padding(paddingValues)
                    .verticalScroll(rememberScrollState())
            ) {
                // Driver header
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(16.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text(
                        text = d.displayNumber,
                        style = MaterialTheme.typography.displayLarge,
                        fontWeight = FontWeight.Bold,
                        color = if (d.constructorId != null) getTeamColor(d.constructorId) else GridlineAccent
                    )
                    Spacer(modifier = Modifier.width(20.dp))
                    Column {
                        Text(
                            text = d.fullName,
                            style = MaterialTheme.typography.headlineMedium,
                            fontWeight = FontWeight.Bold,
                            color = GridlineTextPrimary
                        )
                        d.code?.let {
                            Text(
                                text = it,
                                style = MaterialTheme.typography.titleMedium,
                                color = GridlineTextSecondary
                            )
                        }
                    }
                }

                AccentBar(modifier = Modifier.padding(horizontal = 16.dp))
                Spacer(modifier = Modifier.height(16.dp))

                // Details
                GridLineCard {
                    DetailRow("Team", d.constructorName ?: "—")
                    HorizontalDivider(color = GridlineBorder.copy(alpha = 0.3f), modifier = Modifier.padding(vertical = 8.dp))
                    DetailRow("Nationality", d.nationality ?: "—")
                    HorizontalDivider(color = GridlineBorder.copy(alpha = 0.3f), modifier = Modifier.padding(vertical = 8.dp))
                    DetailRow("Date of Birth", d.dateOfBirth ?: "—")
                    HorizontalDivider(color = GridlineBorder.copy(alpha = 0.3f), modifier = Modifier.padding(vertical = 8.dp))
                    DetailRow("Number", d.displayNumber)
                }

                Spacer(modifier = Modifier.height(24.dp))
            }
        }
    }
}

@Composable
private fun DetailRow(label: String, value: String) {
    Row(
        modifier = Modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.SpaceBetween
    ) {
        Text(
            text = label,
            style = MaterialTheme.typography.bodyMedium,
            color = GridlineTextSecondary
        )
        Text(
            text = value,
            style = MaterialTheme.typography.bodyMedium,
            fontWeight = FontWeight.Medium,
            color = GridlineTextPrimary
        )
    }
}
