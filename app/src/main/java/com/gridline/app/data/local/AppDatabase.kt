package com.gridline.app.data.local

import android.content.Context
import androidx.room.Database
import androidx.room.Room
import androidx.room.RoomDatabase
import com.gridline.app.data.local.dao.*
import com.gridline.app.data.local.entity.*

@Database(
    entities = [
        DriverEntity::class,
        ConstructorEntity::class,
        RaceEntity::class,
        DriverStandingEntity::class,
        ConstructorStandingEntity::class,
        DriverResultEntity::class
    ],
    version = 2,
    exportSchema = true
)
abstract class AppDatabase : RoomDatabase() {
    abstract fun driverDao(): DriverDao
    abstract fun constructorDao(): ConstructorDao
    abstract fun raceDao(): RaceDao
    abstract fun standingsDao(): StandingsDao
    abstract fun driverResultDao(): DriverResultDao

    companion object {
        @Volatile
        private var INSTANCE: AppDatabase? = null

        fun getInstance(context: Context): AppDatabase {
            return INSTANCE ?: synchronized(this) {
                val instance = Room.databaseBuilder(
                    context.applicationContext,
                    AppDatabase::class.java,
                    "gridline_database"
                )
                    .fallbackToDestructiveMigration()
                    .build()
                INSTANCE = instance
                instance
            }
        }
    }
}
