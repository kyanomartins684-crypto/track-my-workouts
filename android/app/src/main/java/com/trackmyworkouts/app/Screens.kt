package com.trackmyworkouts.app

import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.ArrowBack
import androidx.compose.material.icons.filled.DateRange
import androidx.compose.material.icons.filled.Delete
import androidx.compose.material.icons.filled.Edit
import androidx.compose.material.icons.filled.Favorite
import androidx.compose.material.icons.filled.Place
import androidx.compose.material.icons.filled.PlayArrow
import androidx.compose.material.icons.filled.Star
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.FilterChip
import androidx.compose.material3.FilterChipDefaults
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale

private fun formatDate(ms: Long): String =
    SimpleDateFormat("EEE, d MMM yyyy", Locale.getDefault()).format(Date(ms))

private fun formatNumber(value: Double): String {
    return if (value == value.toLong().toDouble()) value.toLong().toString() else String.format(Locale.US, "%.1f", value)
}

@Composable
private fun PrimaryButton(text: String, onClick: () -> Unit, modifier: Modifier = Modifier, enabled: Boolean = true) {
    Button(
        onClick = onClick,
        modifier = modifier,
        enabled = enabled,
        shape = RoundedCornerShape(14.dp),
        colors = ButtonDefaults.buttonColors(
            containerColor = SignalRed,
            contentColor = Color.Black,
            disabledContainerColor = CardSecondary,
            disabledContentColor = TextMuted,
        ),
    ) {
        Text(text, fontSize = 15.sp, fontWeight = FontWeight.Bold, maxLines = 1)
    }
}

// MARK: - Onboarding

@Composable
fun OnboardingScreen(vm: MainViewModel) {
    var page by rememberSaveable { mutableIntStateOf(0) }
    val launcher = rememberLauncherForActivityResult(
        contract = HealthConnectManager.requestContract(),
    ) { _ ->
        vm.refreshHealth()
        vm.completeOnboarding()
    }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(Obsidian)
            .padding(horizontal = 20.dp, vertical = 24.dp),
        verticalArrangement = Arrangement.Center,
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            for (i in 0..1) {
                Box(
                    modifier = Modifier
                        .width(48.dp)
                        .height(4.dp)
                        .background(if (i <= page) SignalRed else CardSecondary, RoundedCornerShape(2.dp)),
                )
            }
        }
        Spacer(Modifier.height(28.dp))

        if (page == 0) {
            Icon(Icons.Filled.PlayArrow, contentDescription = null, tint = SignalRed, modifier = Modifier.size(64.dp))
            Spacer(Modifier.height(16.dp))
            Text("Track My Workouts", color = TextPrimary, fontSize = 24.sp, fontWeight = FontWeight.Bold, textAlign = TextAlign.Center)
            Spacer(Modifier.height(12.dp))
            Text(
                "Log your workouts and see your real health data on your phone. No accounts and no made-up numbers.",
                color = TextSecondary,
                fontSize = 15.sp,
                textAlign = TextAlign.Center,
                modifier = Modifier.padding(horizontal = 8.dp),
            )
            Spacer(Modifier.height(28.dp))
            PrimaryButton("Next", onClick = { page = 1 }, modifier = Modifier.fillMaxWidth())
        } else {
            Text("Health access", color = TextPrimary, fontSize = 24.sp, fontWeight = FontWeight.Bold, textAlign = TextAlign.Center)
            Spacer(Modifier.height(12.dp))
            Text(
                "Health Connect shares steps, heart rate, sleep and active energy with this app. The app reads them only to show your real data. Workouts are saved on this phone. You can log workouts without any permission.",
                color = TextSecondary,
                fontSize = 15.sp,
                textAlign = TextAlign.Center,
                modifier = Modifier.padding(horizontal = 8.dp),
            )
            Spacer(Modifier.height(24.dp))
            if (vm.healthAvailable) {
                PrimaryButton(
                    "Allow Health Connect",
                    onClick = { launcher.launch(HealthConnectManager.permissions) },
                    modifier = Modifier.fillMaxWidth(),
                )
                Spacer(Modifier.height(8.dp))
                TextButton(onClick = { vm.completeOnboarding() }) {
                    Text("Continue without health access", color = TextSecondary, fontSize = 14.sp)
                }
            } else {
                Text(
                    "Health Connect is not installed on this phone. You can continue and log workouts manually.",
                    color = TextSecondary,
                    fontSize = 13.sp,
                    textAlign = TextAlign.Center,
                )
                Spacer(Modifier.height(16.dp))
                PrimaryButton("Continue", onClick = { vm.completeOnboarding() }, modifier = Modifier.fillMaxWidth())
            }
        }
    }
}

