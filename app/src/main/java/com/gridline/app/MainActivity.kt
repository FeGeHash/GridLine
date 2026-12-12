package com.gridline.app

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.Scaffold
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.lifecycle.lifecycleScope
import androidx.navigation.compose.currentBackStackEntryAsState
import androidx.navigation.compose.rememberNavController
import com.gridline.app.ui.bottombar.BottomNavBar
import com.gridline.app.ui.navigation.GridLineNavHost
import com.gridline.app.ui.navigation.Screen
import com.gridline.app.ui.theme.AppTheme
import com.gridline.app.ui.theme.GridLineTheme
import com.gridline.app.ui.theme.LocalAppTheme
import kotlinx.coroutines.launch

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()

        setContent {
            val preferences = (application as GridLineApplication).appModule.preferences
            val theme by preferences.appTheme.collectAsState(initial = AppTheme.CARBON)

            GridLineTheme(theme = theme) {
                val navController = rememberNavController()
                val navBackStackEntry by navController.currentBackStackEntryAsState()
                val currentRoute = navBackStackEntry?.destination?.route

                // Show bottom nav on main screens only
                val bottomNavItems = listOf(
                    Screen.Home,
                    Screen.Drivers,
                    Screen.Calendar,
                    Screen.Standings,
                    Screen.Settings
                )
                val showBottomBar = currentRoute in bottomNavItems.map { it.route }

                Scaffold(
                    modifier = Modifier.fillMaxSize(),
                    bottomBar = {
                        if (showBottomBar) {
                            BottomNavBar(
                                navController = navController,
                                currentRoute = currentRoute
                            )
                        }
                    }
                ) { innerPadding ->
                    Box(modifier = Modifier.padding(innerPadding)) {
                        GridLineNavHost(navController = navController)
                    }
                }
            }
        }
    }
}
