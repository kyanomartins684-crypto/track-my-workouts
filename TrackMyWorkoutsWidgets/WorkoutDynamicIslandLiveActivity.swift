#if !targetEnvironment(macCatalyst)
import ActivityKit
import SwiftUI
import WidgetKit

struct WorkoutDynamicIslandLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: WorkoutLiveActivityAttributes.self) { context in
            LockScreenLiveActivityView(context: context)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    ExpandedLeadingView(context: context)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    ExpandedTrailingView(context: context)
                }
                DynamicIslandExpandedRegion(.center) {
                    ExpandedCenterView(context: context)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    ExpandedBottomView(context: context)
                }
            } compactLeading: {
                CompactLeadingView(context: context)
            } compactTrailing: {
                CompactTrailingView(context: context)
            } minimal: {
                MinimalZoneRingView(context: context)
            }
        }
    }
}

// MARK: - Lock screen / always-on banner

private struct LockScreenLiveActivityView: View {
    let context: ActivityViewContext<WorkoutLiveActivityAttributes>

    private var zoneColor: Color {
        Color(hex: context.state.zoneColorHex)
    }

    var body: some View {
        VStack(spacing: 12) {
            topRow
            metricsRow
            bottomRow
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 16)
        .background(Color(red: 0.06, green: 0.07, blue: 0.09))
    }

    private var topRow: some View {
        HStack {
            HStack(spacing: 8) {
                Image(systemName: context.attributes.disciplineSymbol)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(zoneColor)
                Text(context.attributes.workoutTitle)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                WatchLiveBadge(connected: context.state.isWatchConnected)
            }
            Spacer()
            if context.state.isPaused {
                Text("PAUSED")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundColor(Color(red: 0.96, green: 0.62, blue: 0.04))
            } else {
                Text(context.attributes.startDate, style: .timer)
                    .font(.system(size: 13, design: .monospaced))
                    .foregroundColor(.white.opacity(0.9))
                    .monospacedDigit()
            }
        }
    }

    private var metricsRow: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 2) {
                Text("\(context.state.heartRateBPM)")
                    .font(.system(size: 38, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .minimumScaleFactor(0.7)
                    .lineLimit(1)
                Text("BPM")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.white.opacity(0.6))
            }

            Rectangle()
                .fill(Color.white.opacity(0.12))
                .frame(width: 1, height: 40)

            VStack(alignment: .leading, spacing: 4) {
                Text(context.state.zoneShortLabel)
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .foregroundColor(.white)
                    .lineLimit(1)
                HStack(spacing: 5) {
                    Circle()
                        .fill(zoneColor)
                        .frame(width: 8, height: 8)
                    Text("Zone \(context.state.zoneNumber)")
                        .font(.system(size: 11, weight: .regular))
                        .foregroundColor(.white.opacity(0.6))
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text("\(context.state.activeCalories)")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text("KCAL")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.white.opacity(0.6))
            }
        }
        .padding(.horizontal, 2)
    }

    private var bottomRow: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(context.state.currentExerciseName)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                Text(context.state.setProgressLabel)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(.white.opacity(0.7))
                    .lineLimit(1)
            }
            Spacer()
            if let endDate = context.state.restEndDate, endDate > Date() {
                RestCountdownPill(endDate: endDate, tint: zoneColor)
            }
        }
    }
}

private struct WatchLiveBadge: View {
    let connected: Bool

    var body: some View {
        HStack(spacing: 3) {
            Circle()
                .fill(connected ? Color.green : Color.orange)
                .frame(width: 6, height: 6)
            Text(connected ? "WATCH" : "PHONE")
                .font(.system(size: 9, weight: .medium, design: .monospaced))
                .foregroundColor(connected ? .green : .orange)
        }
        .padding(.horizontal, 5)
        .padding(.vertical, 2)
        .background(Color.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 4))
    }
}

private struct RestCountdownPill: View {
    let endDate: Date
    let tint: Color

    var body: some View {
        HStack(spacing: 4) {
            Text("REST")
                .font(.system(size: 11, weight: .bold, design: .monospaced))
            Text(timerInterval: Date()...endDate, countsDown: true)
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .monospacedDigit()
        }
        .foregroundColor(Color(red: 0.78, green: 1.0, blue: 0.0))
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .background(tint.opacity(0.18))
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }
}

