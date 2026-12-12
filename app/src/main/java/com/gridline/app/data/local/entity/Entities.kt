package com.gridline.app.data.local.entity

import androidx.room.Entity
import androidx.room.PrimaryKey

/**
 * Room entity for cached drivers.
 */
@Entity(tableName = "drivers")
data class DriverEntity(
    @PrimaryKey val driverId: String,
    val permanentNumber: String?,
    val code: String?,
    val givenName: String,
    val familyName: String,
    val dateOfBirth: String?,
    val nationality: String?,
    val constructorId: String?,
    val constructorName: String?,
    val season: String,
    val isReserve: Boolean = false,
    val hasStandings: Boolean = false,
    val lastUpdated: Long
)

/**
 * Room entity for cached constructors.
 */
@Entity(tableName = "constructors")
data class ConstructorEntity(
    @PrimaryKey val constructorId: String,
    val name: String,
    val nationality: String?,
    val season: String,
    val lastUpdated: Long
)

/**
 * Room entity for cached races.
 */
@Entity(tableName = "races")
data class RaceEntity(
    @PrimaryKey(autoGenerate = true) val id: Int = 0,
    val season: String,
    val round: Int,
    val raceName: String,
    val circuitId: String,
    val circuitName: String,
    val locality: String?,
    val country: String?,
    val lat: Double?,
    val lng: Double?,
    val date: String,
    val time: String?,
    val fp1Date: String?, val fp1Time: String?,
    val fp2Date: String?, val fp2Time: String?,
    val fp3Date: String?, val fp3Time: String?,
    val qualifyingDate: String?, val qualifyingTime: String?,
    val sprintDate: String?, val sprintTime: String?,
    val sprintQualifyingDate: String?, val sprintQualifyingTime: String?,
    val lastUpdated: Long
) {
    companion object {
        fun uniqueKey(season: String, round: Int): String = "${season}_$round"
    }
}

/**
 * Room entity for cached driver standings.
 */
@Entity(tableName = "driver_standings")
data class DriverStandingEntity(
    @PrimaryKey val driverId: String,
    val position: Int,
    val driverName: String,
    val driverCode: String?,
    val driverNumber: String?,
    val constructorId: String?,
    val constructorName: String?,
    val points: Double,
    val wins: Int,
    val season: String,
    val lastUpdated: Long
)

/**
 * Room entity for cached constructor standings.
 */
@Entity(tableName = "constructor_standings")
data class ConstructorStandingEntity(
    @PrimaryKey val constructorId: String,
    val position: Int,
    val constructorName: String,
    val nationality: String?,
    val points: Double,
    val wins: Int,
    val season: String,
    val lastUpdated: Long
)

/**
 * Cached driver race result for current season.
 */
@Entity(tableName = "driver_results")
data class DriverResultEntity(
    @PrimaryKey(autoGenerate = true) val id: Int = 0,
    val driverId: String,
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
    val status: String?,
    val constructorName: String?,
    val lastUpdated: Long
)
