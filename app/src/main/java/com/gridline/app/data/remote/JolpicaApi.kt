package com.gridline.app.data.remote

import com.gridline.app.data.remote.dto.*
import retrofit2.http.GET
import retrofit2.http.Path
import retrofit2.http.Query

/**
 * Jolpica F1 API service interface.
 * Base URL: https://api.jolpi.ca/ergast/f1/
 *
 * Rate limits: 4 requests/second, 500/hour
 * Cache-Control: max-age=600
 */
interface JolpicaApi {

    /**
     * Get the race calendar for a season.
     * GET /{season}.json — returns all races with session times.
     */
    @GET("{season}.json")
    suspend fun getSeasonSchedule(
        @Path("season") season: String = "current"
    ): RaceResponse

    /**
     * Get a specific round's schedule.
     */
    @GET("{season}/{round}.json")
    suspend fun getRaceSchedule(
        @Path("season") season: String,
        @Path("round") round: String
    ): RaceResponse

    /**
     * Get all drivers for a season.
     */
    @GET("{season}/drivers.json")
    suspend fun getDrivers(
        @Path("season") season: String = "current",
        @Query("limit") limit: Int = 100
    ): DriverResponse

    /**
     * Get a specific driver.
     */
    @GET("drivers/{driverId}.json")
    suspend fun getDriver(
        @Path("driverId") driverId: String
    ): DriverResponse

    /**
     * Get all constructors for a season.
     */
    @GET("{season}/constructors.json")
    suspend fun getConstructors(
        @Path("season") season: String = "current",
        @Query("limit") limit: Int = 100
    ): ConstructorResponse

    /**
     * Get driver standings for a season.
     */
    @GET("{season}/driverstandings.json")
    suspend fun getDriverStandings(
        @Path("season") season: String = "current",
        @Query("limit") limit: Int = 100
    ): DriverStandingsResponse

    /**
     * Get constructor standings for a season.
     */
    @GET("{season}/constructorstandings.json")
    suspend fun getConstructorStandings(
        @Path("season") season: String = "current",
        @Query("limit") limit: Int = 100
    ): ConstructorStandingsResponse

    /**
     * Get race results for a season/round.
     */
    @GET("{season}/{round}/results.json")
    suspend fun getRaceResults(
        @Path("season") season: String,
        @Path("round") round: String,
        @Query("limit") limit: Int = 100
    ): RaceResponse

    /**
     * Get all race results for a driver in a season.
     * Used for "all finishes" widget and driver stats.
     */
    @GET("{season}/drivers/{driverId}/results.json")
    suspend fun getDriverSeasonResults(
        @Path("season") season: String,
        @Path("driverId") driverId: String,
        @Query("limit") limit: Int = 100
    ): RaceResponse

    companion object {
        const val BASE_URL = "https://api.jolpi.ca/ergast/f1/"
    }
}
