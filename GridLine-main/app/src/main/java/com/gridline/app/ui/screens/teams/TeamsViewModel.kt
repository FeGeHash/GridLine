package com.gridline.app.ui.screens.teams

import android.app.Application
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import com.gridline.app.GridLineApplication
import com.gridline.app.domain.model.Constructor
import com.gridline.app.domain.model.ConstructorStanding
import kotlinx.coroutines.flow.*
import kotlinx.coroutines.launch

data class TeamsUiState(
    val constructors: List<Constructor> = emptyList(),
    val standings: List<ConstructorStanding> = emptyList(),
    val isLoading: Boolean = true,
    val error: String? = null
)

class TeamsViewModel(application: Application) : AndroidViewModel(application) {
    private val app = application as GridLineApplication
    private val constructorRepo = app.appModule.constructorRepository
    private val standingsRepo = app.appModule.standingsRepository

    private val _uiState = MutableStateFlow(TeamsUiState())
    val uiState: StateFlow<TeamsUiState> = _uiState.asStateFlow()

    init {
        observeData()
        refreshData()
    }

    private fun observeData() {
        viewModelScope.launch {
            constructorRepo.getConstructorsFlow().collect { constructors ->
                _uiState.update { it.copy(constructors = constructors, isLoading = false) }
            }
        }
        viewModelScope.launch {
            standingsRepo.getConstructorStandingsFlow().collect { standings ->
                _uiState.update { it.copy(standings = standings) }
            }
        }
    }

    private fun refreshData() {
        viewModelScope.launch {
            _uiState.update { it.copy(isLoading = true, error = null) }
            try {
                constructorRepo.refreshConstructors()
                standingsRepo.refreshConstructorStandings()
            } catch (e: Exception) {
                _uiState.update { it.copy(error = e.message, isLoading = false) }
            }
        }
    }

    fun refresh() = refreshData()
}
