import SwiftUI
import WidgetKit

// MARK: - Theme

private enum WidgetTheme {
    static let canvas = Color(red: 0.03, green: 0.025, blue: 0.03)
    static let card = Color(red: 0.095, green: 0.08, blue: 0.085)
    static let accent = Color(red: 0.96, green: 0.17, blue: 0.19)
    static let accentSoft = Color(red: 1.00, green: 0.44, blue: 0.38)
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.72)
    static let textMuted = Color.white.opacity(0.5)
    static let success = Color(red: 0.20, green: 0.80, blue: 0.55)
    static let amber = Color(red: 1.00, green: 0.68, blue: 0.18)
    static let danger = Color(red: 1.00, green: 0.40, blue: 0.36)

    static func color(for state: ReadinessState) -> Color {
        switch state {
        case .peakPrime: return accent
        case .readyToTrain: return accentSoft
        case .moderateStrain: return amber
        case .recoveryNeeded: return danger
        }
    }
}

// MARK: - Timeline

struct SnapshotEntry: TimelineEntry {
    let date: Date
    let snapshot: WidgetSnapshot?
}

struct SnapshotProvider: TimelineProvider {
    func placeholder(in context: Context) -> SnapshotEntry {
        SnapshotEntry(date: Date(), snapshot: WidgetSnapshotStore.placeholder)
    }

    func getSnapshot(in context: Context, completion: @escaping (SnapshotEntry) -> Void) {
        if context.isPreview {
            completion(SnapshotEntry(date: Date(), snapshot: WidgetSnapshotStore.placeholder))
            return
        }
        completion(SnapshotEntry(date: Date(), snapshot: WidgetSnapshotStore.load()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SnapshotEntry>) -> Void) {
        let entry = SnapshotEntry(date: Date(), snapshot: WidgetSnapshotStore.load())
        let nextRefresh = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date().addingTimeInterval(1800)
        completion(Timeline(entries: [entry], policy: .after(nextRefresh)))
    }
}

// MARK: - Widgets

struct ReadinessWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "TMWReadinessWidget", provider: SnapshotProvider()) { entry in
            ReadinessWidgetView(entry: entry)
        }
        .configurationDisplayName("Today's Readiness")
        .description("Your readiness score, HRV, resting heart rate and sleep for today.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct WeeklyLoadWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "TMWWeeklyLoadWidget", provider: SnapshotProvider()) { entry in
            WeeklyLoadWidgetView(entry: entry)
        }
        .configurationDisplayName("Weekly Training")
        .description("How many workouts you did this week and the load of the last seven days.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct NextWorkoutWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "TMWNextWorkoutWidget", provider: SnapshotProvider()) { entry in
            NextWorkoutWidgetView(entry: entry)
        }
        .configurationDisplayName("Next Workout")
        .description("The workout the app recommends for you today. Tap to start.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

// MARK: - Readiness widget views

private struct ReadinessWidgetView: View {
    let entry: SnapshotEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        Group {
            if let snapshot = entry.snapshot, snapshot.hasHealthData {
                if family == .systemMedium {
                    medium(snapshot)
                } else {
                    small(snapshot)
                }
            } else {
                EmptyWidgetState(title: "No data yet", message: "Open the app and allow Health access to see readiness.")
            }
        }
        .widgetURL(URL(string: "trackmyworkouts://today"))
    }

    private func small(_ snapshot: WidgetSnapshot) -> some View {
        let color = WidgetTheme.color(for: snapshot.readinessState)
        return VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "flame.fill")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(WidgetTheme.accent)
                Text("Readiness")
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundColor(WidgetTheme.textSecondary)
                Spacer(minLength: 0)
            }

            ReadinessRing(score: snapshot.readinessScore, color: color)
                .frame(width: 74, height: 74)
                .frame(maxWidth: .infinity)

            Text(snapshot.readinessState.displayName)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(color)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity, alignment: .center)

            if !snapshot.hasHealthData {
                Text("No Health data")
                    .font(.system(size: 9, weight: .medium))
                    .foregroundColor(WidgetTheme.amber)
                    .frame(maxWidth: .infinity, alignment: .center)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(WidgetTheme.canvas)
    }

    private func medium(_ snapshot: WidgetSnapshot) -> some View {
        let color = WidgetTheme.color(for: snapshot.readinessState)
        return HStack(spacing: 16) {
            VStack(spacing: 6) {
                ReadinessRing(score: snapshot.readinessScore, color: color)
                    .frame(width: 86, height: 86)
                Text(snapshot.readinessState.displayName)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(color)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            .frame(width: 100)

            VStack(alignment: .leading, spacing: 10) {
                Text("Today's Readiness")
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .foregroundColor(WidgetTheme.textSecondary)

                HStack(spacing: 8) {
                    MetricColumn(icon: "waveform.path.ecg", label: "HRV", value: String(format: "%.0f ms", snapshot.hrvMs))
                    MetricColumn(icon: "heart.fill", label: "RHR", value: "\(Int(snapshot.restingHRBPM)) BPM")
                }

                HStack(spacing: 8) {
                    MetricColumn(icon: "bed.double.fill", label: "Sleep", value: String(format: "%.1f h", snapshot.sleepHours))
                    MetricColumn(icon: "chart.line.uptrend.xyaxis", label: "ACWR", value: String(format: "%.2f", snapshot.acwr))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(WidgetTheme.canvas)
    }
}

private struct ReadinessRing: View {
    let score: Int
    let color: Color

    var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.18), lineWidth: 8)
            Circle()
                .trim(from: 0, to: max(0.02, min(Double(score) / 100.0, 1.0)))
                .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                .rotationEffect(.degrees(-90))
            VStack(spacing: 0) {
                Text("\(score)")
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundColor(WidgetTheme.textPrimary)
                Text("/ 100")
                    .font(.system(size: 9, weight: .medium, design: .monospaced))
                    .foregroundColor(WidgetTheme.textMuted)
            }
        }
    }
}

