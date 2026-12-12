package com.gridline.app.data.preferences

import android.content.Context
import androidx.datastore.core.DataStore
import androidx.datastore.preferences.core.*
import androidx.datastore.preferences.preferencesDataStore
import com.gridline.app.ui.theme.AppTheme
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map

class UserPreferences(private val context: Context) {

    companion object {
        private val Context.dataStore: DataStore<Preferences> by preferencesDataStore(name = "gridline_preferences")

        // Theme
        val APP_THEME = stringPreferencesKey("app_theme")

        // Favorites
        val FAVORITE_DRIVER_ID = stringPreferencesKey("favorite_driver_id")
        val FAVORITE_CONSTRUCTOR_ID = stringPreferencesKey("favorite_constructor_id")

        // Season
        val CURRENT_SEASON = stringPreferencesKey("current_season")

        // Notifications
        val RACE_REMINDER_ENABLED = booleanPreferencesKey("race_reminder_enabled")
        val QUALIFYING_REMINDER_ENABLED = booleanPreferencesKey("qualifying_reminder_enabled")

        // Animation
        val REDUCED_MOTION = booleanPreferencesKey("reduced_motion")

        // Last refresh
        val LAST_REFRESH_TIME = longPreferencesKey("last_refresh_time")

        // Widget customization - Next Race
        val NR_BG_COLOR = stringPreferencesKey("nr_bg_color")
        val NR_ACCENT_COLOR = stringPreferencesKey("nr_accent_color")
        val NR_TEXT_COLOR = stringPreferencesKey("nr_text_color")
        val NR_LAYOUT = stringPreferencesKey("nr_layout")
        val NR_SHOW_COUNTDOWN = booleanPreferencesKey("nr_show_countdown")
        val NR_CORNER_RADIUS = intPreferencesKey("nr_corner_radius")
        val NR_SHOW_PORTRAIT = booleanPreferencesKey("nr_show_portrait")

        // Widget customization - Favorite Driver
        val FD_BG_COLOR = stringPreferencesKey("fd_bg_color")
        val FD_ACCENT_COLOR = stringPreferencesKey("fd_accent_color")
        val FD_TEXT_COLOR = stringPreferencesKey("fd_text_color")
        val FD_LAYOUT = stringPreferencesKey("fd_layout")
        val FD_CORNER_RADIUS = intPreferencesKey("fd_corner_radius")
        val FD_SHOW_PORTRAIT = booleanPreferencesKey("fd_show_portrait")
        val FD_PORTRAIT_CROP = stringPreferencesKey("fd_portrait_crop")

        // Widget customization - Championship
        val CH_BG_COLOR = stringPreferencesKey("ch_bg_color")
        val CH_ACCENT_COLOR = stringPreferencesKey("ch_accent_color")
        val CH_TEXT_COLOR = stringPreferencesKey("ch_text_color")
        val CH_LAYOUT = stringPreferencesKey("ch_layout")
        val CH_CORNER_RADIUS = intPreferencesKey("ch_corner_radius")
        val CH_SHOW_TOP = intPreferencesKey("ch_show_top")

        // Widget customization - Race Weekend
        val RW_BG_COLOR = stringPreferencesKey("rw_bg_color")
        val RW_ACCENT_COLOR = stringPreferencesKey("rw_accent_color")
        val RW_TEXT_COLOR = stringPreferencesKey("rw_text_color")
        val RW_LAYOUT = stringPreferencesKey("rw_layout")
        val RW_CORNER_RADIUS = intPreferencesKey("rw_corner_radius")

        // Widget customization - All Finishes
        val AF_BG_COLOR = stringPreferencesKey("af_bg_color")
        val AF_ACCENT_COLOR = stringPreferencesKey("af_accent_color")
        val AF_TEXT_COLOR = stringPreferencesKey("af_text_color")
        val AF_LAYOUT = stringPreferencesKey("af_layout")
        val AF_CORNER_RADIUS = intPreferencesKey("af_corner_radius")
    }

