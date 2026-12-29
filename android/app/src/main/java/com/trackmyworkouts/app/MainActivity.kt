package com.trackmyworkouts.app

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.compose.setContent
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Home
import androidx.compose.material.icons.filled.List
import androidx.compose.material.icons.filled.Person
import androidx.compose.material.icons.filled.Star
import androidx.compose.material3.Icon
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.NavigationBarItemDefaults
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.viewmodel.compose.viewModel

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent {
            TmwTheme {
                AppRoot()
            }
        }
    }
}

sealed class Route {
    data object Tabs : Route()
    data class Detail(val id: Long) : Route()
    data class Editor(val existing: WorkoutEntity?) : Route()
}

@Composable
fun AppRoot(vm: MainViewModel = viewModel()) {
    if (!vm.onboarded) {
        OnboardingScreen(vm)
        return
    }

    var route by remember { mutableStateOf<Route>(Route.Tabs) }
    var tab by rememberSaveable { mutableIntStateOf(0) }

    val permissionLauncher = rememberLauncherForActivityResult(
        contract = HealthConnectManager.requestContract(),
    ) { _ ->
        vm.refreshHealth()
    }

    Box(modifier = Modifier.fillMaxSize().background(Obsidian)) {
        when (val r = route) {
            is Route.Tabs -> {
                Scaffold(
                    containerColor = Obsidian,
                    bottomBar = {
                        TmwBottomBar(selected = tab, onSelect = { tab = it })
                    },
                ) { inner ->
                    Box(modifier = Modifier.fillMaxSize().padding(inner)) {
                        when (tab) {
                            0 -> TodayScreen(
                                vm = vm,
                                onAllowHealth = { permissionLauncher.launch(HealthConnectManager.permissions) },
                            )
                            1 -> WorkoutsScreen(
                                vm = vm,
                                onAdd = { route = Route.Editor(null) },
                                onOpen = { route = Route.Detail(it) },
                            )
                            2 -> RecoveryScreen(vm = vm)
                            else -> MembershipScreen()
                        }
                    }
                }
            }
            is Route.Detail -> WorkoutDetailScreen(
                vm = vm,
                workoutId = r.id,
                onBack = { route = Route.Tabs; tab = 1 },
                onEdit = { w -> route = Route.Editor(w) },
            )
            is Route.Editor -> WorkoutEditorScreen(
                vm = vm,
                existing = r.existing,
                onDone = { route = Route.Tabs; tab = 1 },
            )
        }
    }
}

private data class TabItem(val label: String, val icon: ImageVector)

@Composable
private fun TmwBottomBar(selected: Int, onSelect: (Int) -> Unit) {
    val items = listOf(
        TabItem("Today", Icons.Filled.Home),
        TabItem("Workouts", Icons.Filled.Star),
        TabItem("Recovery", Icons.Filled.List),
        TabItem("Membership", Icons.Filled.Person),
    )
    NavigationBar(containerColor = CardElevated, tonalElevation = 0.dp) {
        items.forEachIndexed { index, item ->
            NavigationBarItem(
                selected = selected == index,
                onClick = { onSelect(index) },
                icon = { Icon(item.icon, contentDescription = item.label) },
                label = {
                    Text(
                        text = item.label,
                        fontSize = 10.sp,
                        fontWeight = if (selected == index) FontWeight.SemiBold else FontWeight.Normal,
                        maxLines = 1,
                    )
                },
                alwaysShowLabel = true,
                colors = NavigationBarItemDefaults.colors(
                    selectedIconColor = SignalRed,
                    selectedTextColor = SignalRed,
                    unselectedIconColor = TextMuted,
                    unselectedTextColor = TextMuted,
                    indicatorColor = CardSecondary,
                ),
            )
        }
    }
}
