package com.gridline.app.domain.model

/**
 * Driver race result for a single race.
 */
data class DriverRaceResult(
    val season: String,
    val round: Int,
    val raceName: String,
    val circuitName: String,
    val circuitLocation: String,
    val date: String,
    val position: Int?,
    val positionText: String?,
    val points: Double?,
    val grid: Int?,
    val laps: Int?,
    val status: String?,
    val constructorName: String?
)

/**
 * Categories for organizing drivers in the Drivers screen.
 */
enum class DriverCategory(val displayName: String) {
    CURRENT("Current Drivers"),
    RESERVE("Reserve Drivers"),
    PAST("Past Drivers (Last 5 Years)")
}
