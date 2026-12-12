package com.gridline.app.ui.theme

import androidx.compose.ui.graphics.Color

// GRIDLINE Brand Colors
val GridlineBackgroundPrimary = Color(0xFF090909)
val GridlineBackgroundSecondary = Color(0xFF151515)
val GridlineBackgroundTertiary = Color(0xFF1A1A1A)
val GridlineAccent = Color(0xFFE10600)
val GridlineAccentDark = Color(0xFFB00500)
val GridlineTextPrimary = Color(0xFFFFFFFF)
val GridlineTextSecondary = Color(0xFF929292)
val GridlineTextTertiary = Color(0xFF606060)
val GridlineBorder = Color(0xFF292929)
val GridlineSurface = Color(0xFF1E1E1E)

// Constructor Colors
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

// Utility Colors
val Success = Color(0xFF00C853)
val Warning = Color(0xFFFFD600)
val Error = Color(0xFFE10600)

fun getTeamColor(constructorId: String): Color {
    return when (constructorId) {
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
        else -> GridlineTextSecondary
    }
}
