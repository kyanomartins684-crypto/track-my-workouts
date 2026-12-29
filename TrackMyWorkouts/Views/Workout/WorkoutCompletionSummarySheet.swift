import Charts
import SwiftUI

struct WorkoutCompletionSummarySheet: View {
    @ObservedObject var viewModel: ActiveWorkoutViewModel
    let container: AppDependencyContainer
    @Environment(\.dismiss) private var dismiss
    @State private var showShareSheet = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    headerSection
                    statsGrid
                    zoneDistributionChart
                    prSection
                    actionsSection
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .background(Theme.canvasObsidian.ignoresSafeArea())
            .navigationTitle("Workout Complete")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }

    private var headerSection: some View {
        VStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 56))
                .foregroundColor(Theme.success)
            Text("Great session.")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            Text(viewModel.workoutTitle)
                .font(.system(size: 13, weight: .regular))
                .foregroundColor(Theme.textSecondary)
        }
        .padding(.top, 8)
    }

    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            SummaryStatCard(
                icon: "clock.fill",
                label: "Duration",
                value: FormattingExtensions.formattedDuration(seconds: viewModel.elapsedSeconds),
                color: Theme.electricCyan
            )
            SummaryStatCard(
                icon: "heart.fill",
                label: "Avg HR",
                value: FormattingExtensions.formattedHeartRate(viewModel.averageBPM),
                color: Theme.voltLime
            )
            SummaryStatCard(
                icon: "waveform.path.ecg",
                label: "Peak HR",
                value: FormattingExtensions.formattedHeartRate(viewModel.peakBPM),
                color: Theme.danger
            )
            SummaryStatCard(
                icon: "flame.fill",
                label: "Active Kcal",
                value: FormattingExtensions.formattedActiveCalories(viewModel.activeKcal),
                color: Theme.danger
            )
            SummaryStatCard(
                icon: "scalemass.fill",
                label: "Total Volume",
                value: container.preferredWeightUnit().format(viewModel.totalVolumeKg),
                color: Theme.success
            )
            SummaryStatCard(
                icon: "chart.bar.fill",
                label: "TRIMP",
                value: FormattingExtensions.formattedTRIMP(viewModel.elapsedSeconds > 0 && viewModel.averageBPM > 0 ? (HeartRateZoneCalculator.calculateSessionTRIMP(
                    durationMinutes: viewModel.elapsedSeconds / 60.0,
                    averageHR: viewModel.averageBPM,
                    maxHR: container.maxHeartRate(),
                    restingHR: container.restingHeartRate() ?? 60
                )) : 0),
                color: Theme.electricCyan
            )
        }
    }

    private var zoneDistributionChart: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Heart Rate Zone Distribution")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(Theme.textSecondary)
            if viewModel.zoneDurations.isEmpty {
                Text("No zone data recorded")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Theme.textMuted)
                    .frame(maxWidth: .infinity, minHeight: 120)
                    .frame(height: 120)
            } else {
                Chart {
                    ForEach(1...5, id: \.self) { zone in
                        BarMark(
                            x: .value("Zone", zone),
                            y: .value("Seconds", viewModel.zoneDurations[zone] ?? 0)
                        )
                        .foregroundStyle((HeartRateZone(rawValue: zone) ?? .zone1).color.swiftUI.gradient)
                        .cornerRadius(4)
                    }
                }
                .chartXAxis {
                    AxisMarks { value in
                        AxisValueLabel()
                    }
                }
                .chartYAxis { AxisMarks() }
                .frame(height: 120)
            }
        }
        .telemetryCardStyle()
    }

    private var prSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Estimated 1RM Personal Records")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(Theme.textSecondary)
            if viewModel.newEstimated1RMs.isEmpty {
                Text("No new estimated PRs this session")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Theme.textMuted)
                    .frame(maxWidth: .infinity, minHeight: 40)
            } else {
                ForEach(viewModel.newEstimated1RMs.keys.sorted(by: { $0.uuidString < $1.uuidString }), id: \.self) { exerciseID in
                    if let pr = viewModel.newEstimated1RMs[exerciseID] {
                        HStack {
                            Text(DefaultExerciseCatalog.exercise(byID: exerciseID, tier: container.subscriptionTier())?.name ?? "Exercise")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(.white)
                            Spacer()
                            Text(container.preferredWeightUnit().format(pr))
                                .font(.system(size: 14, weight: .bold, design: .monospaced))
                                .foregroundColor(.white)
                        }
                    }
                }
            }
        }
        .telemetryCardStyle()
    }

    private var actionsSection: some View {
        VStack(spacing: 12) {
            Button {
                Task {
                    await saveAndSync()
                }
            } label: {
                HStack {
                    Image(systemName: "heart.text.square.fill")
                    Text("Save & Sync to Apple Health")
                        .font(.system(size: 15, weight: .semibold))
                    Spacer()
                    Image(systemName: "chevron.right")
                }
                .foregroundColor(.black)
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
                .background(Theme.voltLime)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }

            Button {
                showShareSheet = true
            } label: {
                HStack {
                    Image(systemName: "square.and.arrow.up")
                    Text("Share Results")
                        .font(.system(size: 15, weight: .semibold))
                }
                .foregroundColor(Theme.voltLime)
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
                .background(Theme.voltLime.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Theme.voltLime.opacity(0.3), lineWidth: 1)
                )
            }
            .sheet(isPresented: $showShareSheet) {
                if let url = try? container.persistenceController.exportAllDataAsJSON() {
                    ShareSheet(items: [url])
                }
            }
        }
    }

    private func saveAndSync() async {
        let session = CompletedWorkoutSession(
            id: viewModel.workoutID ?? UUID(),
            routineTemplateID: nil,
            title: viewModel.workoutTitle,
            discipline: viewModel.discipline,
            startDate: viewModel.startDate,
            endDate: Date(),
            durationSeconds: viewModel.elapsedSeconds,
            exerciseBlocks: viewModel.exerciseBlocks,
            averageHeartRateBPM: viewModel.averageBPM,
            peakHeartRateBPM: viewModel.peakBPM,
            activeEnergyKcal: viewModel.activeKcal,
            totalVolumeKg: viewModel.totalVolumeKg,
            trainingImpulseTRIMP: viewModel.averageBPM > 0 ? HeartRateZoneCalculator.calculateSessionTRIMP(
                durationMinutes: viewModel.elapsedSeconds / 60.0,
                averageHR: viewModel.averageBPM,
                maxHR: container.maxHeartRate(),
                restingHR: container.restingHeartRate() ?? 60
            ) : 0,
            zoneDurationsSeconds: viewModel.zoneDurations,
            recordedWithAppleWatch: viewModel.isWatchConnected
        )
        do {
            _ = try await container.persistenceController.saveCompletedSession(session)
            _ = try await container.healthKitService.saveCompletedStrengthWorkout(session)
            dismiss()
        } catch {
            dismiss()
        }
    }
}

struct SummaryStatCard: View {
    let icon: String
    let label: String
    let value: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(color)
                    .frame(width: 24, height: 24)
                    .background(color.opacity(0.12).clipShape(Circle()))
                Text(label)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(Theme.textSecondary)
            }
            Text(value)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .lineLimit(1)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.cardElevated.clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous)))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Theme.borderHairline, lineWidth: 1)
        )
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
