import SwiftUI

struct WatchControlsView: View {
    @EnvironmentObject var sessionManager: WatchWorkoutSessionManager

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 16) {
                VStack(spacing: 4) {
                    Text(sessionManager.workoutTitle)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                    Text(sessionManager.discipline.displayName)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.white.opacity(0.6))
                }
                .padding(.horizontal, 8)

                Spacer()

                HStack(spacing: 12) {
                    ControlButton(icon: "pause.fill", label: sessionManager.isPaused ? "Resume" : "Pause", color: sessionManager.isPaused ? WatchTheme.voltLime : .white) {
                        if sessionManager.isPaused {
                            sessionManager.resumeWorkoutSession()
                        } else {
                            sessionManager.pauseWorkoutSession()
                        }
                    }

                    ControlButton(icon: "checkmark.circle.fill", label: "Set ✓", color: WatchTheme.voltLime) {
                        completeCurrentSet()
                    }

                    ControlButton(icon: "stop.fill", label: "End", color: WatchTheme.danger) {
                        Task {
                            _ = await sessionManager.endWorkoutSession()
                        }
                    }
                }

                Spacer()

                Text(sessionManager.zoneAlertBannerText ?? "Tap Set ✓ to log a rep")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .padding(.horizontal, 8)
            .padding(.top, 8)
        }
    }

    private func completeCurrentSet() {
        guard sessionManager.isWorkoutActive else { return }
        WKInterfaceDevice.current().play(.notification)
    }
}

struct ControlButton: View {
    let icon: String
    let label: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(color)
                Text(label)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(color)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(color.opacity(0.12).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous)))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(color.opacity(0.3), lineWidth: 1)
            )
        }
    }
}
