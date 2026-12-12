package com.gridline.app.ui.screens.home

import android.app.Application
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import com.gridline.app.GridLineApplication
import com.gridline.app.domain.model.*
import kotlinx.coroutines.flow.*
import kotlinx.coroutines.launch

data class HomeUiState(
    val nextRace: Race? = null,
    val favoriteDriver: Driver? = null,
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
                // Try refreshing data
                val season = preferences.currentSeason.first()
                raceRepo.refreshRaces(season)
                driverRepo.refreshDrivers(season)
                standingsRepo.refreshDriverStandings(season)
            } catch (e: Exception) {
                // Silently fail - we have cached data
            }
            _uiState.update { it.copy(isLoading = false) }
        }
    }

    private fun observeData() {
        viewModelScope.launch {
            // Observe races for next race
            raceRepo.getRacesFlow().collect { races ->
                val today = java.time.LocalDate.now().toString()
                val nextRace = races.firstOrNull { it.date >= today }

                // Find upcoming sessions (next 7 days)
                val upcomingSessions = mutableListOf<Pair<Race, Session>>()
                for (race in races.take(3)) {
                    for (session in race.sessions) {
                        val sessionDate = session.date
                        if (sessionDate >= today && sessionDate <= java.time.LocalDate.now().plusDays(14).toString()) {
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
            // Observe favorite driver reactively as preferences or DB change
            @OptIn(kotlinx.coroutines.ExperimentalCoroutinesApi::class)
            preferences.favoriteDriverId
                .flatMapLatest { favoriteId ->
                    if (favoriteId != null) {
                        driverRepo.getDriverFlow(favoriteId)
                    } else {
                        flowOf(null)
                    }
                }
                .collect { driver ->
                    _uiState.update { it.copy(favoriteDriver = driver) }
                }
        }

        viewModelScope.launch {
            // Observe standings
            standingsRepo.getDriverStandingsFlow().collect { standings ->
                _uiState.update { it.copy(driverStandings = standings.take(5)) }
            }
        }
    }

    fun refresh() {
        loadData()
    }
}