private struct MetricColumn: View {
    let icon: String
    let label: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundColor(WidgetTheme.accent)
                Text(label.uppercased())
                    .font(.system(size: 9, weight: .semibold, design: .monospaced))
                    .foregroundColor(WidgetTheme.textMuted)
            }
            Text(value)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundColor(WidgetTheme.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Weekly training widget

private struct WeeklyLoadWidgetView: View {
    let entry: SnapshotEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        Group {
            if let snapshot = entry.snapshot, snapshot.workoutsThisWeek > 0 || snapshot.lastSevenDays.contains(where: { $0.trimp > 0 }) {
                if family == .systemSmall {
                    small(snapshot)
                } else {
                    content(snapshot)
                }
            } else {
                EmptyWidgetState(title: "No workouts yet", message: "Your week fills up as you train.")
            }
        }
        .widgetURL(URL(string: "trackmyworkouts://recovery"))
    }

    private func small(_ snapshot: WidgetSnapshot) -> some View {
        let days = snapshot.lastSevenDays
        let maxLoad = max(days.map(\.trimp).max() ?? 0, 1)

        return VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text("This Week")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundColor(WidgetTheme.textSecondary)
                Spacer(minLength: 4)
                Text("\(Int(snapshot.weeklyGoalProgress * 100))%")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(WidgetTheme.accent)
                    .lineLimit(1)
            }
            Text("\(snapshot.workoutsThisWeek) of \(snapshot.targetWeeklyWorkouts) workouts")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(WidgetTheme.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            ProgressView(value: snapshot.weeklyGoalProgress)
                .progressViewStyle(.linear)
                .tint(WidgetTheme.accent)

            HStack(alignment: .bottom, spacing: 3) {
                ForEach(days) { day in
                    VStack(spacing: 3) {
                        RoundedRectangle(cornerRadius: 3, style: .continuous)
                            .fill(day.trimp > 0 ? WidgetTheme.accent : WidgetTheme.card)
                            .frame(height: max(4, 24 * CGFloat(day.trimp / maxLoad)))
                            .frame(maxWidth: .infinity)
                        Text(dayLabel(day.date))
                            .font(.system(size: 8, weight: .semibold, design: .monospaced))
                            .foregroundColor(WidgetTheme.textMuted)
                            .lineLimit(1)
                    }
                }
            }
            .frame(maxHeight: 36, alignment: .bottom)
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(WidgetTheme.canvas)
    }

    private func content(_ snapshot: WidgetSnapshot) -> some View {
        let days = snapshot.lastSevenDays
        let maxLoad = max(days.map(\.trimp).max() ?? 0, 1)

        return VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("This Week")
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundColor(WidgetTheme.textSecondary)
                    Text("\(snapshot.workoutsThisWeek) of \(snapshot.targetWeeklyWorkouts) workouts")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(WidgetTheme.textPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }
                Spacer(minLength: 4)
                Text("\(Int(snapshot.weeklyGoalProgress * 100))%")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(WidgetTheme.accent)
                    .lineLimit(1)
            }

            ProgressView(value: snapshot.weeklyGoalProgress)
                .progressViewStyle(.linear)
                .tint(WidgetTheme.accent)

            HStack(alignment: .bottom, spacing: 6) {
                ForEach(days) { day in
                    VStack(spacing: 4) {
                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .fill(day.trimp > 0 ? WidgetTheme.accent : WidgetTheme.card)
                            .frame(height: max(6, 38 * CGFloat(day.trimp / maxLoad)))
                            .frame(maxWidth: .infinity)
                        Text(dayLabel(day.date))
                            .font(.system(size: 9, weight: .semibold, design: .monospaced))
                            .foregroundColor(WidgetTheme.textMuted)
                    }
                }
            }
            .frame(maxHeight: 52, alignment: .bottom)
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(WidgetTheme.canvas)
    }

    private func dayLabel(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEEE"
        return formatter.string(from: date).uppercased()
    }
}

