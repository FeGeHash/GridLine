package com.gridline.app.ui.screens.teams

import androidx.compose.foundation.background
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
import com.gridline.app.domain.model.Constructor
import com.gridline.app.domain.model.ConstructorStanding
import com.gridline.app.ui.components.*
import com.gridline.app.ui.theme.*
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.launch

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun TeamDetailScreen(
    constructorId: String,
    onBack: () -> Unit
) {
    val app = androidx.compose.ui.platform.LocalContext.current.applicationContext as GridLineApplication
    val preferences = app.appModule.preferences
    val scope = rememberCoroutineScope()

    var constructor by remember { mutableStateOf<Constructor?>(null) }
    var standing by remember { mutableStateOf<ConstructorStanding?>(null) }
    var isFavorite by remember { mutableStateOf(false) }

    LaunchedEffect(constructorId) {
        constructor = app.appModule.constructorRepository.getConstructorById(constructorId)
        // Check if this team is the current favorite
        val favId = preferences.favoriteConstructorId.first()
        isFavorite = favId == constructorId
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
                Text(
                    "Team Profile",
                    style = MaterialTheme.typography.titleMedium,
                    color = GridlineTextPrimary,
                    modifier = Modifier.weight(1f)
                )
                // Favorite toggle button
                IconButton(onClick = {
                    scope.launch {
                        if (isFavorite) {
                            preferences.setFavoriteConstructor(null)
                            isFavorite = false
                        } else {
                            preferences.setFavoriteConstructor(constructorId)
                            isFavorite = true
                        }
                    }
                }) {
                    Icon(
                        if (isFavorite) Icons.Default.Favorite else Icons.Default.FavoriteBorder,
                        contentDescription = if (isFavorite) "Remove from favorites" else "Set as favorite",
                        tint = if (isFavorite) GridlineAccent else GridlineTextSecondary
                    )
                }
            }
        }
    ) { paddingValues ->
        val c = constructor
        if (c == null) {
            LoadingScreen(modifier = Modifier.padding(paddingValues))
        } else {
            Column(
                modifier = Modifier
                    .padding(paddingValues)
                    .verticalScroll(rememberScrollState())
            ) {
                // Header
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(16.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Box(
                        modifier = Modifier
                            .size(48.dp)
                            .clip(RoundedCornerShape(8.dp))
                            .background(getTeamColor(constructorId))
                    )
                    Spacer(modifier = Modifier.width(16.dp))
                    Column {
                        Text(
                            text = c.name,
                            style = MaterialTheme.typography.headlineMedium,
                            fontWeight = FontWeight.Bold,
                            color = GridlineTextPrimary
                        )
                        c.nationality?.let {
                            Text(it, style = MaterialTheme.typography.bodyMedium, color = GridlineTextSecondary)
                        }
                    }
                }

                // Favorite badge
                if (isFavorite) {
                    Row(
                        modifier = Modifier
                            .padding(horizontal = 16.dp)
                            .clip(RoundedCornerShape(8.dp))
                            .background(GridlineAccent.copy(alpha = 0.15f))
                            .padding(horizontal = 12.dp, vertical = 8.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Icon(
                            Icons.Default.Favorite,
                            contentDescription = null,
                            tint = GridlineAccent,
                            modifier = Modifier.size(16.dp)
                        )
                        Spacer(modifier = Modifier.width(6.dp))
                        Text(
                            text = "Favorite Team",
                            style = MaterialTheme.typography.labelMedium,
                            color = GridlineAccent,
                            fontWeight = FontWeight.Bold
                        )
                    }
                    Spacer(modifier = Modifier.height(12.dp))
                }

                AccentBar(modifier = Modifier.padding(horizontal = 16.dp))
                Spacer(modifier = Modifier.height(16.dp))

                // Standing info
                standing?.let { s ->
                    GridLineCard {
                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.SpaceEvenly
                        ) {
                            StatColumn("Position", "${s.position}")
                            StatColumn("Points", "${s.points.toInt()}")
                            StatColumn("Wins", "${s.wins}")
                        }
                    }
                } ?: run {
                    GridLineCard {
                        Row(
                            modifier = Modifier
                                .fillMaxWidth()
                                .padding(vertical = 8.dp),
                            horizontalArrangement = Arrangement.Center
                        ) {
                            Text(
                                text = "Standings data not yet loaded",
                                style = MaterialTheme.typography.bodySmall,
                                color = GridlineTextSecondary
                            )
                        }
                    }
                }

                Spacer(modifier = Modifier.height(24.dp))
            }
        }
    }
}

@Composable
private fun StatColumn(label: String, value: String) {
    Column(horizontalAlignment = Alignment.CenterHorizontally) {
        Text(
            text = value,
            style = MaterialTheme.typography.headlineSmall,
            fontWeight = FontWeight.Bold,
            color = GridlineAccent
        )
        Text(
            text = label,
            style = MaterialTheme.typography.bodySmall,
            color = GridlineTextSecondary
        )
    }
}
