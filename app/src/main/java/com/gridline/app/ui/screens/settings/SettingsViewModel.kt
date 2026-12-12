package com.gridline.app.ui.screens.settings

import android.app.Application
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import com.gridline.app.GridLineApplication
import com.gridline.app.domain.model.Constructor
import com.gridline.app.domain.model.Driver
import com.gridline.app.widget.FavoriteDriverWidget
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.flow.*
import kotlinx.coroutines.launch

data class SettingsUiState(
    val favoriteDriverId: String? = null,
    val favoriteDriverName: String? = null,
    val favoriteConstructorId: String? = null,
    val favoriteConstructorName: String? = null,
    val raceReminderEnabled: Boolean = true,
    val qualifyingReminderEnabled: Boolean = false,
    val availableDrivers: List<Driver> = emptyList(),
    val primaryDrivers: List<Driver> = emptyList(),
    val reserveDrivers: List<Driver> = emptyList(),
    val availableTeams: List<Constructor> = emptyList()
)

@OptIn(ExperimentalCoroutinesApi::class)
class SettingsViewModel(application: Application) : AndroidViewModel(application) {
    private val app = application as GridLineApplication
    private val preferences = app.appModule.preferences
    private val driverRepo = app.appModule.driverRepository
    private val constructorRepo = app.appModule.constructorRepository
    private val standingsRepo = app.appModule.standingsRepository

    private val _uiState = MutableStateFlow(SettingsUiState())
    val uiState: StateFlow<SettingsUiState> = _uiState.asStateFlow()

    init {
        viewModelScope.launch {
            preferences.currentSeason
                .flatMapLatest { season -> driverRepo.getDriversFlow(season) }
                .collect { drivers ->
                    _uiState.update { state ->
                        val resolvedName = state.favoriteDriverId?.let { id ->
                            drivers.firstOrNull { it.driverId == id }?.fullName ?: state.favoriteDriverName
                        }
                        state.copy(
                            availableDrivers = drivers,
                            primaryDrivers = drivers.filter { it.hasStandings },
                            reserveDrivers = drivers.filter { !it.hasStandings },
                            favoriteDriverName = resolvedName
                        )
                    }
                }
        }
        viewModelScope.launch {
            preferences.favoriteDriverId.collect { driverId ->
                val name = driverId?.let { id ->
                    _uiState.value.availableDrivers.firstOrNull { it.driverId == id }?.fullName
                        ?: driverRepo.getDriverById(id)?.fullName
                }
                _uiState.update { it.copy(favoriteDriverId = driverId, favoriteDriverName = name) }
            }
        }
        viewModelScope.launch {
            preferences.currentSeason
                .flatMapLatest { season ->
                    combine(
                        standingsRepo.getConstructorStandingsFlow(season),
                        constructorRepo.getConstructorsFlow(season)
                    ) { standings, constructors ->
                        if (standings.isNotEmpty()) {
                            standings.map { s ->
                                Constructor(
                                    constructorId = s.constructorId,
                                    name = s.constructorName,
                                    nationality = s.nationality,
                                    position = s.position,
                                    points = s.points
                                )
                            }
                        } else {
                            constructors
                        }
                    }
                }
                .collect { teams ->
                    _uiState.update { state ->
                        val resolvedName = state.favoriteConstructorId?.let { id ->
                            teams.firstOrNull { it.constructorId == id }?.name ?: state.favoriteConstructorName
                        }
                        state.copy(
                            availableTeams = teams,
                            favoriteConstructorName = resolvedName
                        )
                    }
                }
        }
        viewModelScope.launch {
            preferences.favoriteConstructorId.collect { constructorId ->
                val name = constructorId?.let { id ->
                    _uiState.value.availableTeams.firstOrNull { it.constructorId == id }?.name
                        ?: constructorRepo.getConstructorById(id)?.name
                }
                _uiState.update { it.copy(favoriteConstructorId = constructorId, favoriteConstructorName = name) }
            }
        }
        viewModelScope.launch {
            preferences.raceReminderEnabled.collect { enabled ->
                _uiState.update { it.copy(raceReminderEnabled = enabled) }
            }
        }
        viewModelScope.launch {
            preferences.qualifyingReminderEnabled.collect { enabled ->
                _uiState.update { it.copy(qualifyingReminderEnabled = enabled) }
            }
        }
        ensureOptionsLoaded()
    }

    private fun ensureOptionsLoaded() {
        viewModelScope.launch {
            val season = preferences.currentSeason.first()
            try {
                driverRepo.refreshDrivers(season)
            } catch (_: Exception) {}
            try {
                standingsRepo.refreshConstructorStandings(season)
            } catch (_: Exception) {}
            try {
                constructorRepo.refreshConstructors(season)
            } catch (_: Exception) {}
        }
    }

    fun setFavoriteDriver(driverId: String?) {
        viewModelScope.launch {
            preferences.setFavoriteDriver(driverId)
            try {
                FavoriteDriverWidget.updateAll(app)
            } catch (_: Exception) {}
        }
    }

    fun clearFavoriteDriver() {
        setFavoriteDriver(null)
    }

    fun setFavoriteTeam(constructorId: String?) {
        viewModelScope.launch { preferences.setFavoriteConstructor(constructorId) }
    }

    fun clearFavoriteTeam() {
        setFavoriteTeam(null)
    }

    fun setRaceReminder(enabled: Boolean) {
        viewModelScope.launch { preferences.setRaceReminder(enabled) }
    }

    fun setQualifyingReminder(enabled: Boolean) {
        viewModelScope.launch { preferences.setQualifyingReminder(enabled) }
    }
}
