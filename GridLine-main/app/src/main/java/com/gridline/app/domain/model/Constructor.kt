package com.gridline.app.domain.model

/**
 * Domain model representing an F1 constructor/team.
 */
data class Constructor(
    val constructorId: String,
    val name: String,
    val nationality: String?,
    val teamColor: String? = null,
    // Standings info
    val position: Int? = null,
    val points: Double? = null,
    val wins: Int? = null
) {
    /**
     * Returns a hex color string for the constructor's primary color.
     * Used for visual identification in UI and widgets.
     */
    fun getColorHex(): String = teamColor ?: when (constructorId) {
        "red_bull" -> "#3671C6"
        "ferrari" -> "#E8002D"
        "mercedes" -> "#27F4D2"
        "mclaren" -> "#FF8000"
        "aston_martin" -> "#229971"
        "alpine" -> "#0090FF"
        "williams" -> "#64C4FF"
        "rb" -> "#6692FF"
        "kick_sauber" -> "#52E252"
        "haas" -> "#B6BABD"
        else -> "#929292"
    }
}