// MARK: - Today

@Composable
fun TodayScreen(vm: MainViewModel, onAllowHealth: () -> Unit) {
    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(Obsidian)
            .verticalScroll(rememberScrollState())
            .padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp),
    ) {
        Column {
            Text("Today", color = TextPrimary, fontSize = 28.sp, fontWeight = FontWeight.Bold)
            Text(formatDate(System.currentTimeMillis()), color = TextSecondary, fontSize = 13.sp)
        }

        if (vm.healthLoading) {
            TmwCard {
                Text("Loading health data…", color = TextSecondary, fontSize = 13.sp)
            }
        } else if (!vm.healthGranted) {
            TmwCard {
                Text(
                    if (vm.healthAvailable) "Health Connect" else "Health Connect not found",
                    color = TextPrimary,
                    fontSize = 16.sp,
                    fontWeight = FontWeight.SemiBold,
                )
                Text(
                    vm.healthMessage ?: "Allow Health Connect to see steps, heart rate, sleep and active energy.",
                    color = TextSecondary,
                    fontSize = 13.sp,
                    modifier = Modifier.padding(top = 6.dp),
                )
                if (vm.healthAvailable) {
                    Spacer(Modifier.height(12.dp))
                    PrimaryButton("Allow Health Connect", onClick = onAllowHealth, modifier = Modifier.fillMaxWidth())
                }
            }
        } else {
            val s = vm.summary
            if (s == null) {
                EmptyStateCard("No health data yet", vm.healthMessage ?: "Add data in Health Connect or log a workout manually.")
            } else {
                ReadinessCard(summary = s)
                HealthStatsGrid(summary = s)
            }
        }

        TrainingLoadCard(vm.workouts)
    }
}

@Composable
private fun ReadinessCard(summary: HealthSummary) {
    val sleep = summary.sleepHours
    val hr = summary.heartRate
    TmwCard {
        Text("Readiness Score", color = TextSecondary, fontSize = 13.sp, fontWeight = FontWeight.SemiBold)
        if (sleep == null || hr == null) {
            Text(
                "Not enough data yet. Allow Health Connect so the app can read your sleep and heart rate.",
                color = TextSecondary,
                fontSize = 13.sp,
                modifier = Modifier.padding(top = 8.dp),
            )
        } else {
            val score = (50 + (sleep - 7.0) * 10.0 + (60 - hr) * 0.8).toInt().coerceIn(0, 100)
            Row(
                modifier = Modifier.fillMaxWidth().padding(top = 6.dp),
                verticalAlignment = Alignment.Bottom,
            ) {
                Text("$score", color = TextPrimary, fontSize = 40.sp, fontWeight = FontWeight.Bold)
                Text(
                    "  from your sleep and latest heart rate",
                    color = TextSecondary,
                    fontSize = 12.sp,
                    modifier = Modifier.padding(bottom = 8.dp),
                )
            }
        }
    }
}

@Composable
private fun HealthStatsGrid(summary: HealthSummary) {
    Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
        Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
            MetricTile(
                icon = Icons.Filled.DateRange,
                label = "Sleep",
                value = summary.sleepHours?.let { String.format(Locale.US, "%.1f h", it) } ?: "No data",
                modifier = Modifier.weight(1f),
            )
            MetricTile(
                icon = Icons.Filled.Favorite,
                label = "Heart rate",
                value = summary.heartRate?.let { "$it BPM" } ?: "No data",
                modifier = Modifier.weight(1f),
            )
        }
        Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
            MetricTile(
                icon = Icons.Filled.Place,
                label = "Steps today",
                value = summary.steps?.toString() ?: "No data",
                modifier = Modifier.weight(1f),
            )
            MetricTile(
                icon = Icons.Filled.Star,
                label = "Active energy",
                value = summary.activeKcal?.let { "${it.toInt()} kcal" } ?: "No data",
                modifier = Modifier.weight(1f),
            )
        }
    }
}

