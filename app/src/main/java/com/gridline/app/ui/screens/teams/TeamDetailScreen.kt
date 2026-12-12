package com.gridline.app.ui.screens.teams

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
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

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun TeamDetailScreen(
    constructorId: String,
    onBack: () -> Unit
) {
    val app = androidx.compose.ui.platform.LocalContext.current.applicationContext as GridLineApplication
    var constructor by remember { mutableStateOf<Constructor?>(null) }
    var standing by remember { mutableStateOf<ConstructorStanding?>(null) }

    LaunchedEffect(constructorId) {
        constructor = app.appModule.constructorRepository.getConstructorById(constructorId)
        app.appModule.standingsRepository.getConstructorStandingsFlow().collect { standings ->
            standing = standings.firstOrNull { it.constructorId == constructorId }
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
                    Icon(Icons.AutoMirrored.Filled.ArrowBack, "Back", tint = GridlineTextPrimary)
                }
                Text("Team Profile", style = MaterialTheme.typography.titleMedium, color = GridlineTextPrimary)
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
