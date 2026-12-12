package com.gridline.app.domain.model

/**
 * Domain model representing an F1 driver.
 */
data class Driver(
    val driverId: String,
    val permanentNumber: String?,
    val code: String?,
    val givenName: String,
    val familyName: String,
    val dateOfBirth: String?,
    val nationality: String?,
    val constructorId: String? = null,
    val constructorName: String? = null,
    val hasStandings: Boolean = false,
    // Standings info
    val position: Int? = null,
    val points: Double? = null
) {
    val fullName: String get() = "$givenName $familyName"
    val shortName: String get() = code ?: familyName.take(3).uppercase()
    val displayNumber: String get() = permanentNumber ?: "?"
}
