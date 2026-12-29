import SwiftUI

struct QuickStartRoutineCarousel: View {
    let routines: [WorkoutRoutineTemplate]
    @StateObject private var container = AppDependencyContainer.shared
    @StateObject private var activeWorkoutViewModel = ActiveWorkoutViewModel(container: AppDependencyContainer.shared)
    @State private var isLaunching = false

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 14) {
                ForEach(routines) { routine in
                    QuickStartCard(routine: routine, isLaunching: $isLaunching, container: container, activeWorkoutViewModel: activeWorkoutViewModel)
                }
            }
            .padding(.horizontal, 4)
        }
    }
}

struct QuickStartCard: View {
    let routine: WorkoutRoutineTemplate
    @Binding var isLaunching: Bool
    let container: AppDependencyContainer
    @ObservedObject var activeWorkoutViewModel: ActiveWorkoutViewModel

    var body: some View {
        Button {
            launchRoutine()
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 8) {
                    Image(systemName: routine.discipline.systemImageName)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Theme.voltLime)
                        .frame(width: 28, height: 28)
                        .background(Theme.voltLime.opacity(0.12).clipShape(Circle()))
                    VStack(alignment: .leading, spacing: 0) {
                        Text(routine.name)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.white)
                            .lineLimit(1)
                        Text(routine.subtitle)
                            .font(.system(size: 11, weight: .regular))
                            .foregroundColor(Theme.textSecondary)
                            .lineLimit(2)
                    }
                    Spacer()
                }

                HStack(spacing: 12) {
                    Label("\(routine.estimatedDurationMinutes) min", systemImage: "clock")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(Theme.textSecondary)
                    Label("\(routine.exercises.count) exercises", systemImage: "figure.strengthtraining.traditional")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(Theme.textSecondary)
                    Spacer()
                    TierRequirementBadge(tier: routine.requiredTier)
                }
            }
            .padding(14)
            .frame(width: 200)
            .background(routineBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Theme.borderHairline, lineWidth: 1)
            )
        }
        .disabled(isLaunching || routine.requiredTier > container.subscriptionTier())
    }

    private var routineBackground: some View {
        Group {
            if routine.requiredTier > container.subscriptionTier() {
                Theme.cardSecondary
            } else {
                Theme.cardElevated
            }
        }
    }

    private func launchRoutine() {
        guard routine.requiredTier <= container.subscriptionTier() else { return }
        isLaunching = true
        Task {
            _ = await activeWorkoutViewModel.startWorkout(
                routine: routine,
                discipline: routine.discipline,
                title: routine.name
            )
            await MainActor.run {
                isLaunching = false
            }
        }
    }
}

struct TierRequirementBadge: View {
    let tier: SubscriptionTier

    var body: some View {
        Text(tier.shortName)
            .font(.system(size: 9, weight: .bold, design: .monospaced))
            .foregroundColor(tier == .free ? .white : tierColor)
            .padding(.horizontal, 5)
            .padding(.vertical, 2)
            .background(tierBackgroundColor)
            .clipShape(Capsule())
    }

    private var tierColor: Color {
        switch tier {
        case .free: return .white
        case .pro: return Theme.electricCyan
        case .elite: return Theme.voltLime
        }
    }

    private var tierBackgroundColor: Color {
        switch tier {
        case .free: return Theme.textMuted.opacity(0.2)
        case .pro: return Theme.electricCyan.opacity(0.15)
        case .elite: return Theme.voltLime.opacity(0.15)
        }
    }
}
