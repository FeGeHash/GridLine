package com.gridline.app.ui.theme

import androidx.compose.ui.graphics.Color

/**
 * GRIDLINE Premium Color Palette
 * Six complete themes with consistent dark motorsport aesthetic.
 */

// ========================================
// Base Palette — All themes share these
// ========================================

// Neutrals
val ObsidianBlack = Color(0xFF08090B)
val DeepCarbon = Color(0xFF101216)
val Graphite = Color(0xFF181B20)
val DarkTitanium = Color(0xFF22262D)
val SteelGray = Color(0xFF2A2E35)

// Text hierarchy
val TextPrimary = Color(0xFFF5F5F5)
val TextSecondary = Color(0xFFA0A5AE)
val TextMuted = Color(0xFF656B75)
val TextDisabled = Color(0xFF454A52)

// System
val Success = Color(0xFF22C55E)
val Warning = Color(0xFFF59E0B)
val Error = Color(0xFFEF4444)
val Info = Color(0xFF3B82F6)

// ========================================
// Theme Accents
// ========================================

val RacingRed = Color(0xFFE10600)
val RacingRedDark = Color(0xFFB00500)
val RacingRedLight = Color(0xFFFF2A1F)

val ChampagneGold = Color(0xFFC6A66A)
val ChampagneGoldDark = Color(0xFFA8884D)
val ChampagneGoldLight = Color(0xFFD4B87A)

val PlatinumSilver = Color(0xFFBFC4CC)
val PlatinumSilverDark = Color(0xFF9BA0A8)
val PlatinumSilverLight = Color(0xFFD1D6DE)

val ElectricBlue = Color(0xFF2E8BFF)
val ElectricBlueDark = Color(0xFF1A6AD4)
val ElectricBlueLight = Color(0xFF5BA3FF)

val MidnightNavy = Color(0xFF141B2D)
val MidnightNavyLight = Color(0xFF1E2740)

// ========================================
// Themes
// ========================================

enum class AppTheme(
    val displayName: String,
    val description: String,
    val accentPrimary: Color,
    val accentSecondary: Color,
    val accentTertiary: Color,
    val surfaceHighlight: Color,
    val borderSubtle: Color,
    val gradientStart: Color,
    val gradientEnd: Color
) {
    CARBON(
        displayName = "Carbon",
        description = "Original black and red racing",
        accentPrimary = RacingRed,
        accentSecondary = RacingRedDark,
        accentTertiary = RacingRedLight,
        surfaceHighlight = Graphite,
        borderSubtle = Color(0xFF292929),
        gradientStart = RacingRed,
        gradientEnd = RacingRedDark
    ),
    MIDNIGHT(
        displayName = "Midnight",
        description = "Deep navy and electric blue",
        accentPrimary = ElectricBlue,
        accentSecondary = ElectricBlueDark,
        accentTertiary = ElectricBlueLight,
        surfaceHighlight = MidnightNavyLight,
        borderSubtle = Color(0xFF1E2740),
        gradientStart = ElectricBlue,
        gradientEnd = MidnightNavy
    ),
    TITANIUM(
        displayName = "Titanium",
        description = "Black, silver and platinum",
        accentPrimary = PlatinumSilver,
        accentSecondary = PlatinumSilverDark,
        accentTertiary = PlatinumSilverLight,
        surfaceHighlight = DarkTitanium,
        borderSubtle = Color(0xFF2E333A),
        gradientStart = PlatinumSilver,
        gradientEnd = DarkTitanium
    ),
    CHAMPAGNE(
        displayName = "Champagne",
        description = "Black, gold and warm tones",
        accentPrimary = ChampagneGold,
        accentSecondary = ChampagneGoldDark,
        accentTertiary = ChampagneGoldLight,
        surfaceHighlight = Color(0xFF1C1912),
        borderSubtle = Color(0xFF3A3222),
        gradientStart = ChampagneGold,
        gradientEnd = Color(0xFF2A2318)
    ),
    RACING_RED(
        displayName = "Racing Red",
        description = "Aggressive red accents",
        accentPrimary = RacingRed,
        accentSecondary = Color(0xFF8B0000),
        accentTertiary = Color(0xFFFF4536),
        surfaceHighlight = Color(0xFF1A0A0A),
        borderSubtle = Color(0xFF3A1515),
        gradientStart = RacingRedLight,
        gradientEnd = RacingRed
    )
}

// ========================================
// Theme Provider
// ========================================

object ThemeManager {
    /** Returns the appropriate color for a given theme's accent role */
    fun accentFor(theme: AppTheme, role: AccentRole): Color = when (role) {
        AccentRole.Primary -> theme.accentPrimary
        AccentRole.Secondary -> theme.accentSecondary
        AccentRole.Tertiary -> theme.accentTertiary
        AccentRole.SurfaceHighlight -> theme.surfaceHighlight
        AccentRole.Border -> theme.borderSubtle
    }

    fun backgroundFor(theme: AppTheme, level: SurfaceLevel): Color = when (level) {
        SurfaceLevel.Base -> ObsidianBlack
        SurfaceLevel.Elevated -> DeepCarbon
        SurfaceLevel.Raised -> Graphite
        SurfaceLevel.Overlay -> DarkTitanium
    }
}

enum class AccentRole { Primary, Secondary, Tertiary, SurfaceHighlight, Border }
enum class SurfaceLevel { Base, Elevated, Raised, Overlay }

// ========================================
// Team Colors (preserved, updated for premium feel)
// ========================================

val TeamRedBull = Color(0xFF3671C6)
val TeamFerrari = Color(0xFFE8002D)
val TeamMercedes = Color(0xFF27F4D2)
val TeamMcLaren = Color(0xFFFF8000)
val TeamAstonMartin = Color(0xFF229971)
val TeamAlpine = Color(0xFF0090FF)
val TeamWilliams = Color(0xFF64C4FF)
val TeamRB = Color(0xFF6692FF)
val TeamKickSauber = Color(0xFF52E252)
val TeamHaas = Color(0xFFB6BABD)

fun getTeamColor(constructorId: String): Color = when (constructorId) {
    "red_bull" -> TeamRedBull
    "ferrari" -> TeamFerrari
    "mercedes" -> TeamMercedes
    "mclaren" -> TeamMcLaren
    "aston_martin" -> TeamAstonMartin
    "alpine" -> TeamAlpine
    "williams" -> TeamWilliams
    "rb" -> TeamRB
    "kick_sauber" -> TeamKickSauber
    "haas" -> TeamHaas
    else -> TextSecondary
}

fun getTeamColorHex(constructorId: String): String {
    val color = getTeamColor(constructorId)
    return "#${String.format("%06X", (color.value and 0xFFFFFF).toInt())}"
}