@Composable
private fun MetricTile(icon: ImageVector, label: String, value: String, modifier: Modifier = Modifier) {
    TmwCard(modifier = modifier) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Icon(icon, contentDescription = null, tint = Coral, modifier = Modifier.size(18.dp))
            Spacer(Modifier.width(8.dp))
            Text(label, color = TextSecondary, fontSize = 12.sp, maxLines = 1)
        }
        Text(
            value,
            color = TextPrimary,
            fontSize = 18.sp,
            fontWeight = FontWeight.Bold,
            maxLines = 1,
            modifier = Modifier.padding(top = 8.dp),
        )
    }
}

@Composable
private fun TrainingLoadCard(workouts: List<WorkoutEntity>) {
    val cal = Calendar.getInstance()
    cal.set(Calendar.HOUR_OF_DAY, 0)
    cal.set(Calendar.MINUTE, 0)
    cal.set(Calendar.SECOND, 0)
    cal.set(Calendar.MILLISECOND, 0)
    val startOfDay = cal.timeInMillis
    val weekStart = startOfDay - ((cal.get(Calendar.DAY_OF_WEEK) + 5) % 7) * 86_400_000L
    val thisWeek = workouts.filter { it.dateMs >= weekStart }
    val minutes = thisWeek.sumOf { it.durationMinutes }
    val volume = thisWeek.sumOf { it.totalVolumeKg }

    TmwCard {
        Text("Training Load", color = TextPrimary, fontSize = 15.sp, fontWeight = FontWeight.SemiBold)
        if (thisWeek.isEmpty()) {
            Text(
                "No workouts this week yet. Add a workout in the Workouts tab to see your weekly load.",
                color = TextSecondary,
                fontSize = 13.sp,
                modifier = Modifier.padding(top = 6.dp),
            )
        } else {
            Text(
                "${thisWeek.size} workouts • $minutes min • ${formatNumber(volume)} kg",
                color = TextPrimary,
                fontSize = 15.sp,
                fontWeight = FontWeight.SemiBold,
                modifier = Modifier.padding(top = 6.dp),
            )
            Text("This week from your saved workouts.", color = TextSecondary, fontSize = 12.sp, modifier = Modifier.padding(top = 4.dp))
        }
    }
}

// MARK: - Workouts

@Composable
fun WorkoutsScreen(vm: MainViewModel, onAdd: () -> Unit, onOpen: (Long) -> Unit) {
    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(Obsidian)
            .verticalScroll(rememberScrollState())
            .padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp),
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Text("Workouts", color = TextPrimary, fontSize = 28.sp, fontWeight = FontWeight.Bold, modifier = Modifier.weight(1f))
            PrimaryButton(text = "Add", onClick = onAdd)
        }

        if (vm.workouts.isEmpty()) {
            EmptyStateCard(
                title = "No workouts yet",
                message = "Tap Add to log a manual workout with sets, reps, weight and RPE. It stays on this phone.",
            )
        } else {
            for (w in vm.workouts) {
                WorkoutRowCard(workout = w, onClick = { onOpen(w.id) })
            }
        }
    }
}

