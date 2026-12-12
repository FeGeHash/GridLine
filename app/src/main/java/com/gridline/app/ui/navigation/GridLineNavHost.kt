package com.gridline.app.ui.navigation

import androidx.compose.runtime.Composable
import androidx.navigation.NavHostController
import androidx.navigation.NavType
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.navArgument
import com.gridline.app.ui.screens.calendar.CalendarScreen
import com.gridline.app.ui.screens.calendar.RaceDetailScreen
import com.gridline.app.ui.screens.drivers.DriverDetailScreen
import com.gridline.app.ui.screens.drivers.DriversScreen
import com.gridline.app.ui.screens.home.HomeScreen
import com.gridline.app.ui.screens.settings.SettingsScreen
import com.gridline.app.ui.screens.standings.StandingsScreen
import com.gridline.app.ui.screens.studio.WidgetStudioScreen
import com.gridline.app.ui.screens.teams.TeamDetailScreen
import com.gridline.app.ui.screens.teams.TeamsScreen

@Composable
fun GridLineNavHost(navController: NavHostController) {
    NavHost(
        navController = navController,
        startDestination = Screen.Home.route
    ) {
        composable(Screen.Home.route) {
            HomeScreen(
                onNavigateToDriver = { driverId ->
                    navController.navigate(Screen.DriverDetail.createRoute(driverId))
                },
                onNavigateToRace = { season, round ->
                    navController.navigate(Screen.RaceDetail.createRoute(season, round))
                },
                onNavigateToCalendar = {
                    navController.navigate(Screen.Calendar.route)
                },
                onNavigateToStandings = {
                    navController.navigate(Screen.Standings.route)
                }
            )
        }

        composable(Screen.Drivers.route) {
            DriversScreen(
                onDriverClick = { driverId ->
                    navController.navigate(Screen.DriverDetail.createRoute(driverId))
                },
                onNavigateToTeams = {
                    navController.navigate(Screen.Teams.route)
                }
            )
        }

        composable(
            Screen.DriverDetail.route,
            arguments = listOf(navArgument("driverId") { type = NavType.StringType })
        ) { backStackEntry ->
            val driverId = backStackEntry.arguments?.getString("driverId") ?: return@composable
            DriverDetailScreen(
                driverId = driverId,
                onBack = { navController.popBackStack() }
            )
        }

        composable(Screen.Teams.route) {
            TeamsScreen(
                onTeamClick = { constructorId ->
                    navController.navigate(Screen.TeamDetail.createRoute(constructorId))
                }
            )
        }

        composable(
            Screen.TeamDetail.route,
            arguments = listOf(navArgument("constructorId") { type = NavType.StringType })
        ) { backStackEntry ->
            val constructorId = backStackEntry.arguments?.getString("constructorId") ?: return@composable
            TeamDetailScreen(
                constructorId = constructorId,
                onBack = { navController.popBackStack() }
            )
        }

        composable(Screen.Calendar.route) {
            CalendarScreen(
                onRaceClick = { season, round ->
                    navController.navigate(Screen.RaceDetail.createRoute(season, round))
                }
            )
        }

        composable(
            Screen.RaceDetail.route,
            arguments = listOf(
                navArgument("season") { type = NavType.StringType },
                navArgument("round") { type = NavType.IntType }
            )
        ) { backStackEntry ->
            val season = backStackEntry.arguments?.getString("season") ?: return@composable
            val round = backStackEntry.arguments?.getInt("round") ?: return@composable
            RaceDetailScreen(
                season = season,
                round = round,
                onBack = { navController.popBackStack() }
            )
        }

        composable(Screen.Standings.route) {
            StandingsScreen()
        }

        composable(Screen.WidgetStudio.route) {
            WidgetStudioScreen(
                onBack = { navController.popBackStack() }
            )
        }

        composable(Screen.Settings.route) {
            SettingsScreen(
                onNavigateToWidgetStudio = {
                    navController.navigate(Screen.WidgetStudio.route)
                }
            )
        }
    }
}
