package com.gridline.app.ui.navigation

/**
 * Navigation route definitions.
 */
sealed class Screen(val route: String) {
    data object Home : Screen("home")
    data object Drivers : Screen("drivers")
    data object DriverDetail : Screen("driver/{driverId}") {
        fun createRoute(driverId: String) = "driver/$driverId"
    }
    data object Teams : Screen("teams")
    data object TeamDetail : Screen("team/{constructorId}") {
        fun createRoute(constructorId: String) = "team/$constructorId"
    }
    data object Calendar : Screen("calendar")
    data object RaceDetail : Screen("race/{season}/{round}") {
        fun createRoute(season: String, round: Int) = "race/$season/$round"
    }
    data object Standings : Screen("standings")
    data object WidgetStudio : Screen("widget_studio")
    data object Settings : Screen("settings")
}
