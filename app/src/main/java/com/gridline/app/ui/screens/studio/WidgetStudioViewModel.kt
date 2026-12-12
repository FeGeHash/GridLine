package com.gridline.app.ui.screens.studio

import android.app.Application
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import com.gridline.app.GridLineApplication
import com.gridline.app.data.preferences.UserPreferences
import kotlinx.coroutines.flow.*
import kotlinx.coroutines.launch

class WidgetStudioViewModel(application: Application) : AndroidViewModel(application) {
    private val app = application as GridLineApplication
    val preferences: UserPreferences = app.appModule.preferences

    private val _selectedWidget = MutableStateFlow(WidgetType.NEXT_RACE)
    val selectedWidget: StateFlow<WidgetType> = _selectedWidget.asStateFlow()

    private val _bgColor = MutableStateFlow("#090909")
    val bgColor: StateFlow<String> = _bgColor.asStateFlow()

    private val _accentColor = MutableStateFlow("#E10600")
    val accentColor: StateFlow<String> = _accentColor.asStateFlow()

    private val _textColor = MutableStateFlow("#FFFFFF")
    val textColor: StateFlow<String> = _textColor.asStateFlow()

    private val _cornerRadius = MutableStateFlow(16)
    val cornerRadius: StateFlow<Int> = _cornerRadius.asStateFlow()

    fun selectWidget(widget: WidgetType) {
        _selectedWidget.value = widget
        loadWidgetPrefs(widget)
    }

    private fun loadWidgetPrefs(widget: WidgetType) {
        viewModelScope.launch {
            when (widget) {
                WidgetType.NEXT_RACE -> {
                    _bgColor.value = preferences.getWidgetPref(UserPreferences.NR_BG_COLOR).first() ?: "#090909"
                    _accentColor.value = preferences.getWidgetPref(UserPreferences.NR_ACCENT_COLOR).first() ?: "#E10600"
                    _textColor.value = preferences.getWidgetPref(UserPreferences.NR_TEXT_COLOR).first() ?: "#FFFFFF"
                    _cornerRadius.value = preferences.getIntWidgetPref(UserPreferences.NR_CORNER_RADIUS).first() ?: 16
                }
                WidgetType.FAVORITE_DRIVER -> {
                    _bgColor.value = preferences.getWidgetPref(UserPreferences.FD_BG_COLOR).first() ?: "#090909"
                    _accentColor.value = preferences.getWidgetPref(UserPreferences.FD_ACCENT_COLOR).first() ?: "#E10600"
                    _textColor.value = preferences.getWidgetPref(UserPreferences.FD_TEXT_COLOR).first() ?: "#FFFFFF"
                    _cornerRadius.value = preferences.getIntWidgetPref(UserPreferences.FD_CORNER_RADIUS).first() ?: 16
                }
                WidgetType.CHAMPIONSHIP -> {
                    _bgColor.value = preferences.getWidgetPref(UserPreferences.CH_BG_COLOR).first() ?: "#090909"
                    _accentColor.value = preferences.getWidgetPref(UserPreferences.CH_ACCENT_COLOR).first() ?: "#E10600"
                    _textColor.value = preferences.getWidgetPref(UserPreferences.CH_TEXT_COLOR).first() ?: "#FFFFFF"
                    _cornerRadius.value = preferences.getIntWidgetPref(UserPreferences.CH_CORNER_RADIUS).first() ?: 16
                }
                WidgetType.RACE_WEEKEND -> {
                    _bgColor.value = preferences.getWidgetPref(UserPreferences.RW_BG_COLOR).first() ?: "#090909"
                    _accentColor.value = preferences.getWidgetPref(UserPreferences.RW_ACCENT_COLOR).first() ?: "#E10600"
                    _textColor.value = preferences.getWidgetPref(UserPreferences.RW_TEXT_COLOR).first() ?: "#FFFFFF"
                    _cornerRadius.value = preferences.getIntWidgetPref(UserPreferences.RW_CORNER_RADIUS).first() ?: 16
                }
                WidgetType.ALL_FINISHES -> {
                    _bgColor.value = "#090909"
                    _accentColor.value = "#E10600"
                    _textColor.value = "#FFFFFF"
                    _cornerRadius.value = 16
                }
            }
        }
    }

    fun setBgColor(color: String) { _bgColor.value = color }
    fun setAccentColor(color: String) { _accentColor.value = color }
    fun setTextColor(color: String) { _textColor.value = color }
    fun setCornerRadius(radius: Int) { _cornerRadius.value = radius }

    fun saveConfiguration() {
        viewModelScope.launch {
            val widget = _selectedWidget.value
            when (widget) {
                WidgetType.NEXT_RACE -> {
                    preferences.setStringPref(UserPreferences.NR_BG_COLOR, _bgColor.value)
                    preferences.setStringPref(UserPreferences.NR_ACCENT_COLOR, _accentColor.value)
                    preferences.setStringPref(UserPreferences.NR_TEXT_COLOR, _textColor.value)
                    preferences.setIntPref(UserPreferences.NR_CORNER_RADIUS, _cornerRadius.value)
                }
                WidgetType.FAVORITE_DRIVER -> {
                    preferences.setStringPref(UserPreferences.FD_BG_COLOR, _bgColor.value)
                    preferences.setStringPref(UserPreferences.FD_ACCENT_COLOR, _accentColor.value)
                    preferences.setStringPref(UserPreferences.FD_TEXT_COLOR, _textColor.value)
                    preferences.setIntPref(UserPreferences.FD_CORNER_RADIUS, _cornerRadius.value)
                }
                WidgetType.CHAMPIONSHIP -> {
                    preferences.setStringPref(UserPreferences.CH_BG_COLOR, _bgColor.value)
                    preferences.setStringPref(UserPreferences.CH_ACCENT_COLOR, _accentColor.value)
                    preferences.setStringPref(UserPreferences.CH_TEXT_COLOR, _textColor.value)
                    preferences.setIntPref(UserPreferences.CH_CORNER_RADIUS, _cornerRadius.value)
                }
                WidgetType.RACE_WEEKEND -> {
                    preferences.setStringPref(UserPreferences.RW_BG_COLOR, _bgColor.value)
                    preferences.setStringPref(UserPreferences.RW_ACCENT_COLOR, _accentColor.value)
                    preferences.setStringPref(UserPreferences.RW_TEXT_COLOR, _textColor.value)
                    preferences.setIntPref(UserPreferences.RW_CORNER_RADIUS, _cornerRadius.value)
                }
                WidgetType.ALL_FINISHES -> {}
            }
        }
    }
}

enum class WidgetType(val displayName: String) {
    NEXT_RACE("Next Race"),
    FAVORITE_DRIVER("Favorite Driver"),
    CHAMPIONSHIP("Championship"),
    RACE_WEEKEND("Race Weekend"),
    ALL_FINISHES("All Finishes")
}
