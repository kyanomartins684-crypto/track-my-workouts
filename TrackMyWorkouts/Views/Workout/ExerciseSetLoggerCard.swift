import SwiftUI

struct ExerciseSetLoggerCard: View {
    let block: ExerciseLogBlock
    let index: Int
    let isActive: Bool
    @ObservedObject var viewModel: ActiveWorkoutViewModel
    let container: AppDependencyContainer
    @State private var localReps: Int
    @State private var localWeightKg: Double
    @State private var localRPE: Double
    @State private var isWarmup: Bool
    @State private var isExpanded = false

    init(block: ExerciseLogBlock, index: Int, isActive: Bool, viewModel: ActiveWorkoutViewModel, container: AppDependencyContainer) {
        self.block = block
        self.index = index
        self.isActive = isActive
        self.viewModel = viewModel
        self.container = container
        _localReps = State(initialValue: block.sets.first?.targetReps ?? block.exercise.minimumRepTarget)
        _localWeightKg = State(initialValue: block.sets.first?.weightKg ?? 0)
        _localRPE = State(initialValue: block.sets.first?.rpe ?? 7.5)
        _isWarmup = State(initialValue: block.sets.first?.isWarmup ?? false)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            exerciseHeader

            ForEach(block.sets.indices, id: \.self) { setIndex in
                SetRow(
                    set: block.sets[setIndex],
                    isActive: isActive && setIndex == viewModel.activeSetIndex,
                    isWarmup: isWarmup,
                    localReps: isWarmup ? block.exercise.minimumRepTarget : localReps,
                    localWeightKg: localWeightKg,
                    onRepsChange: { newValue in
                        if setIndex == viewModel.activeSetIndex {
                            localReps = newValue
                            viewModel.exerciseBlocks[index].sets[setIndex].targetReps = newValue
                        }
                    },
                    onWeightChange: { newValue in
                        if setIndex == viewModel.activeSetIndex {
                            localWeightKg = newValue
                            viewModel.exerciseBlocks[index].sets[setIndex].weightKg = newValue
                        }
                    }
                )
            }

            aiTargetRow

            if isActive {
                actionFooter
            }
        }
        .padding(14)
        .background(isActive ? Theme.cardElevated : Theme.cardSecondary)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(isActive ? Theme.voltLime.opacity(0.4) : Theme.borderHairline, lineWidth: isActive ? 1.5 : 1)
        )
        .opacity(block.exercise.requiredTier <= container.subscriptionTier() ? 1.0 : 0.55)
    }

    private var exerciseHeader: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text(block.exercise.name)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                Text(block.exercise.primaryMuscle.displayName)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(Theme.textSecondary)
                Text(block.exercise.coachingFormCue)
                    .font(.system(size: 11, weight: .regular))
                    .foregroundColor(Theme.textMuted)
                    .lineLimit(1)
            }
            Spacer()
            if isActive {
                Button {
                    isExpanded.toggle()
                } label: {
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Theme.voltLime)
                }
            }
            MuscleGroupPill(muscle: block.exercise.primaryMuscle)
        }
    }

    private var aiTargetRow: some View {
        Group {
            if let directive = block.aiProgressionRecommendation, container.isFeatureUnlocked(.elite) {
                HStack {
                    Image(systemName: "brain.head.profile")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Theme.voltLime)
                    Text("AI Target: \(container.preferredWeightUnit().format(directive.recommendedWeightKg)) × \(directive.recommendedReps)")
                        .font(.system(size: 12, weight: .semibold, design: .monospaced))
                        .foregroundColor(Theme.voltLime)
                    Spacer()
                    Button {
                        localWeightKg = directive.recommendedWeightKg
                        localReps = directive.recommendedReps
                        if viewModel.activeSetIndex < viewModel.exerciseBlocks[index].sets.count {
                            viewModel.exerciseBlocks[index].sets[viewModel.activeSetIndex].weightKg = directive.recommendedWeightKg
                            viewModel.exerciseBlocks[index].sets[viewModel.activeSetIndex].targetReps = directive.recommendedReps
                        }
                        container.hapticAndSoundCoach.playSelectionChange()
                    } label: {
                        Text("Apply")
                            .font(.system(size: 11, weight: .semibold, design: .monospaced))
                            .foregroundColor(.black)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Theme.voltLime)
                            .clipShape(Capsule())
                    }
                    Text(directive.rationaleBadge)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(Theme.textSecondary)
                        .lineLimit(1)
                }
                .padding(.vertical, 4)
                .padding(.horizontal, 8)
                .background(Theme.voltLime.opacity(0.08).clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous)))
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(Theme.voltLime.opacity(0.2), lineWidth: 1)
                )
            }
        }
    }

    private var actionFooter: some View {
        HStack(spacing: 12) {
            Button {
                isWarmup.toggle()
                if viewModel.activeSetIndex < viewModel.exerciseBlocks[index].sets.count {
                    viewModel.exerciseBlocks[index].sets[viewModel.activeSetIndex].isWarmup = isWarmup
                }
                container.hapticAndSoundCoach.playSelectionChange()
            } label: {
                HStack(spacing: 4) {
                    Text("W")
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                    Text("Warmup")
                        .font(.system(size: 11, weight: .medium))
                }
                .foregroundColor(isWarmup ? .black : Theme.textSecondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .background(isWarmup ? Theme.voltLime : Color.clear)
                .clipShape(Capsule())
            }

            Spacer()

            Button {
                logCurrentSet()
            } label: {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                    Text("Log Set ✓")
                        .font(.system(size: 14, weight: .semibold))
                }
                .foregroundColor(.black)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Theme.voltLime)
                .clipShape(Capsule())
            }
        }
    }

    private func logCurrentSet() {
        viewModel.completeCurrentSet(
            completedReps: localReps,
            weightKg: localWeightKg,
            rpe: localRPE
        )
    }
}

