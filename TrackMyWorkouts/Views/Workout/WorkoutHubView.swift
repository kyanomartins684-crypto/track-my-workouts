import SwiftUI

@MainActor
struct WorkoutHubView: View {
    @EnvironmentObject var container: AppDependencyContainer
    @StateObject private var workoutLibraryViewModel = WorkoutLibraryViewModel(container: AppDependencyContainer.shared)
    @State private var showRoutineBuilder = false
    @State private var showExercisePicker = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    SessionGuidanceCard()

                    sectionHeader("Your Routines")

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                        ForEach(workoutLibraryViewModel.allRoutines(for: container.subscriptionTier())) { routine in
                            RoutineTile(routine: routine, container: container, workoutLibraryViewModel: workoutLibraryViewModel)
                        }
                    }
                    .padding(.horizontal, 16)

                    addRoutineButton
                }
                .padding(.vertical, 12)
            }
            .background(Theme.canvasObsidian.ignoresSafeArea())
            .navigationTitle("Workouts")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showRoutineBuilder = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Theme.voltLime)
                    }
                }
            }
            .refreshable {
                await workoutLibraryViewModel.refresh()
            }
            .task {
                await workoutLibraryViewModel.refresh()
            }
            .sheet(isPresented: $showRoutineBuilder) {
                RoutineBuilderSheet(workoutLibraryViewModel: workoutLibraryViewModel)
            }
        }
    }

    private func sectionHeader(_ title: String) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.top, 4)
    }

    private var addRoutineButton: some View {
        Button {
            showRoutineBuilder = true
        } label: {
            HStack {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(Theme.voltLime)
                Text("New Routine")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Theme.voltLime)
                Spacer()
            }
            .padding(16)
            .background(Theme.voltLime.opacity(0.08).clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous)))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Theme.voltLime.opacity(0.3), lineWidth: 1)
            )
        }
        .padding(.horizontal, 16)
    }
}

struct RoutineTile: View {
    let routine: WorkoutRoutineTemplate
    let container: AppDependencyContainer
    @ObservedObject var workoutLibraryViewModel: WorkoutLibraryViewModel
    @State private var isLaunching = false
    @State private var showDeleteConfirmation = false

    var body: some View {
        Button {
            launchRoutine()
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Image(systemName: routine.discipline.systemImageName)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(routineIconColor)
                        .frame(width: 28, height: 28)
                        .background(routineIconColor.opacity(0.12).clipShape(Circle()))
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
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(routineBackground)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Theme.borderHairline, lineWidth: 1)
            )
        }
        .disabled(routine.requiredTier > container.subscriptionTier() || isLaunching)
    }

    private var routineIconColor: Color {
        switch routine.discipline {
        case .strengthHypertrophy, .powerStrength:
            return Theme.voltLime
        case .hiitMetabolic:
            return Theme.danger
        case .zone2Endurance:
            return Theme.electricCyan
        case .thresholdCycling:
            return Color(red: 0.98, green: 0.45, blue: 0.09)
        case .mobilityRecovery:
            return Color(red: 0.64, green: 0.81, blue: 1.0)
        }
    }

    private var routineBackground: some View {
        Group {
            if routine.requiredTier > container.subscriptionTier() {
                Theme.cardSecondary.opacity(0.7)
            } else {
                Theme.cardElevated
            }
        }
    }

    private func launchRoutine() {
        guard routine.requiredTier <= container.subscriptionTier() else { return }
        isLaunching = true
        Task {
            _ = await container.activeWorkoutViewModel.startWorkout(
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
