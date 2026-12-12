package com.gridline.app.worker

import android.content.Context
import androidx.work.*
import com.gridline.app.data.preferences.UserPreferences
import com.gridline.app.data.repository.*
import com.gridline.app.widget.*
import kotlinx.coroutines.flow.first
import java.util.concurrent.TimeUnit

/**
 * Coordinates background data refresh and widget updates.
 * Uses WorkManager for reliable background execution.
 */
class WidgetUpdateWorker(
    private val context: Context,
    private val raceRepository: RaceRepository,
    private val standingsRepository: StandingsRepository,
    private val driverRepository: DriverRepository,
    private val preferences: UserPreferences
) {

    /**
     * Performs a full data refresh from API.
     */
    suspend fun refreshAllData(): Result<Unit> {
        val season = preferences.currentSeason.first()
        val results = listOf(
            raceRepository.refreshRaces(season),
            driverRepository.refreshDrivers(season),
            standingsRepository.refreshDriverStandings(season),
            standingsRepository.refreshConstructorStandings(season)
        )

        val hasErrors = results.any { it.isFailure }
        if (hasErrors) {
            return Result.failure(results.firstOrNull { it.isFailure }?.exceptionOrNull() ?: Exception("Refresh failed"))
        }

        // Update all widgets after data refresh
        NextRaceWidget.updateAll(context)
        FavoriteDriverWidget.updateAll(context)
        ChampionshipWidget.updateAll(context)
        RaceWeekendWidget.updateAll(context)

        preferences.setLastRefreshTime(System.currentTimeMillis())
        return Result.success(Unit)
    }

    companion object {
        private const val WORK_NAME_PERIODIC = "gridline_periodic_refresh"
        private const val WORK_NAME_ONETIME = "gridline_one_time_refresh"

        /**
         * Schedules periodic data refresh every 30 minutes.
         */
        fun schedulePeriodicUpdate(context: Context) {
            val constraints = Constraints.Builder()
                .setRequiredNetworkType(NetworkType.CONNECTED)
                .build()

            val request = PeriodicWorkRequestBuilder<RefreshWorker>(30, TimeUnit.MINUTES)
                .setConstraints(constraints)
                .setBackoffCriteria(BackoffPolicy.LINEAR, 10, TimeUnit.MINUTES)
                .build()

            WorkManager.getInstance(context).enqueueUniquePeriodicWork(
                WORK_NAME_PERIODIC,
                ExistingPeriodicWorkPolicy.KEEP,
                request
            )
        }

        /**
         * Enqueues a one-time immediate refresh.
         */
        fun enqueueOneTimeRefresh(context: Context) {
            val constraints = Constraints.Builder()
                .setRequiredNetworkType(NetworkType.CONNECTED)
                .build()

            val request = OneTimeWorkRequestBuilder<RefreshWorker>()
                .setConstraints(constraints)
                .build()

            WorkManager.getInstance(context).enqueueUniqueWork(
                WORK_NAME_ONETIME,
                ExistingWorkPolicy.KEEP,
                request
            )
        }
    }
}

/**
 * WorkManager worker that performs data refresh.
 */
class RefreshWorker(
    context: Context,
    params: WorkerParameters
) : CoroutineWorker(context, params) {

    override suspend fun doWork(): Result {
        return try {
            val app = applicationContext as com.gridline.app.GridLineApplication
            val worker = app.appModule.widgetUpdateWorker
            worker.refreshAllData()
            Result.success()
        } catch (e: Exception) {
            Result.retry()
        }
    }
}