struct SetRow: View {
    let set: WorkoutSetEntry
    let isActive: Bool
    let isWarmup: Bool
    let localReps: Int
    let localWeightKg: Double
    let onRepsChange: (Int) -> Void
    let onWeightChange: (Double) -> Void

    var body: some View {
        HStack(spacing: 10) {
            Text("Set \(set.setNumber)")
                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                .foregroundColor(isActive ? Theme.voltLime : Theme.textMuted)
                .frame(width: 44, alignment: .leading)

            VStack(spacing: 2) {
                HStack(spacing: 4) {
                    MinusButton(value: -5, color: Theme.danger) {
                        onWeightChange(max(0, localWeightKg - 5))
                    }
                    Text(container.preferredWeightUnit().format(localWeightKg))
                        .font(.system(size: 14, weight: .semibold, design: .monospaced))
                        .foregroundColor(.white)
                        .frame(width: 52, alignment: .center)
                    PlusButton(value: 5, color: Theme.success) {
                        onWeightChange(localWeightKg + 5)
                    }
                }

                HStack(spacing: 4) {
                    MinusButton(value: -1, color: Theme.danger) {
                        onRepsChange(max(1, localReps - 1))
                    }
                    Text("\(localReps)")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(width: 32, alignment: .center)
                    PlusButton(value: 1, color: Theme.success) {
                        onRepsChange(localReps + 1)
                    }
                }
            }

            Spacer()

            RPEPicker(value: set.rpeResolved, onChange: { _ in })

            if set.isCompleted {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 22))
                    .foregroundColor(Theme.success)
            } else if isActive {
                Circle()
                    .fill(Theme.voltLime)
                    .frame(width: 10, height: 10)
            }
        }
        .padding(.vertical, 4)
        .opacity(isActive ? 1.0 : 0.7)
    }

    private var container: AppDependencyContainer { AppDependencyContainer.shared }

    private func formatWeight(_ kg: Double) -> String {
        container.preferredWeightUnit().format(kg)
    }
}

struct MinusButton: View {
    let value: Int
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "minus.circle.fill")
                .font(.system(size: 18))
                .foregroundColor(color)
        }
    }
}

struct PlusButton: View {
    let value: Int
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "plus.circle.fill")
                .font(.system(size: 18))
                .foregroundColor(color)
        }
    }
}

struct RPEPicker: View {
    let value: Double
    let onChange: (Double) -> Void

    private let values: [Double] = [6.0, 6.5, 7.0, 7.5, 8.0, 8.5, 9.0, 9.5, 10.0]

    var body: some View {
        Menu {
            ForEach(values, id: \.self) { v in
                Button {
                    onChange(v)
                } label: {
                    HStack {
                        Text("\(v, specifier: "%.1f")")
                            .font(.system(size: 13, weight: .medium))
                        if abs(v - value) < 0.01 {
                            Image(systemName: "checkmark")
                                .font(.system(size: 11, weight: .bold))
                        }
                    }
                }
            }
        } label: {
            Text("RPE \(value, specifier: "%.1f")")
                .font(.system(size: 12, weight: .semibold, design: .monospaced))
                .foregroundColor(value > 0 ? Theme.electricCyan : Theme.textSecondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .background(value > 0 ? Theme.electricCyan.opacity(0.12) : Color.clear)
                .clipShape(Capsule())
        }
    }
}

struct MuscleGroupPill: View {
    let muscle: MuscleGroup

    var body: some View {
        Text(muscle.displayName)
            .font(.system(size: 10, weight: .semibold, design: .monospaced))
            .foregroundColor(.white)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(muscleColor.opacity(0.2).clipShape(Capsule()))
    }

    private var muscleColor: Color {
        switch muscle {
        case .chest: return Color(red: 0.94, green: 0.27, blue: 0.27)
        case .upperBack: return Color(red: 0.64, green: 0.81, blue: 1.0)
        case .lats: return Color(red: 0.98, green: 0.45, blue: 0.09)
        case .shoulders: return Color(red: 0.22, green: 0.74, blue: 0.97)
        case .biceps: return Color(red: 0.84, green: 0.65, blue: 0.37)
        case .triceps: return Color(red: 0.96, green: 0.62, blue: 0.04)
        case .forearms: return Color(red: 0.78, green: 1.0, blue: 0.0)
        case .core: return Color(red: 0.64, green: 0.81, blue: 1.0)
        case .quadriceps: return Color(red: 0.06, green: 0.73, blue: 0.51)
        case .hamstrings: return Color(red: 0.22, green: 0.74, blue: 0.97)
        case .glutes: return Color(red: 0.96, green: 0.62, blue: 0.04)
        case .calves: return Color(red: 0.78, green: 1.0, blue: 0.0)
        case .cardiovascular: return Theme.danger
        }
    }
}
