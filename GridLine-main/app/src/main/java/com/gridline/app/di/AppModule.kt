package com.gridline.app.di

import android.content.Context
import com.gridline.app.data.local.AppDatabase
import com.gridline.app.data.preferences.UserPreferences
import com.gridline.app.data.remote.JolpicaApiClient
import com.gridline.app.data.repository.*
import com.gridline.app.worker.WidgetUpdateWorker

/**
 * Manual dependency injection container.
 * Avoids Hilt/Koin overhead for a solo-dev project.
 * All dependencies are lazy singletons.
 */
class AppModule(private val context: Context) {

    val database: AppDatabase by lazy { AppDatabase.getInstance(context) }
    val preferences: UserPreferences by lazy { UserPreferences(context) }
    val api by lazy { JolpicaApiClient.api }

    // Repositories
    val raceRepository: RaceRepository by lazy {
        RaceRepository(api, database.raceDao(), preferences)
    }

    val driverRepository: DriverRepository by lazy {
        DriverRepository(api, database.driverDao())
    }

    val constructorRepository: ConstructorRepository by lazy {
        ConstructorRepository(api, database.constructorDao())
    }

    val standingsRepository: StandingsRepository by lazy {
        StandingsRepository(api, database.standingsDao())
    }

    // Worker coordinator
    val widgetUpdateWorker: WidgetUpdateWorker by lazy {
        WidgetUpdateWorker(context, raceRepository, standingsRepository, driverRepository, preferences)
    }
}
