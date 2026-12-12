package com.gridline.app.ui.bottombar

import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.CalendarMonth
import androidx.compose.material.icons.filled.Home
import androidx.compose.material.icons.filled.Leaderboard
import androidx.compose.material.icons.filled.Person
import androidx.compose.material.icons.filled.Settings
import androidx.compose.material3.*
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.unit.dp
import androidx.navigation.NavHostController
import com.gridline.app.ui.navigation.Screen
import com.gridline.app.ui.theme.GridlineAccent
import com.gridline.app.ui.theme.GridlineBackgroundSecondary
import com.gridline.app.ui.theme.GridlineBorder
import com.gridline.app.ui.theme.GridlineTextPrimary
import com.gridline.app.ui.theme.GridlineTextSecondary

data class BottomNavItem(
    val screen: Screen,
    val icon: ImageVector,
    val label: String
)

val bottomNavItems = listOf(
    BottomNavItem(Screen.Home, Icons.Default.Home, "Home"),
    BottomNavItem(Screen.Drivers, Icons.Default.Person, "Drivers"),
    BottomNavItem(Screen.Calendar, Icons.Default.CalendarMonth, "Calendar"),
    BottomNavItem(Screen.Standings, Icons.Default.Leaderboard, "Standings"),
    BottomNavItem(Screen.Settings, Icons.Default.Settings, "Settings")
)

@Composable
fun BottomNavBar(
    navController: NavHostController,
    currentRoute: String?
) {
    NavigationBar(
        containerColor = GridlineBackgroundSecondary,
        contentColor = GridlineTextPrimary,
        tonalElevation = 0.dp,
        modifier = Modifier.height(64.dp)
    ) {
        bottomNavItems.forEach { item ->
            val selected = currentRoute == item.screen.route
            NavigationBarItem(
                selected = selected,
                onClick = {
                    if (currentRoute != item.screen.route) {
                        navController.navigate(item.screen.route) {
                            popUpTo(Screen.Home.route) { saveState = true }
                            launchSingleTop = true
                            restoreState = true
                        }
                    }
                },
                icon = {
                    Icon(
                        imageVector = item.icon,
                        contentDescription = item.label,
                        modifier = Modifier.size(20.dp)
                    )
                },
                label = {
                    Text(
                        text = item.label,
                        style = MaterialTheme.typography.labelSmall
                    )
                },
                colors = NavigationBarItemDefaults.colors(
                    selectedIconColor = GridlineAccent,
                    selectedTextColor = GridlineAccent,
                    unselectedIconColor = GridlineTextSecondary,
                    unselectedTextColor = GridlineTextSecondary,
                    indicatorColor = GridlineBackgroundSecondary
                )
            )
        }
    }
}
