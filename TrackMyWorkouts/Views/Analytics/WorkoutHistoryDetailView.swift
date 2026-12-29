import SwiftUI

struct WorkoutHistoryDetailView: View {
    @ObservedObject var viewModel: AnalyticsViewModel
    let container: AppDependencyContainer

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if viewModel.recentSessions.isEmpty {
                    emptyState
                } else {
                    sessionList
                }
            }
            .padding(.horizontal, 16)
        }
    }

    private var sessionList: some View {
        LazyVStack(spacing: 10) {
            ForEach(viewModel.recentSessions) { session in
                WorkoutHistoryRow(session: session, container: container)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "clock.arrow.circlepath")
                .font(.system(size: 40))
                .foregroundColor(Theme.textMuted)
            Text("No workout history yet")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white)
            Text("Complete a workout to see it here.")
                .font(.system(size: 13, weight: .regular))
                .foregroundColor(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity, minHeight: 200)
        .padding(.top, 20)
    }
}

struct WorkoutHistoryRow: View {
    let session: CompletedWorkoutSession
    let container: AppDependencyContainer

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: session.discipline.systemImageName)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(themeColor)
                    .frame(width: 28, height: 28)
                    .background(themeColor.opacity(0.12).clipShape(Circle()))
                VStack(alignment: .leading, spacing: 0) {
                    Text(session.title)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                    Text(session.discipline.displayName)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(Theme.textSecondary)
                }
                Spacer()
                Text(FormattingExtensions.formattedDuration(seconds: session.durationSeconds))
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundColor(Theme.textSecondary)
            }

            HStack(spacing: 10) {
                Label("\(Int(session.averageHeartRateBPM)) BPM", systemImage: "heart.fill")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(Theme.textSecondary)
                    .lineLimit(1)
                Label(FormattingExtensions.formattedActiveCalories(session.activeEnergyKcal), systemImage: "flame.fill")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(Theme.textSecondary)
                    .lineLimit(1)
                Label("\(Int(session.totalVolumeKg)) kg", systemImage: "scalemass.fill")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(Theme.textSecondary)
                    .lineLimit(1)
                Spacer(minLength: 0)
                if session.recordedWithAppleWatch {
                    Label("Watch", systemImage: "watch.fill")
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .foregroundColor(Theme.success)
                        .lineLimit(1)
                }
            }
            .minimumScaleFactor(0.75)
        }
        .padding(16)
        .background(Theme.cardElevated.clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous)))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Theme.borderHairline, lineWidth: 1)
        )
    }

    private var themeColor: Color {
        switch session.discipline {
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
}
