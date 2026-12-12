package com.gridline.app.ui.screens.studio

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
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
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import com.gridline.app.ui.components.AccentBar
import com.gridline.app.ui.theme.*

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun WidgetStudioScreen(
    onBack: () -> Unit,
    viewModel: WidgetStudioViewModel = viewModel()
) {
    val selectedWidget by viewModel.selectedWidget.collectAsState()
    val bgColor by viewModel.bgColor.collectAsState()
    val accentColor by viewModel.accentColor.collectAsState()
    val textColor by viewModel.textColor.collectAsState()
    val cornerRadius by viewModel.cornerRadius.collectAsState()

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
                    "Widget Studio",
                    style = MaterialTheme.typography.titleLarge,
                    fontWeight = FontWeight.Bold,
                    color = GridlineTextPrimary,
                    modifier = Modifier.weight(1f)
                )
            }
        }
    ) { paddingValues ->
        Column(
            modifier = Modifier
                .padding(paddingValues)
                .verticalScroll(rememberScrollState())
        ) {
            // Widget type selector
            Text(
                text = "SELECT WIDGET",
                style = MaterialTheme.typography.labelMedium,
                color = GridlineAccent,
                modifier = Modifier.padding(horizontal = 16.dp, vertical = 8.dp)
            )
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 16.dp),
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                WidgetType.entries.forEach { widget ->
                    FilterChip(
                        selected = selectedWidget == widget,
                        onClick = { viewModel.selectWidget(widget) },
                        label = { Text(widget.displayName, style = MaterialTheme.typography.labelSmall) },
                        colors = FilterChipDefaults.filterChipColors(
                            selectedContainerColor = GridlineAccent,
                            containerColor = GridlineBackgroundSecondary
                        )
                    )
                }
            }

            Spacer(modifier = Modifier.height(16.dp))

            // Widget preview
            Text(
                text = "PREVIEW",
                style = MaterialTheme.typography.labelMedium,
                color = GridlineAccent,
                modifier = Modifier.padding(horizontal = 16.dp, vertical = 8.dp)
            )
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(200.dp)
                    .padding(horizontal = 16.dp)
                    .clip(RoundedCornerShape(cornerRadius.dp))
                    .background(Color(android.graphics.Color.parseColor(bgColor)))
                    .border(1.dp, GridlineBorder, RoundedCornerShape(cornerRadius.dp))
                    .padding(16.dp),
                contentAlignment = Alignment.Center
            ) {
                WidgetPreviewContent(
                    widgetType = selectedWidget,
                    accentColorHex = accentColor,
                    textColorHex = textColor
                )
            }

            Spacer(modifier = Modifier.height(16.dp))

            // Customization options
            Text(
                text = "CUSTOMIZE",
                style = MaterialTheme.typography.labelMedium,
                color = GridlineAccent,
                modifier = Modifier.padding(horizontal = 16.dp, vertical = 8.dp)
            )

            // Background Color
            ColorPickerRow(
                label = "Background",
                selectedColor = bgColor,
                onColorSelected = { viewModel.setBgColor(it) }
            )

            // Accent Color
            ColorPickerRow(
                label = "Accent",
                selectedColor = accentColor,
                onColorSelected = { viewModel.setAccentColor(it) }
            )

            // Text Color
            ColorPickerRow(
                label = "Text",
                selectedColor = textColor,
                onColorSelected = { viewModel.setTextColor(it) }
            )

            // Corner Radius
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 16.dp, vertical = 8.dp),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text("Corner Radius", style = MaterialTheme.typography.bodyMedium, color = GridlineTextPrimary)
                Text("${cornerRadius}dp", style = MaterialTheme.typography.bodyMedium, color = GridlineAccent)
            }
            Slider(
                value = cornerRadius.toFloat(),
                onValueChange = { viewModel.setCornerRadius(it.toInt()) },
                valueRange = 0f..32f,
                modifier = Modifier.padding(horizontal = 16.dp),
                colors = SliderDefaults.colors(
                    thumbColor = GridlineAccent,
                    activeTrackColor = GridlineAccent
                )
            )

            Spacer(modifier = Modifier.height(16.dp))

            // Save button
            Button(
                onClick = {
                    viewModel.saveConfiguration()
                    onBack()
                },
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 16.dp),
                colors = ButtonDefaults.buttonColors(containerColor = GridlineAccent),
                shape = RoundedCornerShape(8.dp)
            ) {
                Text("Save Configuration", color = GridlineTextPrimary)
            }

            Spacer(modifier = Modifier.height(32.dp))
        }
    }
}

@Composable
private fun WidgetPreviewContent(
    widgetType: WidgetType,
    accentColorHex: String,
    textColorHex: String
) {
    val accent = try { Color(android.graphics.Color.parseColor(accentColorHex)) } catch (e: Exception) { GridlineAccent }
    val textCol = try { Color(android.graphics.Color.parseColor(textColorHex)) } catch (e: Exception) { GridlineTextPrimary }

    Column(horizontalAlignment = Alignment.CenterHorizontally) {
        Text(
            text = widgetType.displayName,
            style = MaterialTheme.typography.titleSmall,
            fontWeight = FontWeight.Bold,
            color = textCol
        )
        Spacer(modifier = Modifier.height(8.dp))
        Text(
            text = "Preview",
            style = MaterialTheme.typography.bodySmall,
            color = accent
        )
    }
}

@Composable
private fun ColorPickerRow(
    label: String,
    selectedColor: String,
    onColorSelected: (String) -> Unit
) {
    val presetColors = listOf(
        "#090909" to "Dark",
        "#151515" to "Gray",
        "#1A1A2E" to "Navy",
        "#0D1117" to "Midnight",
        "#E10600" to "Red",
        "#3671C6" to "Blue",
        "#229971" to "Green",
        "#FF8000" to "Orange"
    )

    Column(modifier = Modifier.padding(horizontal = 16.dp, vertical = 8.dp)) {
        Text(label, style = MaterialTheme.typography.bodyMedium, color = GridlineTextPrimary)
        Spacer(modifier = Modifier.height(4.dp))
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            presetColors.forEach { (hex, name) ->
                Box(
                    modifier = Modifier
                        .size(32.dp)
                        .clip(RoundedCornerShape(50))
                        .background(Color(android.graphics.Color.parseColor(hex)))
                        .then(
                            if (hex == selectedColor)
                                Modifier.border(2.dp, GridlineAccent, RoundedCornerShape(50))
                            else Modifier
                        )
                        .clickable { onColorSelected(hex) }
                )
            }
        }
    }
}