// MARK: - Next workout widget

private struct NextWorkoutWidgetView: View {
    let entry: SnapshotEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        Group {
            if let snapshot = entry.snapshot, snapshot.hasHealthData {
                if family == .systemMedium {
                    medium(snapshot)
                } else {
                    content(snapshot)
                }
            } else {
                EmptyWidgetState(title: "No data yet", message: "Open the app and allow Health access to get today's workout.")
            }
        }
        .widgetURL(URL(string: "trackmyworkouts://workouts"))
    }

    private func medium(_ snapshot: WidgetSnapshot) -> some View {
        let discipline = snapshot.recommendedDiscipline
        return HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(WidgetTheme.accent.opacity(0.18))
                Image(systemName: discipline.systemImageName)
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundColor(WidgetTheme.accent)
            }
            .frame(width: 60, height: 60)

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(WidgetTheme.accent)
                    Text("Next Workout")
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        .foregroundColor(WidgetTheme.textSecondary)
                }

                Text(discipline.displayName)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(WidgetTheme.textPrimary)
                    .lineLimit(2)
                    .minimumScaleFactor(0.75)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 6) {
                    Text("Start")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(WidgetTheme.textPrimary)
                    Image(systemName: "arrow.right.circle.fill")
                        .font(.system(size: 14))
                        .foregroundColor(WidgetTheme.accent)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(WidgetTheme.accent.opacity(0.18))
                .clipShape(Capsule())
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(WidgetTheme.canvas)
    }

    private func content(_ snapshot: WidgetSnapshot) -> some View {
        let discipline = snapshot.recommendedDiscipline
        return VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "bolt.fill")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(WidgetTheme.accent)
                Text("Next Workout")
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundColor(WidgetTheme.textSecondary)
                Spacer(minLength: 0)
            }

            Spacer(minLength: 0)

            Image(systemName: discipline.systemImageName)
                .font(.system(size: 26, weight: .semibold))
                .foregroundColor(WidgetTheme.accent)

            Text(discipline.displayName)
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(WidgetTheme.textPrimary)
                .lineLimit(2)
                .minimumScaleFactor(0.8)

            Spacer(minLength: 0)

            HStack(spacing: 6) {
                Text("Start")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(WidgetTheme.textPrimary)
                Image(systemName: "arrow.right.circle.fill")
                    .font(.system(size: 14))
                    .foregroundColor(WidgetTheme.accent)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(WidgetTheme.accent.opacity(0.18))
            .clipShape(Capsule())
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(WidgetTheme.canvas)
    }
}

// MARK: - Shared empty state

private struct EmptyWidgetState: View {
    let title: String
    let message: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: "figure.strengthtraining.traditional")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(WidgetTheme.accent)
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(WidgetTheme.textPrimary)
            Text(message)
                .font(.system(size: 11, weight: .regular))
                .foregroundColor(WidgetTheme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(WidgetTheme.canvas)
    }
}
