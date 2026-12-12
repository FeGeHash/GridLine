package com.gridline.app.ui.screens.drivers

import android.app.Application
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import com.gridline.app.GridLineApplication
import com.gridline.app.domain.model.Driver
import com.gridline.app.domain.model.DriverCategory
import kotlinx.coroutines.flow.*
import kotlinx.coroutines.launch

data class DriversUiState(
    val currentDrivers: List<Driver> = emptyList(),
    val reserveDrivers: List<Driver> = emptyList(),
    val pastDrivers: List<Driver> = emptyList(),
    val selectedTab: Int = 0,
    val isLoading: Boolean = true,
    val isLoadingPast: Boolean = false,
    val error: String? = null,
    val searchQuery: String = ""
) {
    val displayedDrivers: List<Driver>
        get() {
            val drivers = when (selectedTab) {
                0 -> currentDrivers
                1 -> reserveDrivers
                2 -> pastDrivers
                else -> currentDrivers
            }
            return if (searchQuery.isBlank()) drivers
            else drivers.filter {
                it.fullName.contains(searchQuery, ignoreCase = true) ||
                it.code?.contains(searchQuery, ignoreCase = true) == true ||
                it.constructorName?.contains(searchQuery, ignoreCase = true) == true
            }
        }
}

class DriversViewModel(application: Application) : AndroidViewModel(application) {
    private val app = application as GridLineApplication
    private val driverRepo = app.appModule.driverRepository

    private val _uiState = MutableStateFlow(DriversUiState())
    val uiState: StateFlow<DriversUiState> = _uiState.asStateFlow()

    init {
        observeCurrentDrivers()
        observeReserveDrivers()
        refreshDrivers()
    }

    private fun observeCurrentDrivers() {
        viewModelScope.launch {
            driverRepo.getPrimaryDriversFlow().collect { drivers ->
                _uiState.update { it.copy(currentDrivers = drivers, isLoading = false) }
            }
        }
    }

    private fun observeReserveDrivers() {
        viewModelScope.launch {
            driverRepo.getReserveDriversFlow().collect { drivers ->
                _uiState.update { it.copy(reserveDrivers = drivers) }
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

    fun loadPastDrivers() {
        if (_uiState.value.pastDrivers.isNotEmpty()) return
        viewModelScope.launch {
            _uiState.update { it.copy(isLoadingPast = true) }
            driverRepo.refreshPastDrivers(5)
            driverRepo.getPastDriversFlow("2020").collect { drivers ->
                _uiState.update { it.copy(pastDrivers = drivers, isLoadingPast = false) }
            }
        }
    }

    fun selectTab(index: Int) {
        _uiState.update { it.copy(selectedTab = index) }
        if (index == 2) {
            loadPastDrivers()
        }
    }

    fun updateSearchQuery(query: String) {
        _uiState.update { it.copy(searchQuery = query) }
    }

    fun refresh() { refreshDrivers() }
}
