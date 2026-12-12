package com.gridline.app.domain.model

/**
 * Represents driver standings entry.
 */
data class DriverStanding(
    val position: Int,
    val driverId: String,
    val driverName: String,
    val driverCode: String?,
    val driverNumber: String?,
    val constructorId: String?,
    val constructorName: String?,
    val points: Double,
    val wins: Int
)

/**
 * Represents constructor standings entry.
 */
data class ConstructorStanding(
    val position: Int,
    val constructorId: String,
    val constructorName: String,
    val nationality: String?,
    val points: Double,
    val wins: Int
)
