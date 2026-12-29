import SwiftUI

@MainActor
struct ActiveWorkoutHostView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var container: AppDependencyContainer
    @StateObject private var viewModel = ActiveWorkoutViewModel(container: AppDependencyContainer.shared)
    @State private var showCompletionSummary = false

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.canvasObsidian.ignoresSafeArea()

                VStack(spacing: 0) {
                    LiveWatchTelemetryHeader(viewModel: viewModel)

                    if viewModel.phase == .complete {
                        completionPlaceholder
                    } else {
                        exerciseListSection
                        RestTimerFloatingBar(viewModel: viewModel, container: container)
                    }
                }

                VStack {
                    Spacer()
                    if viewModel.phase != .idle && viewModel.phase != .complete {
                        VStack(spacing: 10) {
                            Button {
                                viewModel.pause()
                            } label: {
                                Text(viewModel.isPaused ? "Resume" : "Pause")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(viewModel.isPaused ? Theme.voltLime : .white)
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 10)
                                    .background(viewModel.isPaused ? Theme.voltLime.opacity(0.15) : Theme.cardElevated)
                                    .clipShape(Capsule())
                                    .overlay(
                                        Capsule()
                                            .stroke(viewModel.isPaused ? Theme.voltLime : Theme.borderHairline, lineWidth: 1)
                                    )
                            }

                            HStack(spacing: 12) {
                                Button {
                                    viewModel.adjustRestTimer(by: -15)
                                } label: {
                                    Image(systemName: "minus.circle.fill")
                                        .font(.system(size: 24))
                                        .foregroundColor(viewModel.restTimerEndDate != nil ? Theme.textSecondary : Theme.textMuted)
                                }
                                .disabled(viewModel.restTimerEndDate == nil)

                                Text(viewModel.restTimerEndDate != nil ? FormattingExtensions.formattedTimerInterval(from: viewModel.startDate, to: viewModel.restTimerEndDate) : "—")
                                    .font(.system(size: 16, weight: .bold, design: .monospaced))
                                    .foregroundColor(viewModel.restTimerEndDate != nil ? Theme.voltLime : Theme.textSecondary)
                                    .monospacedMetricFont(size: 16, weight: .bold)

                                Button {
                                    viewModel.adjustRestTimer(by: 15)
                                } label: {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.system(size: 24))
                                        .foregroundColor(viewModel.restTimerEndDate != nil ? Theme.textSecondary : Theme.textMuted)
                                }
                                .disabled(viewModel.restTimerEndDate == nil)
                            }
                            .frame(maxWidth: .infinity)

                            Button {
                                Task {
                                    await viewModel.endWorkout()
                                    dismiss()
                                }
                            } label: {
                                HStack {
                                    Image(systemName: "checkmark.circle.fill")
                                    Text("End Workout")
                                }
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Theme.danger)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 10)
                                .background(Theme.danger.opacity(0.15).clipShape(Capsule()))
                                .overlay(
                                    Capsule()
                                        .stroke(Theme.danger.opacity(0.4), lineWidth: 1)
                                )
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 20)
                    }
                }
            }
            .navigationTitle(viewModel.workoutTitle.isEmpty ? "Workout" : viewModel.workoutTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .foregroundColor(Theme.textSecondary)
                    }
                }
                if viewModel.phase == .idle {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            Task {
                                _ = await viewModel.startWorkout(
                                    routine: nil,
                                    discipline: .strengthHypertrophy,
                                    title: "Quick Strength"
                                )
                            }
                        } label: {
                            Text("Start")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.black)
                        }
                    }
                }
            }
            .task {
                if viewModel.phase == .idle {
                    _ = await viewModel.startWorkout(
                        routine: nil,
                        discipline: .strengthHypertrophy,
                        title: "Quick Strength"
                    )
                }
                container.phoneConnectivityManager.activateSession()
            }
            .onChange(of: viewModel.phase) { newPhase in
                if newPhase == .complete {
                    showCompletionSummary = true
                }
            }
            .sheet(isPresented: $showCompletionSummary) {
                WorkoutCompletionSummarySheet(viewModel: viewModel, container: container)
            }
        }
    }

    private var exerciseListSection: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ActiveExerciseGuidanceCard(viewModel: viewModel)
                ForEach(viewModel.exerciseBlocks.indices, id: \.self) { index in
                    ExerciseSetLoggerCard(
                        block: viewModel.exerciseBlocks[index],
                        index: index,
                        isActive: index == viewModel.activeExerciseIndex,
                        viewModel: viewModel,
                        container: container
                    )
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 100)
        }
        .refreshable {
            do {
                _ = try await container.healthKitService.fetchMostRecentHeartRate()
            } catch {
                // Refresh action is best-effort; do not block the UI on transient HealthKit errors.
            }
        }
    }

    private var completionPlaceholder: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 64))
                .foregroundColor(Theme.success)
            Text("Workout Complete")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.white)
            Text("Tap below to review your session.")
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(Theme.textSecondary)
            Spacer()
        }
    }
}


