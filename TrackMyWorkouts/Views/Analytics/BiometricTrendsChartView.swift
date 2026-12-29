import Charts
import SwiftUI

struct BiometricTrendsChartView: View {
    @ObservedObject var viewModel: AnalyticsViewModel
    let container: AppDependencyContainer

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                sectionHeader("30-Day HRV SDNN", icon: "waveform.path.ecg", color: Theme.electricCyan) {
                    if container.isFeatureUnlocked(.pro) {
                        Text("HRV trends require Pro or higher.")
                            .premiumGated(requiredTier: .pro)
                    }
                }

                if viewModel.hrvSeries().isEmpty {
                    emptyChartPlaceholder("No HRV data yet")
                } else {
                    Chart(viewModel.hrvSeries(), id: \.date) { item in
                        LineMark(
                            x: .value("Date", item.date, unit: .day),
                            y: .value("ms", item.sdnnMs)
                        )
                        .foregroundStyle(Theme.electricCyan.gradient)
                        .symbol(BasicChartSymbolShape.circle)
                        .symbolSize(36)
                        .interpolationMethod(.catmullRom)

                        AreaMark(
                            x: .value("Date", item.date, unit: .day),
                            y: .value("ms", item.sdnnMs)
                        )
                        .foregroundStyle(Theme.electricCyan.opacity(0.12).gradient)
                        .interpolationMethod(.catmullRom)
                    }
                    .chartXAxis {
                        AxisMarks(values: .stride(by: .day, count: 7)) { value in
                            AxisGridLine()
                            AxisValueLabel(format: .dateTime.week().day(), centered: true)
                        }
                    }
                    .chartYAxis {
                        AxisMarks(position: .leading) { value in
                            AxisGridLine()
                            AxisValueLabel()
                        }
                    }
                    .frame(height: 180)
                    .padding(.horizontal, 4)
                }

                Divider().background(Theme.borderHairline)

                sectionHeader("Resting Heart Rate", icon: "heart.fill", color: Theme.voltLime) {
                    if container.isFeatureUnlocked(.pro) {
                        Text("Karvonen-based RHR trends require Pro or higher.")
                            .premiumGated(requiredTier: .pro)
                    }
                }

                if viewModel.rhrSeries().isEmpty {
                    emptyChartPlaceholder("No resting heart rate data yet")
                } else {
                    Chart(viewModel.rhrSeries(), id: \.date) { item in
                        LineMark(
                            x: .value("Date", item.date, unit: .day),
                            y: .value("BPM", item.bpm)
                        )
                        .foregroundStyle(Theme.voltLime.gradient)
                        .symbol(BasicChartSymbolShape.circle)
                        .symbolSize(36)
                        .interpolationMethod(.catmullRom)

                        AreaMark(
                            x: .value("Date", item.date, unit: .day),
                            y: .value("BPM", item.bpm)
                        )
                        .foregroundStyle(Theme.voltLime.opacity(0.12).gradient)
                        .interpolationMethod(.catmullRom)
                    }
                    .chartXAxis {
                        AxisMarks(values: .stride(by: .day, count: 7)) { value in
                            AxisGridLine()
                            AxisValueLabel(format: .dateTime.week().day(), centered: true)
                        }
                    }
                    .chartYAxis {
                        AxisMarks(position: .leading) { value in
                            AxisGridLine()
                            AxisValueLabel()
                        }
                    }
                    .frame(height: 180)
                    .padding(.horizontal, 4)
                }

                if container.isFeatureUnlocked(.pro) {
                    Divider().background(Theme.borderHairline)

                    sectionHeader("Weekly Volume Load", icon: "scalemass.fill", color: Theme.success) {
                        if container.isFeatureUnlocked(.pro) {
                            Text("Volumetric analytics require Pro or higher.")
                                .premiumGated(requiredTier: .pro)
                        }
                    }

                    if viewModel.weeklyVolumeSeries().isEmpty {
                        emptyChartPlaceholder("No volume data yet")
                    } else {
                        Chart(viewModel.weeklyVolumeSeries(), id: \.date) { item in
                            BarMark(
                                x: .value("Week", item.date, unit: .day),
                                y: .value("kg", item.volumeKg)
                            )
                            .foregroundStyle(Theme.success.gradient)
                            .cornerRadius(6)
                            .annotation(position: .top, alignment: .center) {
                                Text("\(Int(item.volumeKg)) kg")
                                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                    .foregroundColor(Theme.textSecondary)
                            }
                        }
                        .chartXAxis {
                            AxisMarks(values: .stride(by: .day, count: 2)) { value in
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
                        .frame(height: 180)
                        .padding(.horizontal, 4)
                    }
                }
            }
            .padding(.horizontal, 16)
        }
    }

    private func sectionHeader(_ title: String, icon: String, color: Color, @ViewBuilder gatedMessage: () -> some View) -> some View {
        HStack(alignment: .top) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(color)
                .frame(width: 28, height: 28)
                .background(color.opacity(0.12).clipShape(Circle()))
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)
            Spacer()
            gatedMessage()
        }
    }

    private func emptyChartPlaceholder(_ message: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: "chart.line.downtrend.xyaxis")
                .font(.system(size: 32))
                .foregroundColor(Theme.textMuted)
            Text(message)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity, minHeight: 120)
        .frame(height: 180)
    }
}
