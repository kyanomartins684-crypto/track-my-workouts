import SwiftUI

struct WatchActiveMetricsView: View {
    @EnvironmentObject var sessionManager: WatchWorkoutSessionManager
    @State private var timerElapsed: TimeInterval = 0
    private let timer = Timer.publish(every: 1.0, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 8) {
                topStatusBar

                Spacer()

                watchHeartRateZoneArcView

                Spacer()

                bottomMetricsRow
            }
            .padding(.horizontal, 6)
        }
        .onReceive(timer) { _ in
            if sessionManager.isWorkoutActive && !sessionManager.isPaused {
                timerElapsed = Date().timeIntervalSince(sessionManager.startDate)
            }
        }
        .onAppear {
            timerElapsed = Date().timeIntervalSince(sessionManager.startDate)
        }
    }

    private var topStatusBar: some View {
        HStack {
            Text(formatElapsed(timerElapsed))
                .font(.system(size: 14, weight: .semibold, design: .monospaced))
                .foregroundColor(.white)

            Spacer()

            WatchLiveSyncBadge(sessionManager: sessionManager)

            if sessionManager.isPaused {
                Text("PAUSED")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundColor(WatchTheme.amber)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(WatchTheme.amber.opacity(0.12).clipShape(Capsule()))
            }
        }
        .padding(.horizontal, 4)
        .padding(.top, 4)
    }

    private var watchHeartRateZoneArcView: some View {
        VStack(spacing: 4) {
            ZStack {
                ForEach(1...5, id: \.self) { zone in
                    ZoneArcSegment(zone: zone, activeZone: sessionManager.currentZone.rawValue)
                }

                VStack(spacing: 0) {
                    Text("\(Int(sessionManager.currentHeartRateBPM))")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    Text("BPM")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(WatchTheme.voltLime)
                }
            }
            .frame(height: 110)

            HStack {
                Spacer()
                Text(sessionManager.currentZone.shortName)
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundColor(HeartRateZoneShape.arcColor(for: sessionManager.currentZone))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(HeartRateZoneShape.arcColor(for: sessionManager.currentZone).opacity(0.15).clipShape(Capsule()))
                Spacer()
            }
        }
    }

    private var bottomMetricsRow: some View {
        HStack {
            VStack(alignment: .leading, spacing: 0) {
                Text("\(Int(sessionManager.activeKilocalories))")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text("KCAL")
                    .font(.system(size: 9, weight: .medium))
                    .foregroundColor(.white.opacity(0.6))
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 0) {
                Text(sessionManager.activeExerciseName.isEmpty ? "Resting" : sessionManager.activeExerciseName)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                Text(sessionManager.activeSetLabel)
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .foregroundColor(.white.opacity(0.7))
                    .lineLimit(1)
            }
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 6)
        .background(WatchTheme.cardElevated.clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous)))
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(WatchTheme.borderHairline, lineWidth: 1)
        )
    }

    private func formatElapsed(_ elapsed: TimeInterval) -> String {
        let totalSeconds = Int(elapsed)
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

struct WatchLiveSyncBadge: View {
    @ObservedObject var sessionManager: WatchWorkoutSessionManager

    var body: some View {
        HStack(spacing: 3) {
            Circle()
                .fill(sessionManager.isWorkoutActive ? WatchTheme.success : WatchTheme.amber)
                .frame(width: 5, height: 5)
            Text("WATCH")
                .font(.system(size: 8, weight: .bold, design: .monospaced))
                .foregroundColor(sessionManager.isWorkoutActive ? WatchTheme.success : WatchTheme.amber)
        }
        .padding(.horizontal, 4)
        .padding(.vertical, 2)
        .background(WatchTheme.cardElevated.clipShape(Capsule()))
    }
}

struct ZoneArcSegment: View {
    let zone: Int
    let activeZone: Int

    var body: some View {
        GeometryReader { geo in
            let progress = min(Double(zone) / 5.0, 1.0)
            ZStack {
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        zone <= activeZone ? HeartRateZoneShape.arcColor(for: HeartRateZone(rawValue: zone) ?? .zone1) : Color.white.opacity(0.12),
                        style: StrokeStyle(lineWidth: geo.size.width, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
            }
        }
        .aspectRatio(1.0, contentMode: .fit)
    }
}
