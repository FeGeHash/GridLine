package com.gridline.app.data.repository

import com.gridline.app.data.Mappers.toDomain
import com.gridline.app.data.Mappers.toEntity
import com.gridline.app.data.local.dao.DriverDao
import com.gridline.app.data.remote.JolpicaApi
import com.gridline.app.domain.model.Driver
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map

/**
 * Repository for driver data.
 */
class DriverRepository(
    private val api: JolpicaApi,
    private val driverDao: DriverDao
) {
    private val currentYear: String
        get() = java.util.Calendar.getInstance().get(java.util.Calendar.YEAR).toString()

    fun getDriversFlow(season: String = currentYear): Flow<List<Driver>> {
        return driverDao.getDriversBySeason(season).map { entities ->
            entities.map { it.toDomain() }
        }
    }

    fun getDriverFlow(driverId: String): Flow<Driver?> {
        return driverDao.getDriverByIdFlow(driverId).map { it?.toDomain() }
    }

    suspend fun getDriverById(driverId: String): Driver? {
        return driverDao.getDriverById(driverId)?.toDomain()
    }

    suspend fun refreshDrivers(season: String = currentYear): Result<List<Driver>> {
        return try {
            // Get drivers
            val driverResponse = api.getDrivers(season)
            val drivers = driverResponse.MRData.DriverTable.Drivers

            // Get constructors to map driver->constructor
            val constructorMap = try {
                api.getConstructors(season).MRData.ConstructorTable.Constructors
                    .associate { it.constructorId to it.name }
            } catch (_: Exception) { emptyMap() }

            // For current season, try to get standings to find constructor associations
            val standingsResponse = try {
                api.getDriverStandings(season)
            } catch (e: Exception) { null }

            val driverConstructorMap = standingsResponse?.MRData?.StandingsTable?.StandingsLists
                ?.firstOrNull()
                ?.DriverStandings
                ?.associate { it.Driver.driverId to it.Constructors.firstOrNull()?.constructorId }
                ?: emptyMap()

            val entities = drivers.map { dto ->
                val constructorId = driverConstructorMap[dto.driverId]
                dto.toEntity(
                    season = season,
                    constructorId = constructorId,
                    constructorName = constructorId?.let { constructorMap[it] }
                )
            }

            driverDao.deleteBySeason(season)
            driverDao.insertAll(entities)

            Result.success(entities.map { it.toDomain() })
        } catch (e: Exception) {
            Result.failure(e)
        }
    }
}
