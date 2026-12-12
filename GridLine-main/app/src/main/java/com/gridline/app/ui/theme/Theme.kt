package com.gridline.app.ui.theme

import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.runtime.Composable

/**
 * GRIDLINE dark-only color scheme.
 * The app is designed as a premium dark theme only.
 */
private val GridlineColorScheme = darkColorScheme(
    primary = GridlineAccent,
    onPrimary = GridlineTextPrimary,
    primaryContainer = GridlineAccentDark,
    onPrimaryContainer = GridlineTextPrimary,
    secondary = GridlineSurface,
    onSecondary = GridlineTextPrimary,
    secondaryContainer = GridlineBackgroundTertiary,
    onSecondaryContainer = GridlineTextPrimary,
    tertiary = GridlineTextSecondary,
    onTertiary = GridlineTextPrimary,
    background = GridlineBackgroundPrimary,
    onBackground = GridlineTextPrimary,
    surface = GridlineBackgroundSecondary,
    onSurface = GridlineTextPrimary,
    surfaceVariant = GridlineBackgroundTertiary,
    onSurfaceVariant = GridlineTextSecondary,
    outline = GridlineBorder,
    outlineVariant = GridlineBorder,
    error = Error,
    onError = GridlineTextPrimary
)

@Composable
fun GridLineTheme(content: @Composable () -> Unit) {
    MaterialTheme(
        colorScheme = GridlineColorScheme,
        typography = GridLineTypography,
        content = content
    )
}