// MARK: - Dynamic Island expanded

private struct ExpandedLeadingView: View {
    let context: ActivityViewContext<WorkoutLiveActivityAttributes>

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Image(systemName: "heart.fill")
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(Color(hex: context.state.zoneColorHex))
            Text("\(context.state.heartRateBPM)")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            Text("Z\(context.state.zoneNumber)")
                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                .foregroundColor(.white.opacity(0.85))
        }
    }
}

private struct ExpandedTrailingView: View {
    let context: ActivityViewContext<WorkoutLiveActivityAttributes>

    var body: some View {
        VStack(alignment: .trailing, spacing: 4) {
            Text("\(context.state.activeCalories)")
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            Text("KCAL")
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(.white.opacity(0.65))
            Spacer(minLength: 0)
            Text(context.attributes.startDate, style: .timer)
                .font(.system(size: 13, design: .monospaced))
                .foregroundColor(.white)
                .monospacedDigit()
        }
    }
}

private struct ExpandedCenterView: View {
    let context: ActivityViewContext<WorkoutLiveActivityAttributes>

    var body: some View {
        VStack(spacing: 4) {
            Text(context.state.currentExerciseName)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Text(context.state.setProgressLabel)
                .font(.system(size: 12, weight: .medium, design: .monospaced))
                .foregroundColor(.white.opacity(0.85))
                .lineLimit(1)
        }
    }
}

private struct ExpandedBottomView: View {
    let context: ActivityViewContext<WorkoutLiveActivityAttributes>

    var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 3) {
                ForEach(1...5, id: \.self) { zone in
                    RoundedRectangle(cornerRadius: 3)
                        .fill(zone <= context.state.zoneNumber
                              ? Color(hex: context.state.zoneColorHex)
                              : Color.white.opacity(0.14))
                        .frame(height: 6)
                }
            }

            if let endDate = context.state.restEndDate, endDate > Date() {
                HStack(spacing: 6) {
                    Text("REST")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundColor(Color(red: 0.78, green: 1.0, blue: 0.0))
                    Text(timerInterval: Date()...endDate, countsDown: true)
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                        .monospacedDigit()
                    Spacer(minLength: 0)
                }
            }
        }
    }
}

// MARK: - Compact and minimal

private struct CompactLeadingView: View {
    let context: ActivityViewContext<WorkoutLiveActivityAttributes>

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "heart.fill")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(Color(hex: context.state.zoneColorHex))
            Text("\(context.state.heartRateBPM)")
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundColor(.white)
        }
    }
}

private struct CompactTrailingView: View {
    let context: ActivityViewContext<WorkoutLiveActivityAttributes>

    var body: some View {
        Group {
            if let endDate = context.state.restEndDate, endDate > Date() {
                Text(timerInterval: Date()...endDate, countsDown: true)
                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                    .foregroundColor(Color(red: 0.78, green: 1.0, blue: 0.0))
                    .monospacedDigit()
            } else {
                Text(context.attributes.startDate, style: .timer)
                    .font(.system(size: 13, weight: .medium, design: .monospaced))
                    .foregroundColor(.white)
                    .monospacedDigit()
            }
        }
    }
}

private struct MinimalZoneRingView: View {
    let context: ActivityViewContext<WorkoutLiveActivityAttributes>

    private var progress: Double {
        min(max(Double(context.state.heartRateBPM) / 220.0, 0.0), 1.0)
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.14), lineWidth: 3)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(Color(hex: context.state.zoneColorHex),
                        style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text("\(context.state.heartRateBPM)")
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundColor(.white)
        }
        .frame(width: 44, height: 44)
    }
}

// MARK: - Color helpers

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)
        let r, g, b: UInt64
        switch cleaned.count {
        case 6:
            (r, g, b) = ((value >> 16) & 0xFF, (value >> 8) & 0xFF, value & 0xFF)
        default:
            (r, g, b) = (255, 255, 255)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: 1.0
        )
    }
}

#endif