@Composable
private fun WorkoutRowCard(workout: WorkoutEntity, onClick: () -> Unit) {
    TmwCard(modifier = Modifier.clickable(onClick = onClick)) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Icon(
                Icons.Filled.PlayArrow,
                contentDescription = null,
                tint = SignalRed,
                modifier = Modifier
                    .size(36.dp)
                    .background(CardSecondary, CircleShape)
                    .padding(8.dp),
            )
            Spacer(Modifier.width(12.dp))
            Column(modifier = Modifier.weight(1f)) {
                Text(workout.title, color = TextPrimary, fontSize = 15.sp, fontWeight = FontWeight.SemiBold, maxLines = 1)
                Text(
                    "${workout.discipline} • ${formatDate(workout.dateMs)}",
                    color = TextSecondary,
                    fontSize = 12.sp,
                    maxLines = 1,
                )
            }
            Spacer(Modifier.width(8.dp))
            Column(horizontalAlignment = Alignment.End) {
                Text("${workout.durationMinutes} min", color = TextPrimary, fontSize = 13.sp, fontWeight = FontWeight.SemiBold)
                Text("${workout.sets.size} sets", color = TextSecondary, fontSize = 12.sp)
            }
        }
    }
}

// MARK: - Workout Detail

@Composable
fun WorkoutDetailScreen(vm: MainViewModel, workoutId: Long, onBack: () -> Unit, onEdit: (WorkoutEntity) -> Unit) {
    val workout = vm.workouts.firstOrNull { it.id == workoutId }
    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(Obsidian)
            .verticalScroll(rememberScrollState())
            .padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp),
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            IconButton(onClick = onBack) { Icon(Icons.Filled.ArrowBack, contentDescription = "Back", tint = TextPrimary) }
            Text("Workout", color = TextPrimary, fontSize = 22.sp, fontWeight = FontWeight.Bold, modifier = Modifier.weight(1f))
            if (workout != null) {
                IconButton(onClick = { onEdit(workout) }) { Icon(Icons.Filled.Edit, contentDescription = "Edit", tint = TextPrimary) }
                IconButton(onClick = {
                    vm.deleteWorkout(workout)
                    onBack()
                }) { Icon(Icons.Filled.Delete, contentDescription = "Delete", tint = DangerRed) }
            }
        }

        if (workout == null) {
            EmptyStateCard("Workout not found", "Go back to the Workouts list.")
        } else {
            TmwCard {
                Text(workout.title, color = TextPrimary, fontSize = 18.sp, fontWeight = FontWeight.Bold)
                Text("${workout.discipline} • ${formatDate(workout.dateMs)}", color = TextSecondary, fontSize = 13.sp, modifier = Modifier.padding(top = 4.dp))
                Text("${workout.durationMinutes} minutes", color = TextSecondary, fontSize = 13.sp, modifier = Modifier.padding(top = 2.dp))
                if (workout.notes.isNotBlank()) {
                    Text(workout.notes, color = TextSecondary, fontSize = 13.sp, modifier = Modifier.padding(top = 8.dp))
                }
                HorizontalDivider(color = BorderHairline, modifier = Modifier.padding(vertical = 12.dp))
                Text(
                    "Total volume: ${formatNumber(workout.totalVolumeKg)} kg",
                    color = TextPrimary,
                    fontSize = 14.sp,
                    fontWeight = FontWeight.SemiBold,
                )
            }

            SectionTitle("Sets")
            val sets = workout.sets
            if (sets.isEmpty()) {
                EmptyStateCard("No sets recorded", "Tap the edit icon to add sets with reps, weight and RPE.")
            } else {
                sets.forEachIndexed { index, s ->
                    TmwCard {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Text("Set ${index + 1}", color = SignalRed, fontSize = 13.sp, fontWeight = FontWeight.Bold)
                            Spacer(Modifier.width(10.dp))
                            Text(s.exercise.ifBlank { "Exercise" }, color = TextPrimary, fontSize = 15.sp, fontWeight = FontWeight.SemiBold, modifier = Modifier.weight(1f))
                        }
                        Text(
                            "${s.reps} reps • ${formatNumber(s.weightKg)} kg • RPE ${formatNumber(s.rpe)}",
                            color = TextSecondary,
                            fontSize = 13.sp,
                            modifier = Modifier.padding(top = 6.dp),
                        )
                    }
                }
            }
        }
    }
}

// MARK: - Workout Editor

private data class SetForm(
    val exercise: String = "",
    val reps: String = "",
    val weight: String = "",
    val rpe: String = "",
)

