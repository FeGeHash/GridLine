package com.gridline.app.ui.screens.calendar

import android.app.Application
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import com.gridline.app.GridLineApplication
import com.gridline.app.domain.model.Race
import kotlinx.coroutines.flow.*
import kotlinx.coroutines.launch

data class CalendarUiState(
    val races: List<Race> = emptyList(),
    val isLoading: Boolean = true,
    val error: String? = null
)

class CalendarViewModel(application: Application) : AndroidViewModel(application) {
    private val app = application as GridLineApplication
    private val raceRepo = app.appModule.raceRepository

    private val _uiState = MutableStateFlow(CalendarUiState())
    val uiState: StateFlow<CalendarUiState> = _uiState.asStateFlow()

    init {
        observeRaces()
        refreshRaces()
    }

    private fun observeRaces() {
        viewModelScope.launch {
            raceRepo.getRacesFlow().collect { races ->
                _uiState.update { it.copy(races = races, isLoading = false) }
            }
        }
    }

    private fun refreshRaces() {
        viewModelScope.launch {
            _uiState.update { it.copy(isLoading = true, error = null) }
            val result = raceRepo.refreshRaces()
            if (result.isFailure) {
                _uiState.update { it.copy(error = result.exceptionOrNull()?.message, isLoading = false) }
            }
        }
    }

    fun refresh() = refreshRaces()
}
