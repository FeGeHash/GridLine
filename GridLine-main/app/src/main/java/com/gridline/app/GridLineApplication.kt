package com.gridline.app

import android.app.Application
import com.gridline.app.di.AppModule
import com.gridline.app.worker.WidgetUpdateWorker

/**
 * GRIDLINE Application class.
 * Initializes the dependency graph and schedules background work.
 */
class GridLineApplication : Application() {

    lateinit var appModule: AppModule
        private set

    override fun onCreate() {
        super.onCreate()
        instance = this
        appModule = AppModule(this)

        // Schedule periodic widget updates
        WidgetUpdateWorker.schedulePeriodicUpdate(this)

        // Initial data refresh
        scheduleInitialRefresh()
    }

    private fun scheduleInitialRefresh() {
        WidgetUpdateWorker.enqueueOneTimeRefresh(this)
    }

    companion object {
        lateinit var instance: GridLineApplication
            private set
    }
}
