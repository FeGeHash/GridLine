package com.gridline.app.data

import com.gridline.app.data.local.entity.*
import com.gridline.app.data.remote.dto.*
import com.gridline.app.domain.model.*

/**
 * Mapping functions between DTOs, entities, and domain models.
 */
object Mappers {

    // === Driver ===
    fun DriverDto.toEntity(season: String, constructorId: String? = null, constructorName: String? = null, lastUpdated: Long = System.currentTimeMillis()): DriverEntity {
        return DriverEntity(
            driverId = driverId,
            permanentNumber = permanentNumber,
            code = code,
            givenName = givenName,
            familyName = familyName,
            dateOfBirth = dateOfBirth,
            nationality = nationality,
            constructorId = constructorId,
            constructorName = constructorName,
            season = season,
            lastUpdated = lastUpdated
        )
    }

    fun DriverEntity.toDomain(): Driver {
        return Driver(
            driverId = driverId,
            permanentNumber = permanentNumber,
            code = code,
            givenName = givenName,
            familyName = familyName,
            dateOfBirth = dateOfBirth,
            nationality = nationality,
            constructorId = constructorId,
            constructorName = constructorName
        )
    }

    // === Constructor ===
    fun ConstructorDto.toEntity(season: String, lastUpdated: Long = System.currentTimeMillis()): ConstructorEntity {
        return ConstructorEntity(
            constructorId = constructorId,
            name = name,
            nationality = nationality,
            season = season,
            lastUpdated = lastUpdated
        )
    }

    fun ConstructorEntity.toDomain(): Constructor {
        return Constructor(
            constructorId = constructorId,
            name = name,
            nationality = nationality
        )
    }

    // === Race ===
    fun RaceDto.toEntity(lastUpdated: Long = System.currentTimeMillis()): RaceEntity {
        return RaceEntity(
            season = season,
            round = round.toIntOrNull() ?: 0,
            raceName = raceName,
            circuitId = Circuit.circuitId,
            circuitName = Circuit.circuitName,
            locality = Circuit.Location?.locality,
            country = Circuit.Location?.country,
            lat = Circuit.Location?.lat?.toDoubleOrNull(),
            lng = Circuit.Location?.lng?.toDoubleOrNull(),
            date = date,
            time = time,
            fp1Date = FirstPractice?.date,
            fp1Time = FirstPractice?.time,
            fp2Date = SecondPractice?.date,
            fp2Time = SecondPractice?.time,
            fp3Date = ThirdPractice?.date,
            fp3Time = ThirdPractice?.time,
            qualifyingDate = Qualifying?.date,
            qualifyingTime = Qualifying?.time,
            sprintDate = Sprint?.date,
            sprintTime = Sprint?.time,
            sprintQualifyingDate = Sprint?.SprintQualifying?.date,
            sprintQualifyingTime = Sprint?.SprintQualifying?.time,
            lastUpdated = lastUpdated
        )
    }

    fun RaceEntity.toDomain(): Race {
        val sessions = mutableListOf<Session>()

        // Sprint qualifying
        if (sprintQualifyingDate != null) {
            sessions.add(Session(SessionType.SPRINT_QUALIFYING, sprintQualifyingDate, sprintQualifyingTime))
        }
        // FP1
        if (fp1Date != null) {
            sessions.add(Session(SessionType.PRACTICE_1, fp1Date, fp1Time))
        }
        // FP2
        if (fp2Date != null) {
            sessions.add(Session(SessionType.PRACTICE_2, fp2Date, fp2Time))
        }
        // Sprint
        if (sprintDate != null) {
            sessions.add(Session(SessionType.SPRINT, sprintDate, sprintTime))
        }
        // FP3
        if (fp3Date != null) {
            sessions.add(Session(SessionType.PRACTICE_3, fp3Date, fp3Time))
        }
        // Qualifying
        if (qualifyingDate != null) {
            sessions.add(Session(SessionType.QUALIFYING, qualifyingDate, qualifyingTime))
        }
        // Race
        sessions.add(Session(SessionType.RACE, date, time))

        return Race(
            season = season,
            round = round,
            raceName = raceName,
            circuit = Circuit(
                circuitId = circuitId,
                circuitName = circuitName,
                locality = locality,
                country = country,
                lat = lat,
                lng = lng
            ),
            date = date,
            time = time,
            sessions = sessions.sortedBy { it.date + (it.time ?: "") }
        )
    }

    // === Standings ===
    fun DriverStandingDto.toEntity(season: String, lastUpdated: Long = System.currentTimeMillis()): DriverStandingEntity {
        return DriverStandingEntity(
            driverId = Driver.driverId,
            position = position.toIntOrNull() ?: 0,
            driverName = "${Driver.givenName} ${Driver.familyName}",
            driverCode = Driver.code,
            driverNumber = Driver.permanentNumber,
            constructorId = Constructors.firstOrNull()?.constructorId,
            constructorName = Constructors.firstOrNull()?.name,
            points = points.toDoubleOrNull() ?: 0.0,
            wins = wins.toIntOrNull() ?: 0,
            season = season,
            lastUpdated = lastUpdated
        )
    }

    fun DriverStandingEntity.toDomain(): DriverStanding {
        return DriverStanding(
            position = position,
            driverId = driverId,
            driverName = driverName,
            driverCode = driverCode,
            driverNumber = driverNumber,
            constructorId = constructorId,
            constructorName = constructorName,
            points = points,
            wins = wins
        )
    }

    fun ConstructorStandingDto.toEntity(season: String, lastUpdated: Long = System.currentTimeMillis()): ConstructorStandingEntity {
        return ConstructorStandingEntity(
            constructorId = Constructor.constructorId,
            position = position.toIntOrNull() ?: 0,
            constructorName = Constructor.name,
            nationality = Constructor.nationality,
            points = points.toDoubleOrNull() ?: 0.0,
            wins = wins.toIntOrNull() ?: 0,
            season = season,
            lastUpdated = lastUpdated
        )
    }

    fun ConstructorStandingEntity.toDomain(): ConstructorStanding {
        return ConstructorStanding(
            position = position,
            constructorId = constructorId,
            constructorName = constructorName,
            nationality = nationality,
            points = points,
            wins = wins
        )
    }
}
