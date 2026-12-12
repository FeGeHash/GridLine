package com.gridline.app.data.repository

import com.gridline.app.data.local.dao.DriverDao
import com.gridline.app.data.local.dao.DriverResultDao
import com.gridline.app.data.local.entity.DriverEntity
import com.gridline.app.data.local.entity.DriverResultEntity
import com.gridline.app.data.remote.JolpicaApi
import com.gridline.app.data.remote.dto.DriverDto
import com.gridline.app.domain.model.Driver
import com.gridline.app.domain.model.DriverRaceResult
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map

/**
 * Repository for driver data.
 * Categorizes drivers into Current (primary), Reserve, and Past (5 years).
 */
class DriverRepository(
    private val api: JolpicaApi,
    private val driverDao: DriverDao,
    private val driverResultDao: DriverResultDao
) {
    private val currentYear: String
        get() = java.util.Calendar.getInstance().get(java.util.Calendar.YEAR).toString()

    fun getDriversFlow(season: String = currentYear): Flow<List<Driver>> {
        return driverDao.getDriversBySeason(season).map { entities ->
            entities.map { it.toDomain() }
        }
    }

    fun getPrimaryDriversFlow(season: String = currentYear): Flow<List<Driver>> {
        return driverDao.getPrimaryDriversBySeason(season).map { it.map { e -> e.toDomain() } }
    }

    fun getReserveDriversFlow(season: String = currentYear): Flow<List<Driver>> {
        return driverDao.getReserveDriversBySeason(season).map { it.map { e -> e.toDomain() } }
    }

    fun getPastDriversFlow(minSeason: String): Flow<List<Driver>> {
        return driverDao.getPastDrivers(minSeason).map { it.map { e -> e.toDomain() } }
    }

    fun getDriverFlow(driverId: String): Flow<Driver?> {
        return driverDao.getDriverByIdFlow(driverId).map { it?.toDomain() }
    }

    suspend fun getDriverById(driverId: String): Driver? {
        return driverDao.getDriverById(driverId)?.toDomain()
    }

    /**
     * Refresh all drivers for current season and categorize them.
     * Primary = has standings entry (participated in races)
     * Reserve = appears in drivers list but not in standings
     */
    suspend fun refreshDrivers(season: String = currentYear): Result<List<Driver>> {
        return try {
            val driverResponse = api.getDrivers(season)
            val allDrivers = driverResponse.MRData.DriverTable.Drivers

            val constructorResponse = api.getConstructors(season)
            val constructorMap = constructorResponse.MRData.ConstructorTable.Constructors
                .associate { it.constructorId to it.name }

            // Get standings to determine primary vs reserve
            val standingsResponse = try {
                api.getDriverStandings(season)
            } catch (e: Exception) { null }

            val primaryDriverIds = standingsResponse?.MRData?.StandingsTable?.StandingsLists
                ?.firstOrNull()
                ?.DriverStandings
                ?.map { it.Driver.driverId }
                ?: emptyList()

            val entities = allDrivers.map { dto ->
                val isPrimary = dto.driverId in primaryDriverIds
                val constructorId = if (isPrimary) {
                    standingsResponse?.MRData?.StandingsTable?.StandingsLists?.firstOrNull()
                        ?.DriverStandings?.firstOrNull { it.Driver.driverId == dto.driverId }
                        ?.Constructors?.firstOrNull()?.constructorId
                } else null

                dto.toEntity(
                    season = season,
                    constructorId = constructorId,
                    constructorName = constructorId?.let { constructorMap[it] },
                    isReserve = !isPrimary,
                    hasStandings = isPrimary,
                    lastUpdated = System.currentTimeMillis()
                )
            }

            driverDao.deleteBySeason(season)
            driverDao.insertAll(entities)

            Result.success(entities.map { it.toDomain() })
        } catch (e: Exception) {
            Result.failure(e)
        }
    }

    /**
     * Get past drivers from the last N years.
     */
    suspend fun refreshPastDrivers(yearsBack: Int = 5): Result<Int> {
        return try {
            val currentYear = currentYear.toInt()
            var totalLoaded = 0

            for (year in (currentYear - yearsBack) until currentYear) {
                try {
                    val response = api.getDrivers(year.toString(), 100)
                    val entities = response.MRData.DriverTable.Drivers.map { dto ->
                        DriverEntity(
                            driverId = dto.driverId,
                            permanentNumber = dto.permanentNumber,
                            code = dto.code,
                            givenName = dto.givenName,
                            familyName = dto.familyName,
                            dateOfBirth = dto.dateOfBirth,
                            nationality = dto.nationality,
                            constructorId = null,
                            constructorName = null,
                            season = year.toString(),
                            isReserve = false,
                            hasStandings = false,
                            lastUpdated = System.currentTimeMillis()
                        )
                    }
                    driverDao.insertAll(entities)
                    totalLoaded += entities.size
                } catch (e: Exception) {
                    // Skip years that fail
                }
            }
            Result.success(totalLoaded)
        } catch (e: Exception) {
            Result.failure(e)
        }
    }

    /**
     * Get all race results for a driver in current season.
     */
    suspend fun refreshDriverResults(driverId: String, season: String = currentYear): Result<List<DriverRaceResult>> {
        return try {
            val response = api.getDriverSeasonResults(season, driverId)
            val results = response.MRData.RaceTable.Races.map { race ->
                val result = race.Results.firstOrNull()
                DriverResultEntity(
                    driverId = driverId,
                    season = season,
                    round = race.round.toIntOrNull() ?: 0,
                    raceName = race.raceName,
                    circuitName = race.Circuit.circuitName,
                    circuitLocation = race.Circuit.Location?.let { "${it.locality}, ${it.country}" } ?: "",
                    date = race.date,
                    position = result?.position?.toIntOrNull(),
                    positionText = result?.positionText,
                    points = result?.points?.toDoubleOrNull(),
                    grid = result?.grid?.toIntOrNull(),
                    status = result?.status,
                    constructorName = result?.Constructors?.firstOrNull()?.name ?: result?.Constructor?.name,
                    lastUpdated = System.currentTimeMillis()
                )
            }
            driverResultDao.deleteByDriverAndSeason(driverId, season)
            driverResultDao.insertAll(results)

            val domainResults = results.map { it.toDomain() }
            Result.success(domainResults)
        } catch (e: Exception) {
            Result.failure(e)
        }
    }

    fun getDriverResultsFlow(driverId: String, season: String = currentYear): Flow<List<DriverRaceResult>> {
        return driverResultDao.getResultsByDriverAndSeason(driverId, season).map { entities ->
            entities.map { it.toDomain() }
        }
    }

    suspend fun getCachedResults(driverId: String, season: String = currentYear): List<DriverRaceResult> {
        return driverResultDao.getResultsSync(driverId, season).map { it.toDomain() }
    }
}

// Domain mapper extensions
private fun DriverDto.toEntity(
    season: String,
    constructorId: String?,
    constructorName: String?,
    isReserve: Boolean,
    hasStandings: Boolean,
    lastUpdated: Long
): DriverEntity {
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
        isReserve = isReserve,
        hasStandings = hasStandings,
        lastUpdated = lastUpdated
    )
}

private fun DriverEntity.toDomain(): Driver {
    return Driver(
        driverId = driverId,
        permanentNumber = permanentNumber,
        code = code,
        givenName = givenName,
        familyName = familyName,
        dateOfBirth = dateOfBirth,
        nationality = nationality,
        constructorId = constructorId,
        constructorName = constructorName,
        hasStandings = hasStandings
    )
}

private fun DriverResultEntity.toDomain(): DriverRaceResult {
    return DriverRaceResult(
        season = season,
        round = round,
        raceName = raceName,
        circuitName = circuitName,
        circuitLocation = circuitLocation,
        date = date,
        position = position,
        positionText = positionText,
        points = points,
        grid = grid,
        laps = null,
        status = status,
        constructorName = constructorName
    )
}
