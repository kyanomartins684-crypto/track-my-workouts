import SwiftUI

@MainActor
struct RoutineBuilderSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var container: AppDependencyContainer
    @ObservedObject var workoutLibraryViewModel: WorkoutLibraryViewModel
    @StateObject private var activeWorkoutViewModel = ActiveWorkoutViewModel(container: AppDependencyContainer.shared)

    @State private var routineName = ""
    @State private var routineSubtitle = ""
    @State private var selectedDiscipline: WorkoutDiscipline = .strengthHypertrophy
    @State private var estimatedMinutes: Int = 50
    @State private var exercises: [ExerciseLogBlock] = []
    @State private var showExercisePicker = false
    @State private var editingIndex: Int?

    var body: some View {
        NavigationStack {
            Form {
                Section("Routine Details") {
                    TextField("Routine Name", text: $routineName)
                    TextField("Short subtitle", text: $routineSubtitle)
                    Picker("Discipline", selection: $selectedDiscipline) {
                        ForEach(WorkoutDiscipline.allCases) { discipline in
                            Label(discipline.displayName, systemImage: discipline.systemImageName)
                                .tag(discipline)
                        }
                    }
                    Stepper("Duration: \(estimatedMinutes) min", value: $estimatedMinutes, in: 10...180, step: 5)
                }

                Section {
                    ForEach(exercises.indices, id: \.self) { index in
                        ExerciseRow(
                            exercise: exercises[index],
                            container: container,
                            onDelete: {
                                exercises.remove(at: index)
                            },
                            onTap: {
                                editingIndex = index
                                showExercisePicker = true
                            }
                        )
                    }
                    .onDelete(perform: deleteExercises)

                    if isAddExerciseButtonVisible {
                        Button {
                            editingIndex = nil
                            showExercisePicker = true
                        } label: {
                            Label("Add Exercise", systemImage: "plus.circle.fill")
                        }
                    }
                } header: {
                    Text("Exercises")
                } footer: {
                    Text("Tap an exercise to edit sets, weight, and RPE targets.")
                }

                Section {
                    HStack {
                        Text("Tier Required")
                        Spacer()
                        TierRequirementBadge(tier: tierForPreview)
                    }
                }
            }
            .navigationTitle("New Routine")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        saveRoutine()
                    }
                    .disabled(routineName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || exercises.isEmpty)
                    .fontWeight(.semibold)
                }
            }
            .sheet(isPresented: $showExercisePicker) {
                ExercisePickerSheet(
                    selectedDiscipline: selectedDiscipline,
                    container: container,
                    onSelect: { exercise in
                        insertOrEditExercise(exercise)
                    }
                )
            }
            .task {
                if exercises.isEmpty {
                    exercises = starterExercises()
                }
            }
        }
    }

    private var isAddExerciseButtonVisible: Bool {
        exercises.count < 20
    }

    private var tierForPreview: SubscriptionTier {
        tierForDiscipline(selectedDiscipline)
    }

    private func tierForDiscipline(_ discipline: WorkoutDiscipline) -> SubscriptionTier {
        switch discipline {
        case .zone2Endurance, .mobilityRecovery:
            return .free
        case .strengthHypertrophy, .powerStrength, .thresholdCycling:
            return .pro
        case .hiitMetabolic:
            return .pro
        }
    }

    private func starterExercises() -> [ExerciseLogBlock] {
        [selectedDiscipline.exerciseLogBlock()]
    }

    private func insertOrEditExercise(_ exercise: ExerciseDefinition) {
        if let index = editingIndex, index < exercises.count {
            exercises[index].exercise = exercise
            exercises[index].sets = starterSets(for: exercise)
            editingIndex = nil
        } else {
            exercises.append(ExerciseLogBlock(
                id: UUID(),
                exercise: exercise,
                sets: starterSets(for: exercise),
                aiProgressionRecommendation: container.isFeatureUnlocked(.elite) ? container.progressiveOverloadEngine.directive(for: exercise, from: (try? container.persistenceController.fetchCompletedSessions(limit: 50)) ?? []) : nil,
                userNotes: ""
            ))
        }
        showExercisePicker = false
    }

    private func starterSets(for exercise: ExerciseDefinition) -> [WorkoutSetEntry] {
        [WorkoutSetEntry(
            id: UUID(),
            setNumber: 1,
            targetReps: exercise.minimumRepTarget,
            completedReps: 0,
            weightKg: 0,
            rpe: 0,
            isWarmup: false,
            isCompleted: false,
            completedAt: nil
        )]
    }

    private func deleteExercises(at offsets: IndexSet) {
        exercises.remove(atOffsets: offsets)
    }

    private func saveRoutine() {
        let routine = WorkoutRoutineTemplate(
            id: UUID(),
            name: routineName,
            subtitle: routineSubtitle.isEmpty ? "\(selectedDiscipline.displayName) Session" : routineSubtitle,
            discipline: selectedDiscipline,
            estimatedDurationMinutes: estimatedMinutes,
            exercises: exercises,
            requiredTier: tierForPreview,
            isSystemPreset: false
        )
        Task {
            _ = await workoutLibraryViewModel.saveRoutine(routine)
            dismiss()
        }
    }
}

extension WorkoutDiscipline {
    func exerciseLogBlock() -> ExerciseLogBlock {
        guard let exercise = DefaultExerciseCatalog.exercise(byID: UUID(uuidString: "00000000-0001-0000-0000-000000000001")!, tier: .free) else {
            return ExerciseLogBlock(id: UUID(), exercise: ExerciseDefinition(
                id: UUID(),
                name: "Free Exercise",
                primaryMuscle: .chest,
                secondaryMuscles: [],
                equipment: .bodyweight,
                defaultRestSeconds: 90,
                isCompound: true,
                minimumRepTarget: 8,
                maximumRepTarget: 12,
                coachingFormCue: "",
                requiredTier: .free
            ), sets: [WorkoutSetEntry(
                id: UUID(),
                setNumber: 1,
                targetReps: 8,
                completedReps: 0,
                weightKg: 0,
                rpe: 0,
                isWarmup: false,
                isCompleted: false,
                completedAt: nil
            )], aiProgressionRecommendation: nil, userNotes: "")
        }
        return ExerciseLogBlock(id: UUID(), exercise: exercise, sets: [WorkoutSetEntry(
            id: UUID(),
            setNumber: 1,
            targetReps: exercise.minimumRepTarget,
            completedReps: 0,
            weightKg: 0,
            rpe: 0,
            isWarmup: false,
            isCompleted: false,
            completedAt: nil
        )], aiProgressionRecommendation: nil, userNotes: "")
    }
}

struct ExerciseRow: View {
    let exercise: ExerciseLogBlock
    let container: AppDependencyContainer
    let onDelete: () -> Void
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(exercise.exercise.name)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                    Spacer()
                    Text("\(exercise.sets.count) sets")
                        .font(.system(size: 12, weight: .medium, design: .monospaced))
                        .foregroundColor(Theme.textSecondary)
                }
                HStack {
                    Text(exercise.exercise.primaryMuscle.displayName)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(Theme.textSecondary)
                    Spacer()
                    if let directive = exercise.aiProgressionRecommendation {
                        Text(directive.rationaleBadge)
                            .font(.system(size: 10, weight: .semibold, design: .monospaced))
                            .foregroundColor(Theme.voltLime)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Theme.voltLime.opacity(0.12).clipShape(Capsule()))
                    }
                }
            }
            .padding(.vertical, 4)
        }
        .swipeActions {
            Button(role: .destructive) {
                onDelete()
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}
