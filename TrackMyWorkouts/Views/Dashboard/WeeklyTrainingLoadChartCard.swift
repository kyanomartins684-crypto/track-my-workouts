import Charts
import SwiftUI

struct WeeklyTrainingLoadChartCard: View {
    let sessions: [CompletedWorkoutSession]
    @ObservedObject var viewModel: AnalyticsViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Weekly Training Load")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.white)
                    Text("TRIMP strain over the last 7 sessions")
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(Theme.textSecondary)
                }
                Spacer()
            }

            if viewModel.weeklyTrainingLoadSeries().isEmpty {
                EmptyChartPlaceholder()
            } else {
                Chart(viewModel.weeklyTrainingLoadSeries(), id: \.date) { item in
                    BarMark(
                        x: .value("Week", item.date, unit: .day),
                        y: .value("TRIMP", item.trimp)
                    )
                    .foregroundStyle(Theme.electricCyan.gradient)
                    .cornerRadius(6)
                    .annotation(position: .top, alignment: .center, spacing: 2) {
                        Text("\(Int(item.trimp))")
                            .font(.system(size: 11, weight: .semibold, design: .monospaced))
                            .foregroundColor(Theme.textSecondary)
                    }
                }
                .chartXAxis {
                    AxisMarks(values: .stride(by: .day)) { _ in
                        AxisGridLine()
                        AxisValueLabel(format: .dateTime.week().month().day(), centered: true)
                    }
                }
                .chartYAxis {
                    AxisMarks(position: .leading) { value in
                        AxisGridLine()
                        AxisValueLabel()
                    }
                }
                .frame(height: 170)
                .chartForegroundStyleScale(range: [Theme.electricCyan])
            }

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Avg Weekly TRIMP")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Theme.textSecondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Text("\(Int(viewModel.averageWeeklyTRIMP()))")
                        .font(.system(size: 18, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                Spacer(minLength: 8)
                VStack(alignment: .trailing, spacing: 2) {
                    Text("Total Volume")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Theme.textSecondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Text(FormattingExtensions.formattedVolumeKg(viewModel.totalVolumeThisMonth(), unit: .kilograms))
                        .font(.system(size: 18, weight: .bold, design: .monospaced))
                        .foregroundColor(Theme.voltLime)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
            .frame(maxWidth: .infinity)
        }
        .telemetryCardStyle()
        .padding(.bottom, 8)
        .task {
            await viewModel.refresh()
        }
    }
}

struct EmptyChartPlaceholder: View {
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: "chart.bar.xaxis")
                .font(.system(size: 28))
                .foregroundColor(Theme.textMuted)
            Text("No training load recorded yet")
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity, minHeight: 120)
        .frame(height: 170)
    }
}
