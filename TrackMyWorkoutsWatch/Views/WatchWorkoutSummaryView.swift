import SwiftUI

struct WatchWorkoutSummaryView: View {
    let session: CompletedWorkoutSession
    let onDone: () -> Void

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 12) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 40))
                    .foregroundColor(WatchTheme.success)

                Text("Workout Complete")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)

                Text(session.title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)

                Spacer()

                HStack(spacing: 12) {
                    SummaryMetric(value: formatDuration(session.durationSeconds), label: "DURATION", color: WatchTheme.electricCyan)
                    SummaryMetric(value: "\(Int(session.averageHeartRateBPM)) BPM", label: "AVG HR", color: WatchTheme.voltLime)
                    SummaryMetric(value: kcalString(session.activeEnergyKcal), label: "KCAL", color: WatchTheme.danger)
                }

                Spacer()

                HStack(spacing: 12) {
                    SummaryMetric(value: "\(Int(session.peakHeartRateBPM)) BPM", label: "PEAK HR", color: WatchTheme.danger)
                    SummaryMetric(value: "\(Int(session.totalVolumeKg)) kg", label: "VOLUME", color: WatchTheme.success)
                    SummaryMetric(value: "\(Int(session.trainingImpulseTRIMP))", label: "TRIMP", color: WatchTheme.electricCyan)
                }

                Spacer()

                Button {
                    onDone()
                } label: {
                    Text("Done")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(WatchTheme.voltLime)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
            }
            .padding(.horizontal, 8)
            .padding(.top, 8)
        }
    }

    private func formatDuration(_ seconds: TimeInterval) -> String {
        let totalSeconds = Int(seconds)
        let minutes = totalSeconds / 60
        let secs = totalSeconds % 60
        return String(format: "%d:%02d", minutes, secs)
    }

    private func kcalString(_ kcal: Double) -> String {
        "\(Int(kcal))"
    }
}

struct SummaryMetric: View {
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 0) {
            Text(value)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(color)
            Text(label)
                .font(.system(size: 9, weight: .medium))
                .foregroundColor(.white.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
    }
}
