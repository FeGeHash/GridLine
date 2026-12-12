package com.gridline.app.data.repository

import com.gridline.app.data.Mappers.toDomain
import com.gridline.app.data.Mappers.toEntity
import com.gridline.app.data.local.dao.StandingsDao
import com.gridline.app.data.remote.JolpicaApi
import com.gridline.app.domain.model.ConstructorStanding
import com.gridline.app.domain.model.DriverStanding
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map

/**
 * Repository for championship standings.
 */
class StandingsRepository(
    private val api: JolpicaApi,
    private val standingsDao: StandingsDao
) {
    private val currentYear: String
        get() = java.util.Calendar.getInstance().get(java.util.Calendar.YEAR).toString()

    fun getDriverStandingsFlow(season: String = currentYear): Flow<List<DriverStanding>> {
        return standingsDao.getDriverStandingsBySeason(season).map { entities ->
            entities.map { it.toDomain() }
        }
    }

    fun getConstructorStandingsFlow(season: String = currentYear): Flow<List<ConstructorStanding>> {
        return standingsDao.getConstructorStandingsBySeason(season).map { entities ->
            entities.map { it.toDomain() }
        }
    }

    suspend fun refreshDriverStandings(season: String = currentYear): Result<List<DriverStanding>> {
        return try {
            val response = api.getDriverStandings(season)
            val standingsList = response.MRData.StandingsTable.StandingsLists.firstOrNull()
            val entities = standingsList?.DriverStandings?.map {
                it.toEntity(season)
            } ?: emptyList()

            standingsDao.deleteDriverStandingsBySeason(season)
            standingsDao.insertDriverStandings(entities)

            Result.success(entities.map { it.toDomain() })
        } catch (e: Exception) {
            Result.failure(e)
        }
    }

    suspend fun refreshConstructorStandings(season: String = currentYear): Result<List<ConstructorStanding>> {
        return try {
            val response = api.getConstructorStandings(season)
            val standingsList = response.MRData.StandingsTable.StandingsLists.firstOrNull()
            val entities = standingsList?.ConstructorStandings?.map {
                it.toEntity(season)
            } ?: emptyList()

            standingsDao.deleteConstructorStandingsBySeason(season)
            standingsDao.insertConstructorStandings(entities)

            Result.success(entities.map { it.toDomain() })
        } catch (e: Exception) {
            Result.failure(e)
        }
    }
}
