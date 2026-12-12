package com.gridline.app.data.remote.dto

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

/**
 * Root response wrapper for Jolpica F1 API.
 * All responses are wrapped in MRData.
 */
@Serializable
data class MRData<T>(
    val xmlns: String = "",
    val series: String = "f1",
    val url: String = "",
    val limit: String = "30",
    val offset: String = "0",
    val total: String = "0"
)

@Serializable
data class DriverResponse(
    val MRData: DriverMRData
)

@Serializable
data class DriverMRData(
    val xmlns: String = "",
    val series: String = "f1",
    val url: String = "",
    val limit: String = "30",
    val offset: String = "0",
    val total: String = "0",
    val DriverTable: DriverTable
)

@Serializable
data class DriverTable(
    val season: String? = null,
    val Drivers: List<DriverDto> = emptyList()
)

@Serializable
data class DriverDto(
    val driverId: String,
    val permanentNumber: String? = null,
    val code: String? = null,
    val url: String? = null,
    val givenName: String,
    val familyName: String,
    val dateOfBirth: String? = null,
    val nationality: String? = null
)

// Constructor
@Serializable
data class ConstructorResponse(
    val MRData: ConstructorMRData
)

@Serializable
data class ConstructorMRData(
    val xmlns: String = "",
    val series: String = "f1",
    val url: String = "",
    val limit: String = "30",
    val offset: String = "0",
    val total: String = "0",
    val ConstructorTable: ConstructorTable
)

@Serializable
data class ConstructorTable(
    val season: String? = null,
    val Constructors: List<ConstructorDto> = emptyList()
)

@Serializable
data class ConstructorDto(
    val constructorId: String,
    val url: String? = null,
    val name: String,
    val nationality: String? = null
)

// Race/Schedule
@Serializable
data class RaceResponse(
    val MRData: RaceMRData
)

@Serializable
data class RaceMRData(
    val xmlns: String = "",
    val series: String = "f1",
    val url: String = "",
    val limit: String = "30",
    val offset: String = "0",
    val total: String = "0",
    val RaceTable: RaceTable
)

@Serializable
data class RaceTable(
    val season: String? = null,
    val Races: List<RaceDto> = emptyList()
)

@Serializable
data class RaceDto(
    val season: String,
    val round: String,
    val url: String? = null,
    val raceName: String,
    val Circuit: CircuitDto,
    val date: String,
    val time: String? = null,
    val FirstPractice: SessionDto? = null,
    val SecondPractice: SessionDto? = null,
    val ThirdPractice: SessionDto? = null,
    val Qualifying: SessionDto? = null,
    val Sprint: SprintScheduleDto? = null,
    val Results: List<ResultDto> = emptyList()
)

@Serializable
data class CircuitDto(
    val circuitId: String,
    val url: String? = null,
    val circuitName: String,
    val Location: LocationDto? = null
)

@Serializable
data class LocationDto(
    val lat: String? = null,
    val lng: String? = null,
    val locality: String? = null,
    val country: String? = null
)

@Serializable
data class SessionDto(
    val date: String,
    val time: String? = null
)

@Serializable
data class SprintScheduleDto(
    val date: String,
    val time: String? = null,
    val SprintQualifying: SessionDto? = null
)

// Race Results
@Serializable
data class ResultDto(
    val number: String,
    val position: String,
    val positionText: String? = null,
    val points: String,
    val Driver: DriverDto? = null,
    val Constructors: List<ConstructorDto> = emptyList(),
    val Constructor: ConstructorDto? = null,
    val grid: String? = null,
    val laps: String? = null,
    val status: String? = null,
    val Time: TimeDto? = null,
    val FastestLap: FastestLapDto? = null
)

@Serializable
data class TimeDto(
    val millis: String? = null,
    val time: String? = null
)

@Serializable
data class FastestLapDto(
    val rank: String? = null,
    val lap: String? = null,
    val Time: TimeDto? = null,
    val AverageSpeed: AverageSpeedDto? = null
)

@Serializable
data class AverageSpeedDto(
    val units: String? = null,
    val speed: String? = null
)

// Standings
@Serializable
data class DriverStandingsResponse(
    val MRData: DriverStandingsMRData
)

@Serializable
data class DriverStandingsMRData(
    val xmlns: String = "",
    val series: String = "f1",
    val url: String = "",
    val limit: String = "30",
    val offset: String = "0",
    val total: String = "0",
    val StandingsTable: StandingsTable
)

@Serializable
data class StandingsTable(
    val season: String? = null,
    val StandingsLists: List<StandingsList> = emptyList()
)

@Serializable
data class StandingsList(
    val season: String,
    val round: String,
    val DriverStandings: List<DriverStandingDto> = emptyList(),
    val ConstructorStandings: List<ConstructorStandingDto> = emptyList()
)

@Serializable
data class DriverStandingDto(
    val position: String,
    val positionText: String? = null,
    val points: String,
    val wins: String,
    val Driver: DriverDto,
    val Constructors: List<ConstructorDto> = emptyList()
)

@Serializable
data class ConstructorStandingsResponse(
    val MRData: ConstructorStandingsMRData
)

@Serializable
data class ConstructorStandingsMRData(
    val xmlns: String = "",
    val series: String = "f1",
    val url: String = "",
    val limit: String = "30",
    val offset: String = "0",
    val total: String = "0",
    val StandingsTable: StandingsTable
)

@Serializable
data class ConstructorStandingDto(
    val position: String,
    val positionText: String? = null,
    val points: String,
    val wins: String,
    val Constructor: ConstructorDto
)