@Composable
fun WorkoutEditorScreen(vm: MainViewModel, existing: WorkoutEntity?, onDone: () -> Unit) {
    val isEdit = existing != null && existing.id != 0L
    var title by remember { mutableStateOf(existing?.title ?: "") }
    var discipline by remember { mutableStateOf(existing?.discipline ?: DisciplineList.all.first()) }
    var duration by remember { mutableStateOf(existing?.durationMinutes?.toString() ?: "30") }
    var notes by remember { mutableStateOf(existing?.notes ?: "") }
    val setForms = remember {
        mutableStateListOf<SetForm>().apply {
            val initial = existing?.sets?.map {
                SetForm(
                    exercise = it.exercise,
                    reps = it.reps.toString(),
                    weight = formatNumber(it.weightKg),
                    rpe = formatNumber(it.rpe),
                )
            } ?: listOf(SetForm())
            addAll(initial)
        }
    }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(Obsidian)
            .verticalScroll(rememberScrollState())
            .padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp),
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            IconButton(onClick = onDone) { Icon(Icons.Filled.ArrowBack, contentDescription = "Back", tint = TextPrimary) }
            Text(if (isEdit) "Edit Workout" else "Add Workout", color = TextPrimary, fontSize = 22.sp, fontWeight = FontWeight.Bold)
        }

        TmwCard {
            Text("Workout", color = TextSecondary, fontSize = 13.sp, fontWeight = FontWeight.SemiBold)
            Spacer(Modifier.height(8.dp))
            OutlinedTextField(
                value = title,
                onValueChange = { title = it },
                label = { Text("Title") },
                singleLine = true,
                modifier = Modifier.fillMaxWidth(),
            )
            Spacer(Modifier.height(10.dp))
            Text("Discipline", color = TextSecondary, fontSize = 12.sp)
            Row(
                modifier = Modifier.horizontalScroll(rememberScrollState()).padding(top = 6.dp),
                horizontalArrangement = Arrangement.spacedBy(8.dp),
            ) {
                for (d in DisciplineList.all) {
                    FilterChip(
                        selected = discipline == d,
                        onClick = { discipline = d },
                        label = { Text(d, fontSize = 13.sp) },
                        colors = FilterChipDefaults.filterChipColors(
                            selectedContainerColor = SignalRed,
                            selectedLabelColor = Color.Black,
                        ),
                    )
                }
            }
            Spacer(Modifier.height(10.dp))
            OutlinedTextField(
                value = duration,
                onValueChange = { duration = it.filter { c -> c.isDigit() } },
                label = { Text("Duration (minutes)") },
                singleLine = true,
                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                modifier = Modifier.fillMaxWidth(),
            )
        }

        SmSectionHeader("Sets")
        setForms.forEachIndexed { index, form ->
            TmwCard {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Text("Set ${index + 1}", color = SignalRed, fontSize = 13.sp, fontWeight = FontWeight.Bold, modifier = Modifier.weight(1f))
                    if (setForms.size > 1) {
                        IconButton(onClick = { setForms.removeAt(index) }) {
                            Icon(Icons.Filled.Delete, contentDescription = "Remove set", tint = TextMuted)
                        }
                    }
                }
                OutlinedTextField(
                    value = form.exercise,
                    onValueChange = { setForms[index] = form.copy(exercise = it) },
                    label = { Text("Exercise") },
                    singleLine = true,
                    modifier = Modifier.fillMaxWidth(),
                )
                Spacer(Modifier.height(8.dp))
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    OutlinedTextField(
                        value = form.reps,
                        onValueChange = { v -> setForms[index] = form.copy(reps = v.filter { it.isDigit() }) },
                        label = { Text("Reps") },
                        singleLine = true,
                        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                        modifier = Modifier.weight(1f),
                    )
                    OutlinedTextField(
                        value = form.weight,
                        onValueChange = { v -> setForms[index] = form.copy(weight = v.filter { it.isDigit() || it == '.' }) },
                        label = { Text("Weight kg") },
                        singleLine = true,
                        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal),
                        modifier = Modifier.weight(1f),
                    )
                    OutlinedTextField(
                        value = form.rpe,
                        onValueChange = { v -> setForms[index] = form.copy(rpe = v.filter { it.isDigit() || it == '.' }) },
                        label = { Text("RPE") },
                        singleLine = true,
                        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal),
                        modifier = Modifier.weight(1f),
                    )
                }
            }
        }

        OutlinedButton(
            onClick = { setForms.add(SetForm()) },
            modifier = Modifier.fillMaxWidth(),
            shape = RoundedCornerShape(14.dp),
        ) {
            Icon(Icons.Filled.Add, contentDescription = null, tint = TextPrimary)
            Spacer(Modifier.width(8.dp))
            Text("Add Set", color = TextPrimary, fontSize = 14.sp, fontWeight = FontWeight.SemiBold)
        }

        TmwCard {
            Text("Notes", color = TextSecondary, fontSize = 13.sp, fontWeight = FontWeight.SemiBold)
            Spacer(Modifier.height(8.dp))
            OutlinedTextField(
                value = notes,
                onValueChange = { notes = it },
                label = { Text("Optional notes") },
                modifier = Modifier.fillMaxWidth(),
            )
        }

        val canSave = title.isNotBlank()
        PrimaryButton(
            text = "Save Workout",
            onClick = {
                val sets = setForms.map {
                    WorkoutSet(
                        exercise = it.exercise.ifBlank { "Exercise" },
                        reps = it.reps.toIntOrNull() ?: 0,
                        weightKg = it.weight.toDoubleOrNull() ?: 0.0,
                        rpe = it.rpe.toDoubleOrNull() ?: 0.0,
                    )
                }
                val entity = WorkoutEntity(
                    id = existing?.id ?: 0L,
                    title = title.trim(),
                    discipline = discipline,
                    dateMs = existing?.dateMs ?: System.currentTimeMillis(),
                    durationMinutes = duration.toIntOrNull() ?: 0,
                    setsData = encodeSets(sets),
                    notes = notes.trim(),
                )
                vm.saveWorkout(entity)
                onDone()
            },
            modifier = Modifier.fillMaxWidth(),
            enabled = canSave,
        )
        Spacer(Modifier.height(8.dp))
    }
}

