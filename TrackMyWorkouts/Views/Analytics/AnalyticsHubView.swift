import SwiftUI

@MainActor
struct AnalyticsHubView: View {
    @EnvironmentObject var container: AppDependencyContainer
    @StateObject private var viewModel = AnalyticsViewModel(container: AppDependencyContainer.shared)
    @State private var showExportSheet = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                SectionPicker(selected: $viewModel.selectedSection)

                switch viewModel.selectedSection {
                case .biometrics:
                    BiometricTrendsChartView(viewModel: viewModel, container: container)
                case .recovery:
                    MuscleRecoveryHeatmapView(viewModel: viewModel, container: container)
                case .history:
                    WorkoutHistoryDetailView(viewModel: viewModel, container: container)
                }
            }
            .background(Theme.canvasObsidian.ignoresSafeArea())
            .navigationTitle("Recovery & Analytics")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            exportJSON()
                        } label: {
                            Label("Export JSON", systemImage: "doc.text")
                        }
                        Button {
                            exportCSV()
                        } label: {
                            Label("Export CSV", systemImage: "tablecells")
                        }
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                            .foregroundColor(Theme.voltLime)
                    }
                    .disabled(viewModel.recentSessions.isEmpty)
                }
            }
            .refreshable {
                await viewModel.refresh()
            }
            .task {
                await viewModel.refresh()
            }
            .onReceive(NotificationCenter.default.publisher(for: .tmwWatchWorkoutSaved)) { _ in
                Task { await viewModel.refresh() }
            }
            .sheet(isPresented: $showExportSheet) {
                if let url = try? container.persistenceController.exportAllDataAsJSON() {
                    ShareSheet(items: [url])
                }
            }
        }
    }

    private func exportJSON() {
        showExportSheet = true
    }

    private func exportCSV() {
        if (try? container.persistenceController.exportAllDataAsCSV()) != nil {
            showExportSheet = true
        }
    }
}

struct SectionPicker: View {
    @Binding var selected: AnalyticsViewModel.AnalyticsSection

    var body: some View {
        Picker("Section", selection: $selected) {
            ForEach(AnalyticsViewModel.AnalyticsSection.allCases) { section in
                Text(section.title).tag(section)
            }
        }
        .pickerStyle(.segmented)
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }
}
