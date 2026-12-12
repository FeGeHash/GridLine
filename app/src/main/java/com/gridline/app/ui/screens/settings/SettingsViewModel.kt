package com.gridline.app.ui.screens.settings

import android.app.Application
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import com.gridline.app.GridLineApplication
import kotlinx.coroutines.flow.*
import kotlinx.coroutines.launch

data class SettingsUiState(
    val favoriteDriverId: String? = null,
    val favoriteDriverName: String? = null,
    val favoriteConstructorId: String? = null,
    val favoriteConstructorName: String? = null,
    val raceReminderEnabled: Boolean = true,
    val qualifyingReminderEnabled: Boolean = false
)

class SettingsViewModel(application: Application) : AndroidViewModel(application) {
    private val app = application as GridLineApplication
    private val preferences = app.appModule.preferences
    private val driverRepo = app.appModule.driverRepository
    private val constructorRepo = app.appModule.constructorRepository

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
    }

    fun setRaceReminder(enabled: Boolean) {
        viewModelScope.launch { preferences.setRaceReminder(enabled) }
    }

    fun setQualifyingReminder(enabled: Boolean) {
        viewModelScope.launch { preferences.setQualifyingReminder(enabled) }
    }
}