@Composable
private fun SmSectionHeader(text: String) {
    Text(text, color = TextPrimary, fontSize = 15.sp, fontWeight = FontWeight.SemiBold)
}

// MARK: - Recovery

@Composable
fun RecoveryScreen(vm: MainViewModel) {
    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(Obsidian)
            .verticalScroll(rememberScrollState())
            .padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp),
    ) {
        Text("Recovery", color = TextPrimary, fontSize = 28.sp, fontWeight = FontWeight.Bold)

        val workouts = vm.workouts
        if (workouts.isEmpty()) {
            EmptyStateCard(
                title = "No workouts yet",
                message = "Add a workout in the Workouts tab to see training load and recovery.",
            )
        } else {
            val now = System.currentTimeMillis()
            val last = workouts.maxByOrNull { it.dateMs }!!
            val daysSince = ((now - last.dateMs).coerceAtLeast(0L) / 86_400_000L).toInt()
            val weekStart = startOfWeekMs(now)
            val thisWeek = workouts.filter { it.dateMs >= weekStart }
            val minutes = thisWeek.sumOf { it.durationMinutes }
            val volume = thisWeek.sumOf { it.totalVolumeKg }

            TmwCard {
                Text("Last workout", color = TextSecondary, fontSize = 13.sp, fontWeight = FontWeight.SemiBold)
                Text(last.title, color = TextPrimary, fontSize = 17.sp, fontWeight = FontWeight.Bold, modifier = Modifier.padding(top = 6.dp))
                Text(
                    if (daysSince == 0) "Today" else if (daysSince == 1) "1 day ago" else "$daysSince days ago",
                    color = TextPrimary,
                    fontSize = 15.sp,
                    fontWeight = FontWeight.SemiBold,
                    modifier = Modifier.padding(top = 2.dp),
                )
                Text(
                    if (daysSince >= 2) "You have had at least one rest day. Good time to train."
                    else "You trained today or yesterday. Watch your sleep and heart rate.",
                    color = TextSecondary,
                    fontSize = 13.sp,
                    modifier = Modifier.padding(top = 6.dp),
                )
            }

            TmwCard {
                Text("This week", color = TextSecondary, fontSize = 13.sp, fontWeight = FontWeight.SemiBold)
                Text(
                    "${thisWeek.size} workouts • $minutes min • ${formatNumber(volume)} kg",
                    color = TextPrimary,
                    fontSize = 15.sp,
                    fontWeight = FontWeight.SemiBold,
                    modifier = Modifier.padding(top = 6.dp),
                )
            }

            SevenDayLoadCard(workouts)

            if (vm.healthGranted && vm.summary != null) {
                val s = vm.summary
                TmwCard {
                    Text("Sleep & heart rate", color = TextSecondary, fontSize = 13.sp, fontWeight = FontWeight.SemiBold)
                    Text(
                        "Sleep: ${s?.sleepHours?.let { String.format(Locale.US, "%.1f h", it) } ?: "No data"}",
                        color = TextPrimary,
                        fontSize = 14.sp,
                        modifier = Modifier.padding(top = 6.dp),
                    )
                    Text(
                        "Heart rate: ${s?.heartRate?.let { "$it BPM" } ?: "No data"}",
                        color = TextPrimary,
                        fontSize = 14.sp,
                        modifier = Modifier.padding(top = 2.dp),
                    )
                }
            }
        }
    }
}

