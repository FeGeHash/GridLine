package com.gridline.app.ui.theme

import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.runtime.CompositionLocalProvider

/**
 * GRIDLINE premium color scheme with theme support.
 * Uses Obsidian/Carbon base with configurable accent colors.
 */
fun gridlineColorScheme(theme: AppTheme) = darkColorScheme(
    primary = theme.accentPrimary,
    onPrimary = TextPrimary,
    primaryContainer = theme.accentSecondary,
    onPrimaryContainer = TextPrimary,
    secondary = theme.accentTertiary,
    onSecondary = TextPrimary,
    secondaryContainer = theme.surfaceHighlight,
    onSecondaryContainer = TextPrimary,
    tertiary = TextSecondary,
    onTertiary = TextPrimary,
    background = ObsidianBlack,
    onBackground = TextPrimary,
    surface = DeepCarbon,
    onSurface = TextPrimary,
    surfaceVariant = Graphite,
    onSurfaceVariant = TextSecondary,
    outline = theme.borderSubtle,
    outlineVariant = theme.borderSubtle,
    inverseSurface = DarkTitanium,
    inverseOnSurface = TextPrimary,
    error = Error,
    onError = TextPrimary
)

/**
 * Composition local for the current theme.
 */
val LocalAppTheme = staticCompositionLocalOf { AppTheme.CARBON }

@Composable
fun GridLineTheme(
    theme: AppTheme = AppTheme.CARBON,
    content: @Composable () -> Unit
) {
    val colorScheme = gridlineColorScheme(theme)

    CompositionLocalProvider(LocalAppTheme provides theme) {
        MaterialTheme(
            colorScheme = colorScheme,
            typography = GridLineTypography,
            content = content
        )
    }
}
