import Foundation
import SwiftUI

@MainActor
public final class AnalyticsViewModel: ObservableObject {
    public enum AnalyticsSection: String, CaseIterable, Identifiable {
        case biometrics
        case recovery
        case history

        public var id: String { rawValue }

        public var title: String {
            switch self {
            case .biometrics: return "Biometrics"
            case .recovery: return "Recovery"
            case .history: return "History"
            }
        }
    }

    @Published public var selectedSection: AnalyticsSection = .biometrics
    @Published public private(set) var readinessReports: [DailyReadinessReport] = []
    @Published public private(set) var recentSessions: [CompletedWorkoutSession] = []
    @Published public private(set) var muscleRecoverySnapshot: MuscleRecoverySnapshot?
    @Published public private(set) var isLoading = false
    @Published public private(set) var errorMessage: String?

    private let container: AppDependencyContainer

    public init(container: AppDependencyContainer? = nil) {
        self.container = container ?? .shared
    }

    public func refresh() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            readinessReports = try container.persistenceController.fetchRecentReadinessReports(limit: 500)
            recentSessions = try container.persistenceController.fetchCompletedSessions(limit: 100)
            let sessions = try container.persistenceController.fetchCompletedSessions(limit: 200)
            let catalog = DefaultExerciseCatalog.allExercises(for: container.subscriptionTier())
                .reduce(into: [:]) { $0[$1.id] = $1 }
            muscleRecoverySnapshot = container.muscleFatigueDecayEngine.snapshot(
                muscles: MuscleGroup.allCases,
                from: sessions,
                asOf: Date(),
                with: catalog
            )
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    public func hrvSeries() -> [(date: Date, sdnnMs: Double)] {
        readinessReports
            .sorted(by: { $0.date < $1.date })
            .map { (date: $0.date, sdnnMs: $0.latestHRVMilliseconds) }
    }

    public func rhrSeries() -> [(date: Date, bpm: Double)] {
        readinessReports
            .sorted(by: { $0.date < $1.date })
            .map { (date: $0.date, bpm: $0.latestRestingHeartRateBPM) }
    }

    public func weeklyTrainingLoadSeries() -> [(date: Date, trimp: Double)] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: recentSessions) { session in
            calendar.dateInterval(of: .weekOfYear, for: session.endDate)?.start ?? session.endDate
        }
        return grouped.map { (date: $0.key, trimp: $0.value.reduce(0.0) { $0 + $1.trainingImpulseTRIMP }) }
            .sorted(by: { $0.date < $1.date })
            .suffix(8)
            .map { $0 }
    }

    public func weeklyVolumeSeries() -> [(date: Date, volumeKg: Double)] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: recentSessions) { session in
            calendar.dateInterval(of: .weekOfYear, for: session.endDate)?.start ?? session.endDate
        }
        return grouped.map { (date: $0.key, volumeKg: $0.value.reduce(0.0) { $0 + $1.totalVolumeKg }) }
            .sorted(by: { $0.date < $1.date })
            .suffix(8)
            .map { $0 }
    }

    public func averageWeeklyTRIMP() -> Double {
        guard !weeklyTrainingLoadSeries().isEmpty else { return 0 }
        return weeklyTrainingLoadSeries().reduce(0.0) { $0 + $1.trimp } / Double(weeklyTrainingLoadSeries().count)
    }

    public func totalVolumeThisMonth() -> Double {
        let calendar = Calendar.current
        let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: Date())) ?? Date()
        return recentSessions.filter { $0.endDate >= startOfMonth }.reduce(0.0) { $0 + $1.totalVolumeKg }
    }
}
