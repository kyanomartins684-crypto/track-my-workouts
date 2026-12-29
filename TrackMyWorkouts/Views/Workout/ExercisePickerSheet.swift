import SwiftUI

struct ExercisePickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    let selectedDiscipline: WorkoutDiscipline
    let container: AppDependencyContainer
    let onSelect: (ExerciseDefinition) -> Void

    @State private var searchText = ""
    @State private var selectedMuscle: MuscleGroup?
    @State private var selectedEquipment: EquipmentType?

    private var filteredExercises: [ExerciseDefinition] {
        let catalog = DefaultExerciseCatalog.allExercises(for: container.subscriptionTier())
        var result = catalog
        if let muscle = selectedMuscle {
            result = result.filter { $0.primaryMuscle == muscle }
        }
        if let equipment = selectedEquipment {
            result = result.filter { $0.equipment == equipment }
        }
        if !searchText.isEmpty {
            result = result.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
        return result
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                filtersSection
                Divider().background(Theme.borderHairline)
                exerciseList
            }
            .background(Theme.canvasObsidian)
            .navigationTitle("Add Exercise")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Search exercises")
        }
    }

    private var filtersSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterChip(title: "All", isSelected: selectedMuscle == nil && selectedEquipment == nil) {
                    selectedMuscle = nil
                    selectedEquipment = nil
                }
                ForEach(MuscleGroup.allCases) { muscle in
                    FilterChip(title: muscle.displayName, isSelected: selectedMuscle == muscle) {
                        selectedMuscle = (selectedMuscle == muscle) ? nil : muscle
                        selectedEquipment = nil
                    }
                }
                Divider().background(Theme.borderHairline).frame(height: 24)
                ForEach(EquipmentType.allCases) { equipment in
                    FilterChip(title: equipment.displayName, isSelected: selectedEquipment == equipment) {
                        selectedEquipment = (selectedEquipment == equipment) ? nil : equipment
                        selectedMuscle = nil
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
        }
        .background(Theme.cardElevated)
    }

    private var exerciseList: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                if filteredExercises.isEmpty {
                    VStack(spacing: 8) {
                        Image(systemName: "dumbbell.icon")
                            .font(.system(size: 32))
                            .foregroundColor(Theme.textMuted)
                        Text("No exercises match your filters")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Theme.textSecondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.top, 40)
                } else {
                    ForEach(filteredExercises) { exercise in
                        ExercisePickerRow(exercise: exercise, container: container) {
                            onSelect(exercise)
                            dismiss()
                        }
                        Divider().background(Theme.borderHairline).padding(.leading, 56)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
        }
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 12, weight: isSelected ? .semibold : .medium, design: .monospaced))
                .foregroundColor(isSelected ? .black : Theme.textSecondary)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(isSelected ? Theme.voltLime : Theme.cardSecondary)
                .clipShape(Capsule())
        }
    }
}

struct ExercisePickerRow: View {
    let exercise: ExerciseDefinition
    let container: AppDependencyContainer
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                Image(systemName: exercise.equipment.systemImageName)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(themeColor(for: exercise.equipment))
                    .frame(width: 28, height: 28)
                    .background(themeColor(for: exercise.equipment).opacity(0.12).clipShape(Circle()))

                VStack(alignment: .leading, spacing: 2) {
                    Text(exercise.name)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white)
                    HStack(spacing: 8) {
                        Label(exercise.primaryMuscle.displayName, systemImage: "figure.strengthtraining.traditional")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(Theme.textSecondary)
                        if !exercise.secondaryMuscles.isEmpty {
                            Text("+\(exercise.secondaryMuscles.map(\.displayName).joined(separator: ", "))")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(Theme.textMuted)
                        }
                    }
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(exercise.minimumRepTarget)-\(exercise.maximumRepTarget) reps")
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        .foregroundColor(Theme.voltLime)
                    Text(exercise.equipment.displayName)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(Theme.textSecondary)
                }
            }
            .padding(.vertical, 10)
            .opacity(exercise.requiredTier <= container.subscriptionTier() ? 1.0 : 0.55)
        }
        .buttonStyle(.plain)
    }

    private func themeColor(for equipment: EquipmentType) -> Color {
        switch equipment {
        case .barbell: return Theme.voltLime
        case .dumbbell: return Theme.electricCyan
        case .kettlebell: return Color(red: 0.98, green: 0.45, blue: 0.09)
        case .cableMachine: return Color(red: 0.64, green: 0.81, blue: 1.0)
        case .plateLoadedMachine: return Theme.success
        case .bodyweight: return Color(red: 0.84, green: 0.65, blue: 0.37)
        case .pullUpBar: return Theme.danger
        case .cardioErgometer: return Theme.electricCyan
        }
    }
}
