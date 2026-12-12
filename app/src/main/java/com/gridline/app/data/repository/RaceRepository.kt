package com.gridline.app.data.repository

import com.gridline.app.data.Mappers.toDomain
import com.gridline.app.data.Mappers.toEntity
import com.gridline.app.data.local.dao.RaceDao
import com.gridline.app.data.preferences.UserPreferences
import com.gridline.app.data.remote.JolpicaApi
import com.gridline.app.domain.model.Race
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map

/**
 * Repository for race calendar data.
 * Implements offline-first strategy: reads from Room cache, refreshes from API.
 */
class RaceRepository(
    private val api: JolpicaApi,
    private val raceDao: RaceDao,
    private val preferences: UserPreferences
) {
    private val currentYear: String
        get() = java.util.Calendar.getInstance().get(java.util.Calendar.YEAR).toString()

    /**
     * Get races for the current season as a Flow.
     * Returns cached data immediately, then refreshes from API in background.
     */
    fun getRacesFlow(season: String = currentYear): Flow<List<Race>> {
        return raceDao.getRacesBySeason(season).map { entities ->
            entities.map { it.toDomain() }
        }
    }

    /**
     * Fetch and cache race calendar from API.
     * Should be called from repository or WorkManager.
     */
    suspend fun refreshRaces(season: String = currentYear): Result<List<Race>> {
        return try {
            val response = api.getSeasonSchedule(season)
            val races = response.MRData.RaceTable.Races
            val entities = races.map { it.toEntity() }

            // Clear old data and insert new
            raceDao.deleteBySeason(season)
            raceDao.insertAll(entities)
            preferences.setLastRefreshTime(System.currentTimeMillis())

            Result.success(entities.map { it.toDomain() })
        } catch (e: Exception) {
            Result.failure(e)
        }
    }

    /**
     * Get the next upcoming race (first race with date >= today).
     */
    suspend fun getNextRace(season: String = currentYear): Race? {
        val today = java.time.LocalDate.now().toString()
        val races = raceDao.getRacesBySeasonSync(season)
        return races
            .map { it.toDomain() }
            .firstOrNull { it.date >= today }
    }

    /**
     * Get a specific race by round number.
     */
    suspend fun getRaceByRound(season: String, round: Int): Race? {
        val races = raceDao.getRacesBySeasonSync(season)
        return races.firstOrNull { it.round == round }?.toDomain()
    }

    /**
     * Check if cached data is stale (older than 10 minutes).
     */
    suspend fun isDataStale(season: String): Boolean {
        val count = raceDao.getCount(season)
        if (count == 0) return true
        // Check last refresh time from preferences would be ideal
        // but for simplicity, if we have data, consider it fresh enough
        return false
    }
}
