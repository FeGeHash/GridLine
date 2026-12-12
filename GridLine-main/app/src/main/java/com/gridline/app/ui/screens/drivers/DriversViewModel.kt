package com.gridline.app.ui.screens.drivers

import android.app.Application
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import com.gridline.app.GridLineApplication
import com.gridline.app.domain.model.Driver
import kotlinx.coroutines.flow.*
import kotlinx.coroutines.launch

data class DriversUiState(
    val drivers: List<Driver> = emptyList(),
    val isLoading: Boolean = true,
    val error: String? = null,
    val searchQuery: String = ""
) {
    val filteredDrivers: List<Driver>
        get() = if (searchQuery.isBlank()) drivers
        else drivers.filter {
            it.fullName.contains(searchQuery, ignoreCase = true) ||
            it.code?.contains(searchQuery, ignoreCase = true) == true ||
            it.constructorName?.contains(searchQuery, ignoreCase = true) == true
        }
}

class DriversViewModel(application: Application) : AndroidViewModel(application) {
    private val app = application as GridLineApplication
    private val driverRepo = app.appModule.driverRepository

    private val _uiState = MutableStateFlow(DriversUiState())
    val uiState: StateFlow<DriversUiState> = _uiState.asStateFlow()

    init {
        observeDrivers()
        refreshDrivers()
    }

    private fun observeDrivers() {
        viewModelScope.launch {
            driverRepo.getDriversFlow().collect { drivers ->
                _uiState.update { it.copy(drivers = drivers, isLoading = false) }
            }
        }
    }

    private fun refreshDrivers() {
        viewModelScope.launch {
            _uiState.update { it.copy(isLoading = true, error = null) }
            val result = driverRepo.refreshDrivers()
            if (result.isFailure) {
                _uiState.update { it.copy(error = result.exceptionOrNull()?.message, isLoading = false) }
            }
        }
    }

    fun updateSearchQuery(query: String) {
        _uiState.update { it.copy(searchQuery = query) }
    }

    fun refresh() { refreshDrivers() }
}
