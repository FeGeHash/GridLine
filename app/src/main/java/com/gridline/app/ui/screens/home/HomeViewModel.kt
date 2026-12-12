package com.gridline.app.ui.screens.home

import android.app.Application
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import com.gridline.app.GridLineApplication
import com.gridline.app.domain.model.*
import com.gridline.app.ui.theme.AppTheme
import kotlinx.coroutines.flow.*
import kotlinx.coroutines.launch

data class HomeUiState(
    val nextRace: Race? = null,
    val favoriteDriver: Driver? = null,
    val favoriteDriverStanding: DriverStanding? = null,
    val driverStandings: List<DriverStanding> = emptyList(),
    val upcomingSessions: List<Pair<Race, Session>> = emptyList(),
    val isLoading: Boolean = true,
    val error: String? = null
)

class HomeViewModel(application: Application) : AndroidViewModel(application) {
    private val app = application as GridLineApplication
    private val raceRepo = app.appModule.raceRepository
    private val driverRepo = app.appModule.driverRepository
    private val standingsRepo = app.appModule.standingsRepository
    private val preferences = app.appModule.preferences

    val theme: Flow<AppTheme> = preferences.appTheme

    private val _uiState = MutableStateFlow(HomeUiState())
    val uiState: StateFlow<HomeUiState> = _uiState.asStateFlow()

    init {
        loadData()
        observeData()
    }

    private fun loadData() {
        viewModelScope.launch {
            _uiState.update { it.copy(isLoading = true, error = null) }
            try {
                val season = preferences.currentSeason.first()
                raceRepo.refreshRaces(season)
                driverRepo.refreshDrivers(season)
                standingsRepo.refreshDriverStandings(season)
            } catch (e: Exception) {
                // Silently fail — we have cached data
            }
            _uiState.update { it.copy(isLoading = false) }
        }
    }

    private fun observeData() {
        viewModelScope.launch {
            raceRepo.getRacesFlow().collect { races ->
                val today = java.time.LocalDate.now().toString()
                val nextRace = races.firstOrNull { it.date >= today }

                val upcomingSessions = mutableListOf<Pair<Race, Session>>()
                for (race in races.take(3)) {
                    for (session in race.sessions) {
                        if (session.date >= today && session.date <= java.time.LocalDate.now().plusDays(14).toString()) {
                            upcomingSessions.add(race to session)
                        }
                    }
                }

                _uiState.update { it.copy(
                    nextRace = nextRace,
                    upcomingSessions = upcomingSessions.take(6)
                )}
            }
        }

        viewModelScope.launch {
            val favoriteId = preferences.favoriteDriverId.first()
            if (favoriteId != null) {
                driverRepo.getDriverFlow(favoriteId).collect { driver ->
                    _uiState.update { it.copy(favoriteDriver = driver) }
                }
            }
        }

        viewModelScope.launch {
            val favoriteId = preferences.favoriteDriverId.first()
            standingsRepo.getDriverStandingsFlow().collect { standings ->
                _uiState.update {
                    it.copy(
                        driverStandings = standings.take(5),
                        favoriteDriverStanding = standings.firstOrNull { s -> s.driverId == favoriteId }
                    )
                }
            }
        }
    }

    fun refresh() { loadData() }
}