private fun startOfWeekMs(now: Long): Long {
    val cal = Calendar.getInstance()
    cal.timeInMillis = now
    cal.set(Calendar.HOUR_OF_DAY, 0)
    cal.set(Calendar.MINUTE, 0)
    cal.set(Calendar.SECOND, 0)
    cal.set(Calendar.MILLISECOND, 0)
    val startOfDay = cal.timeInMillis
    return startOfDay - ((cal.get(Calendar.DAY_OF_WEEK) + 5) % 7) * 86_400_000L
}

@Composable
private fun SevenDayLoadCard(workouts: List<WorkoutEntity>) {
    val now = System.currentTimeMillis()
    val cal = Calendar.getInstance()
    cal.timeInMillis = now
    cal.set(Calendar.HOUR_OF_DAY, 0)
    cal.set(Calendar.MINUTE, 0)
    cal.set(Calendar.SECOND, 0)
    cal.set(Calendar.MILLISECOND, 0)
    val todayStart = cal.timeInMillis

    val dayLabels = listOf("Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun")
    val minutesByDay = IntArray(7)
    for (i in 0..6) {
        val dayStart = todayStart - (6 - i) * 86_400_000L
        val dayEnd = dayStart + 86_400_000L
        minutesByDay[i] = workouts.filter { it.dateMs >= dayStart && it.dateMs < dayEnd }.sumOf { it.durationMinutes }
    }
    val maxMinutes = maxOf(minutesByDay.maxOrNull() ?: 0, 1)
    val dayOfWeekIndex = listOf(Calendar.MONDAY, Calendar.TUESDAY, Calendar.WEDNESDAY, Calendar.THURSDAY, Calendar.FRIDAY, Calendar.SATURDAY, Calendar.SUNDAY)
    val c2 = Calendar.getInstance()
    val labelForDay = { offset: Int ->
        c2.timeInMillis = todayStart - (6 - offset) * 86_400_000L
        dayLabels[dayOfWeekIndex.indexOf(c2.get(Calendar.DAY_OF_WEEK)).coerceAtLeast(0)]
    }

    TmwCard {
        Text("Last 7 days (minutes)", color = TextSecondary, fontSize = 13.sp, fontWeight = FontWeight.SemiBold)
        Spacer(Modifier.height(10.dp))
        Row(
            modifier = Modifier.fillMaxWidth().height(96.dp),
            verticalAlignment = Alignment.Bottom,
            horizontalArrangement = Arrangement.spacedBy(8.dp),
        ) {
            for (i in 0..6) {
                val fraction = minutesByDay[i].toFloat() / maxMinutes.toFloat()
                Column(
                    modifier = Modifier.weight(1f),
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.Bottom,
                ) {
                    Box(
                        modifier = Modifier
                            .fillMaxWidth()
                            .height(((6 + 60 * fraction).dp))
                            .background(if (minutesByDay[i] > 0) SignalRed else CardSecondary, RoundedCornerShape(4.dp)),
                    )
                    Spacer(Modifier.height(4.dp))
                    Text(labelForDay(i), color = TextMuted, fontSize = 10.sp, maxLines = 1)
                }
            }
        }
    }
}