    // === Theme ===
    val appTheme: Flow<AppTheme> = context.dataStore.data.map { prefs ->
        val name = prefs[APP_THEME] ?: AppTheme.CARBON.name
        try { AppTheme.valueOf(name) } catch (e: Exception) { AppTheme.CARBON }
    }

    suspend fun setAppTheme(theme: AppTheme) {
        context.dataStore.edit { it[APP_THEME] = theme.name }
    }

    // === Favorites ===
    val favoriteDriverId: Flow<String?> = context.dataStore.data.map { it[FAVORITE_DRIVER_ID] }
    val favoriteConstructorId: Flow<String?> = context.dataStore.data.map { it[FAVORITE_CONSTRUCTOR_ID] }

    suspend fun setFavoriteDriver(driverId: String?) {
        context.dataStore.edit { prefs ->
            if (driverId != null) prefs[FAVORITE_DRIVER_ID] = driverId
            else prefs.remove(FAVORITE_DRIVER_ID)
        }
    }

    suspend fun setFavoriteConstructor(constructorId: String?) {
        context.dataStore.edit { prefs ->
            if (constructorId != null) prefs[FAVORITE_CONSTRUCTOR_ID] = constructorId
            else prefs.remove(FAVORITE_CONSTRUCTOR_ID)
        }
    }

    // === Season ===
    val currentSeason: Flow<String> = context.dataStore.data.map {
        it[CURRENT_SEASON] ?: java.util.Calendar.getInstance().get(java.util.Calendar.YEAR).toString()
    }

    suspend fun setCurrentSeason(season: String) {
        context.dataStore.edit { it[CURRENT_SEASON] = season }
    }

    // === Notifications ===
    val raceReminderEnabled: Flow<Boolean> = context.dataStore.data.map { it[RACE_REMINDER_ENABLED] ?: true }
    val qualifyingReminderEnabled: Flow<Boolean> = context.dataStore.data.map { it[QUALIFYING_REMINDER_ENABLED] ?: false }

    suspend fun setRaceReminder(enabled: Boolean) {
        context.dataStore.edit { it[RACE_REMINDER_ENABLED] = enabled }
    }

    suspend fun setQualifyingReminder(enabled: Boolean) {
        context.dataStore.edit { it[QUALIFYING_REMINDER_ENABLED] = enabled }
    }

    // === Animation ===
    val reducedMotion: Flow<Boolean> = context.dataStore.data.map { it[REDUCED_MOTION] ?: false }

    suspend fun setReducedMotion(enabled: Boolean) {
        context.dataStore.edit { it[REDUCED_MOTION] = enabled }
    }

    // === Widget Customization ===
    fun getStringPref(key: Preferences.Key<String>): Flow<String?> = context.dataStore.data.map { it[key] }
    fun getIntPref(key: Preferences.Key<Int>): Flow<Int?> = context.dataStore.data.map { it[key] }
    fun getBoolPref(key: Preferences.Key<Boolean>): Flow<Boolean?> = context.dataStore.data.map { it[key] }

    suspend fun setStringPref(key: Preferences.Key<String>, value: String) {
        context.dataStore.edit { it[key] = value }
    }

    suspend fun setIntPref(key: Preferences.Key<Int>, value: Int) {
        context.dataStore.edit { it[key] = value }
    }

    suspend fun setBoolPref(key: Preferences.Key<Boolean>, value: Boolean) {
        context.dataStore.edit { it[key] = value }
    }

    // === Last Refresh ===
    val lastRefreshTime: Flow<Long> = context.dataStore.data.map { it[LAST_REFRESH_TIME] ?: 0L }

    suspend fun setLastRefreshTime(time: Long) {
        context.dataStore.edit { it[LAST_REFRESH_TIME] = time }
    }
}
