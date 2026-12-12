package com.gridline.app.data.local.dao

import androidx.room.*
import com.gridline.app.data.local.entity.*
import kotlinx.coroutines.flow.Flow

@Dao
interface DriverDao {
    @Query("SELECT * FROM drivers WHERE season = :season ORDER BY familyName ASC")
    fun getDriversBySeason(season: String): Flow<List<DriverEntity>>

    @Query("SELECT * FROM drivers WHERE driverId = :driverId LIMIT 1")
    suspend fun getDriverById(driverId: String): DriverEntity?

    @Query("SELECT * FROM drivers WHERE driverId = :driverId LIMIT 1")
    fun getDriverByIdFlow(driverId: String): Flow<DriverEntity?>

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertAll(drivers: List<DriverEntity>)

    @Query("DELETE FROM drivers WHERE season = :season")
    suspend fun deleteBySeason(season: String)

    @Query("SELECT COUNT(*) FROM drivers WHERE season = :season")
    suspend fun getCount(season: String): Int
}

@Dao
interface ConstructorDao {
    @Query("SELECT * FROM constructors WHERE season = :season ORDER BY name ASC")
    fun getConstructorsBySeason(season: String): Flow<List<ConstructorEntity>>

    @Query("SELECT * FROM constructors WHERE constructorId = :constructorId LIMIT 1")
    suspend fun getConstructorById(constructorId: String): ConstructorEntity?

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertAll(constructors: List<ConstructorEntity>)

    @Query("DELETE FROM constructors WHERE season = :season")
    suspend fun deleteBySeason(season: String)

    @Query("SELECT COUNT(*) FROM constructors WHERE season = :season")
    suspend fun getCount(season: String): Int
}

@Dao
interface RaceDao {
    @Query("SELECT * FROM races WHERE season = :season ORDER BY round ASC")
    fun getRacesBySeason(season: String): Flow<List<RaceEntity>>

    @Query("SELECT * FROM races WHERE season = :season ORDER BY round ASC")
    suspend fun getRacesBySeasonSync(season: String): List<RaceEntity>

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertAll(races: List<RaceEntity>)

    @Query("DELETE FROM races WHERE season = :season")
    suspend fun deleteBySeason(season: String)

    @Query("SELECT COUNT(*) FROM races WHERE season = :season")
    suspend fun getCount(season: String): Int
}

@Dao
interface StandingsDao {
    @Query("SELECT * FROM driver_standings WHERE season = :season ORDER BY position ASC")
    fun getDriverStandingsBySeason(season: String): Flow<List<DriverStandingEntity>>

    @Query("SELECT * FROM constructor_standings WHERE season = :season ORDER BY position ASC")
    fun getConstructorStandingsBySeason(season: String): Flow<List<ConstructorStandingEntity>>

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertDriverStandings(standings: List<DriverStandingEntity>)

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertConstructorStandings(standings: List<ConstructorStandingEntity>)

    @Query("DELETE FROM driver_standings WHERE season = :season")
    suspend fun deleteDriverStandingsBySeason(season: String)

    @Query("DELETE FROM constructor_standings WHERE season = :season")
    suspend fun deleteConstructorStandingsBySeason(season: String)

    @Query("SELECT COUNT(*) FROM driver_standings WHERE season = :season")
    suspend fun getDriverStandingsCount(season: String): Int
}
