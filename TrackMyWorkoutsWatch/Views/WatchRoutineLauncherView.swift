import SwiftUI

struct WatchRoutineLauncherView: View {
    @EnvironmentObject var sessionManager: WatchWorkoutSessionManager
    @EnvironmentObject var connectivityClient: WatchConnectivityClient
    @State private var selectedRoutine: WatchLaunchRoutine = .strength

    enum WatchLaunchRoutine: String, CaseIterable {
        case strength = "Strength"
        case hiit = "HIIT"
        case zone2 = "Zone 2"
        case cycling = "Cycling"
        case mobility = "Mobility"
    }

    var body: some View {
        VStack(spacing: 8) {
            headerSection

            ForEach(WatchLaunchRoutine.allCases, id: \.self) { routine in
                LaunchButton(routine: routine) {
                    launchRoutine(routine)
                }
            }

            Spacer()
            watchStatusRow
        }
        .padding(.horizontal, 4)
    }

    private var headerSection: some View {
        VStack(spacing: 2) {
            Text("Today")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white)
            Text(recommendationText)
                .font(.system(size: 11, weight: .regular))
                .foregroundColor(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 4)
    }

    private var recommendationText: String {
        switch selectedRoutine {
        case .strength: return "Push / Pull / Legs"
        case .hiit: return "Metabolic Conditioning"
        case .zone2: return "Aerobic Base"
        case .cycling: return "Threshold Ergo"
        case .mobility: return "Active Recovery"
        }
    }

    private var watchStatusRow: some View {
        HStack {
            WatchConnectionDot(connected: connectivityClient.isReachable)
            Text(connectivityClient.isReachable ? "Live" : "Standby")
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(.white.opacity(0.7))
            Spacer()
        }
    }

    private func launchRoutine(_ routine: WatchLaunchRoutine) {
        let discipline: WorkoutDiscipline
        let title: String
        switch routine {
        case .strength:
            discipline = .strengthHypertrophy
            title = "Strength & Hypertrophy"
        case .hiit:
            discipline = .hiitMetabolic
            title = "HIIT & Metabolic Conditioning"
        case .zone2:
            discipline = .zone2Endurance
            title = "Zone 2 Aerobic Base Run"
        case .cycling:
            discipline = .thresholdCycling
            title = "Threshold Cycling & Erg"
        case .mobility:
            discipline = .mobilityRecovery
            title = "Active Mobility & Recovery"
        }

        Task {
            await sessionManager.startWorkoutSession(
                title: title,
                discipline: discipline,
                maxHeartRate: 190,
                restingHeartRate: nil
            )
        }
    }
}

struct WatchConnectionDot: View {
    let connected: Bool

    var body: some View {
        Image(systemName: "antenna.radiowaves.left.and.right")
            .font(.system(size: 12, weight: .semibold))
            .foregroundColor(connected ? .green : .orange)
    }
}

struct LaunchButton: View {
    let routine: WatchRoutineLauncherView.WatchLaunchRoutine
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: iconName)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(iconColor)
                    .frame(width: 28, height: 28)
                    .background(iconColor.opacity(0.12).clipShape(Circle()))
                Text(routine.rawValue)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                Spacer()
                Image(systemName: "play.circle.fill")
                    .font(.system(size: 18))
                    .foregroundColor(WatchTheme.voltLime)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 10)
            .background(Color.black.opacity(0.35).clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous)))
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
        }
    }

    private var iconName: String {
        switch routine {
        case .strength: return "dumbbell.fill"
        case .hiit: return "flame.fill"
        case .zone2: return "figure.run"
        case .cycling: return "bicycle"
        case .mobility: return "figure.mind.and.body"
        }
    }

    private var iconColor: Color {
        switch routine {
        case .strength, .hiit: return WatchTheme.voltLime
        case .zone2: return WatchTheme.electricCyan
        case .cycling: return Color(red: 0.98, green: 0.45, blue: 0.09)
        case .mobility: return Color(red: 0.64, green: 0.81, blue: 1.0)
        }
    }
}