// MARK: - Membership

@Composable
fun MembershipScreen() {
    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(Obsidian)
            .verticalScroll(rememberScrollState())
            .padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp),
    ) {
        Text("Membership", color = TextPrimary, fontSize = 28.sp, fontWeight = FontWeight.Bold)

        TmwCard {
            Text("Current plan", color = TextSecondary, fontSize = 13.sp, fontWeight = FontWeight.SemiBold)
            Text("Free", color = TextPrimary, fontSize = 18.sp, fontWeight = FontWeight.Bold, modifier = Modifier.padding(top = 4.dp))
        }

        TmwCard {
            Text("Purchases come later", color = TextPrimary, fontSize = 15.sp, fontWeight = FontWeight.SemiBold)
            Text(
                "Paid plans are not available on Android yet. They will come in a later version. You can keep using the free features now.",
                color = TextSecondary,
                fontSize = 13.sp,
                modifier = Modifier.padding(top = 6.dp),
            )
        }

        PlanCard(
            name = "Free",
            features = listOf(
                "Health Connect sync",
                "Manual set logging",
                "7-day history",
                "Heart rate zones",
                "Basic readiness stats",
            ),
            isCurrent = true,
        )
        PlanCard(
            name = "Pro",
            features = listOf(
                "Unlimited routines",
                "Full exercise library",
                "Live Activities",
                "Daily readiness score",
                "Haptic zone alerts",
                "Cloud sync",
                "Charts and analytics",
            ),
        )
        PlanCard(
            name = "Elite + AI Coach",
            features = listOf(
                "AI progressive overload",
                "Autoregulated deloads",
                "Muscle recovery heatmap",
                "Periodized mesocycles",
                "CSV/JSON data export",
            ),
        )
        PlanCard(
            name = "Lifetime Founder",
            features = listOf(
                "Everything in Elite + AI Coach",
                "One-time purchase",
            ),
        )
    }
}

@Composable
private fun PlanCard(name: String, features: List<String>, isCurrent: Boolean = false) {
    TmwCard {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Text(name, color = TextPrimary, fontSize = 16.sp, fontWeight = FontWeight.Bold, modifier = Modifier.weight(1f))
            if (isCurrent) {
                Text(
                    "CURRENT",
                    color = Color.Black,
                    fontSize = 10.sp,
                    fontWeight = FontWeight.Bold,
                    modifier = Modifier
                        .background(SignalRed, RoundedCornerShape(50))
                        .padding(horizontal = 8.dp, vertical = 3.dp),
                )
            }
        }
        Spacer(Modifier.height(8.dp))
        for (f in features) {
            Row(verticalAlignment = Alignment.CenterVertically, modifier = Modifier.padding(vertical = 2.dp)) {
                Text("•", color = Coral, fontSize = 14.sp)
                Spacer(Modifier.width(8.dp))
                Text(f, color = TextSecondary, fontSize = 13.sp)
            }
        }
        if (!isCurrent) {
            Spacer(Modifier.height(12.dp))
            Text(
                "Coming later",
                color = TextMuted,
                fontSize = 13.sp,
                fontWeight = FontWeight.SemiBold,
                modifier = Modifier
                    .fillMaxWidth()
                    .background(CardSecondary, RoundedCornerShape(12.dp))
                    .padding(vertical = 10.dp),
                textAlign = TextAlign.Center,
            )
        }
    }
}
