package com.gridline.app.util

import androidx.compose.ui.graphics.Color

object Constants {
    const val API_BASE_URL = "https://api.jolpi.ca/ergast/f1/"
    const val CACHE_MAX_AGE_SECONDS = 600L // 10 minutes
    const val REFRESH_INTERVAL_MINUTES = 30L
    const val RATE_LIMIT_DELAY_MS = 250L // 4 requests/second = 250ms between requests

    // Current F1 season - dynamically determined
    fun getCurrentSeason(): String {
        return java.util.Calendar.getInstance().get(java.util.Calendar.YEAR).toString()
    }
}

object GridLineColors {
    val BackgroundPrimary = Color(0xFF090909)
    val BackgroundSecondary = Color(0xFF151515)
    val BackgroundTertiary = Color(0xFF1A1A1A)
    val Accent = Color(0xFFE10600)
    val AccentDark = Color(0xFFB00500)
    val TextPrimary = Color(0xFFFFFFFF)
    val TextSecondary = Color(0xFF929292)
    val TextTertiary = Color(0xFF606060)
    val Border = Color(0xFF292929)
    val Surface = Color(0xFF1E1E1E)
    val Success = Color(0xFF00C853)
    val Warning = Color(0xFFFFD600)
    val Error = Color(0xFFE10600)

    // Constructor team colors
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
            else -> TextSecondary
        }
    }
}
