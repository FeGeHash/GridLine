package com.gridline.app.ui.screens.standings

import android.app.Application
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import com.gridline.app.GridLineApplication
import com.gridline.app.domain.model.ConstructorStanding
import com.gridline.app.domain.model.DriverStanding
import kotlinx.coroutines.flow.*
import kotlinx.coroutines.launch

data class StandingsUiState(
    val driverStandings: List<DriverStanding> = emptyList(),
    val constructorStandings: List<ConstructorStanding> = emptyList(),
    val selectedTab: Int = 0,
    val isLoading: Boolean = true,
    val error: String? = null
)

class StandingsViewModel(application: Application) : AndroidViewModel(application) {
    private val app = application as GridLineApplication
    private val standingsRepo = app.appModule.standingsRepository

    private val _uiState = MutableStateFlow(StandingsUiState())
    val uiState: StateFlow<StandingsUiState> = _uiState.asStateFlow()

    init {
        observeStandings()
        refreshStandings()
    }

    private fun observeStandings() {
        viewModelScope.launch {
            standingsRepo.getDriverStandingsFlow().collect { standings ->
                _uiState.update { it.copy(driverStandings = standings, isLoading = false) }
            }
        }
        viewModelScope.launch {
            standingsRepo.getConstructorStandingsFlow().collect { standings ->
                _uiState.update { it.copy(constructorStandings = standings) }
            }
        }
    }

    private fun refreshStandings() {
        viewModelScope.launch {
            _uiState.update { it.copy(isLoading = true, error = null) }
            try {
                standingsRepo.refreshDriverStandings()
                standingsRepo.refreshConstructorStandings()
            } catch (e: Exception) {
                _uiState.update { it.copy(error = e.message, isLoading = false) }
            }
        }
    }

    fun selectTab(index: Int) {
        _uiState.update { it.copy(selectedTab = index) }
    }

    fun refresh() = refreshStandings()
}
