package com.gridline.app.ui.screens.settings

import android.app.Application
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import com.gridline.app.GridLineApplication
import com.gridline.app.domain.model.Constructor
import com.gridline.app.domain.model.Driver
import com.gridline.app.ui.theme.AppTheme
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
    val availableTeams: List<Constructor> = emptyList()
)

class SettingsViewModel(application: Application) : AndroidViewModel(application) {
    private val app = application as GridLineApplication
    private val preferences = app.appModule.preferences
    private val driverRepo = app.appModule.driverRepository
    private val constructorRepo = app.appModule.constructorRepository
    private val standingsRepo = app.appModule.standingsRepository

    val currentTheme: StateFlow<AppTheme> = preferences.appTheme.stateIn(
        scope = viewModelScope,
        started = SharingStarted.WhileSubscribed(5000),
        initialValue = AppTheme.CARBON
    )

    private val _uiState = MutableStateFlow(SettingsUiState())
    val uiState: StateFlow<SettingsUiState> = _uiState.asStateFlow()

    init {
        viewModelScope.launch {
            preferences.favoriteDriverId.collect { driverId ->
                val name = driverId?.let { driverRepo.getDriverById(it)?.fullName }
                _uiState.update { it.copy(favoriteDriverId = driverId, favoriteDriverName = name) }
            }
        }
        viewModelScope.launch {
            preferences.favoriteConstructorId.collect { constructorId ->
                val name = constructorId?.let { constructorRepo.getConstructorById(it)?.name }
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
        viewModelScope.launch {
            driverRepo.getDriversFlow().collect { drivers ->
                _uiState.update { it.copy(availableDrivers = drivers) }
            }
        }
        viewModelScope.launch {
            standingsRepo.getConstructorStandingsFlow().collect { standings ->
                val teams = standings.map { s ->
                    Constructor(
                        constructorId = s.constructorId,
                        name = s.constructorName,
                        nationality = s.nationality,
                        position = s.position,
                        points = s.points
                    )
                }
                _uiState.update { state ->
                    if (state.availableTeams.isEmpty()) {
                        state.copy(availableTeams = teams)
                    } else {
                        state
                    }
                }
            }
        }
        viewModelScope.launch {
            constructorRepo.getConstructorsFlow().collect { constructors ->
                _uiState.update { state ->
                    if (state.availableTeams.isEmpty()) {
                        state.copy(availableTeams = constructors)
                    } else {
                        state
                    }
                }
            }
        }
    }

    fun setTheme(theme: AppTheme) {
        viewModelScope.launch { preferences.setAppTheme(theme) }
    }

    fun setFavoriteDriver(driverId: String?) {
        viewModelScope.launch { preferences.setFavoriteDriver(driverId) }
    }

    fun setFavoriteTeam(constructorId: String?) {
        viewModelScope.launch { preferences.setFavoriteConstructor(constructorId) }
    }

    fun clearFavoriteDriver() {
        viewModelScope.launch { preferences.setFavoriteDriver(null) }
    }

    fun clearFavoriteTeam() {
        viewModelScope.launch { preferences.setFavoriteConstructor(null) }
    }

    fun setRaceReminder(enabled: Boolean) {
        viewModelScope.launch { preferences.setRaceReminder(enabled) }
    }

    fun setQualifyingReminder(enabled: Boolean) {
        viewModelScope.launch { preferences.setQualifyingReminder(enabled) }
    }
}
