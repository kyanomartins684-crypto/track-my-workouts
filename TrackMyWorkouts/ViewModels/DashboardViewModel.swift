import Foundation
import SwiftUI
import WidgetKit

@MainActor
public final class DashboardViewModel: ObservableObject {
    public struct DailyBrief: Identifiable {
        public let id = UUID()
        public let score: Int
        public let state: ReadinessState
        public let hrvMs: Double
        public let rhrBPM: Double
        public let sleepHours: Double
        public let acwr: Double
        public let recommended: WorkoutDiscipline
        public let headline: String
        public let explanation: String
        public let workoutsThisWeek: Int
        public let trainingLoadToday: Double
        public let watchConnection: WatchConnectionSnapshot
    }

    @Published public private(set) var todaysBrief: DailyBrief?
    @Published public private(set) var recentSessions: [CompletedWorkoutSession] = []
    @Published public private(set) var isLoading = false
    @Published public private(set) var errorMessage: String?
    @Published public private(set) var healthDataNotice: String?

    private let container: AppDependencyContainer

    public init(container: AppDependencyContainer? = nil) {
        self.container = container ?? .shared
    }

    public func refresh() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let reports = try container.persistenceController.fetchRecentReadinessReports(limit: 1)
            let maxHR = container.maxHeartRate()
            let rhr = container.restingHeartRate()
            let hrvSeries = (try? await container.healthKitService.fetch30DayHRVSeries()) ?? []
            let rhrSeries = (try? await container.healthKitService.fetch30DayRestingHeartRateSeries()) ?? []
            let sleep = (try? await container.healthKitService.fetchLastNightSleepBreakdown())
                ?? (totalHours: 0.0, deepMinutes: 0.0, remMinutes: 0.0)
            let quickSessions = try container.persistenceController.fetchCompletedSessions(limit: 30)
            let recentTRIMP = quickSessions.map(\.trainingImpulseTRIMP)
            let watch = container.phoneConnectivityManager.currentSnapshot()

            let hasHealthData = !hrvSeries.isEmpty || !rhrSeries.isEmpty || sleep.totalHours > 0
            if hasHealthData {
                healthDataNotice = nil
            } else if !container.healthKitService.isHealthAvailable {
                healthDataNotice = "Apple Health is not available on this device. Readiness, heart rate and sleep stay empty."
            } else {
                healthDataNotice = "No health data yet. Allow Health access in Settings > Privacy & Security > Health > Track My Workouts."
            }

            let report: DailyReadinessReport?
            if let existing = reports.first {
                report = existing
            } else if hasHealthData {
                let todayDisciplines = container.storeKitManager.activeTier >= .elite
                    ? WorkoutDiscipline.allCases
                    : [.strengthHypertrophy, .zone2Endurance, .mobilityRecovery]
                report = container.readinessScoreEngine.generateDailyReport(
                    date: Date(),
                    hrvSeries: hrvSeries,
                    rhrSeries: rhrSeries,
                    sleepResult: sleep,
                    recentSessionTRIMP: recentTRIMP,
                    todayMaxHR: maxHR,
                    todayRestingHR: rhr,
                    preferredDisciplines: Array(todayDisciplines)
                )
            } else {
                report = nil
            }

            let weeklyCount = recentSessionsCountThisWeek(quickSessions)
            let trainingLoadToday = recentTRIMP.suffix(7).reduce(0, +)

            if let report = report {
                todaysBrief = DailyBrief(
                    score: report.overallScore,
                    state: report.readinessState,
                    hrvMs: report.latestHRVMilliseconds,
                    rhrBPM: report.latestRestingHeartRateBPM,
                    sleepHours: report.sleepDurationHours,
                    acwr: report.acwrRatio,
                    recommended: report.recommendedDiscipline,
                    headline: report.coachingHeadline,
                    explanation: report.coachingExplanation,
                    workoutsThisWeek: weeklyCount,
                    trainingLoadToday: trainingLoadToday,
                    watchConnection: watch
                )
                publishWidgetSnapshot(
                    report: report,
                    weeklyCount: weeklyCount,
                    hasHealthData: hasHealthData,
                    sessions: quickSessions
                )
            } else {
                todaysBrief = nil
                healthDataNotice = healthDataNotice ?? "No health data yet. Allow Health access in Settings > Privacy & Security > Health > Track My Workouts."
            }
            recentSessions = quickSessions
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    public func launchRecommendedWorkout() async -> Bool {
        guard let brief = todaysBrief else { return false }
        let routine = await container.workoutLibraryViewModel.fetchRecommendedRoutine(for: brief.recommended)
        return await container.activeWorkoutViewModel.startWorkout(
            routine: routine,
            discipline: brief.recommended,
            title: "\(brief.recommended.displayName) — Today"
        )
    }

    private func publishWidgetSnapshot(
        report: DailyReadinessReport,
        weeklyCount: Int,
        hasHealthData: Bool,
        sessions: [CompletedWorkoutSession]
    ) {
        let snapshot = WidgetSnapshot(
            readinessScore: report.overallScore,
            readinessStateRaw: report.readinessState.rawValue,
            hrvMs: report.latestHRVMilliseconds,
            restingHRBPM: report.latestRestingHeartRateBPM,
            sleepHours: report.sleepDurationHours,
            acwr: report.acwrRatio,
            recommendedDisciplineRaw: report.recommendedDiscipline.rawValue,
            workoutsThisWeek: weeklyCount,
            targetWeeklyWorkouts: container.targetWeeklyWorkouts(),
            lastSevenDays: lastSevenDayLoads(from: sessions),
            hasHealthData: hasHealthData
        )
        WidgetSnapshotStore.save(snapshot)
        WidgetCenter.shared.reloadAllTimelines()
    }

    private func lastSevenDayLoads(from sessions: [CompletedWorkoutSession]) -> [WidgetSnapshot.DayLoad] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        return (0..<7).reversed().compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today),
                  let nextDay = calendar.date(byAdding: .day, value: 1, to: day) else { return nil }
            let load = sessions
                .filter { $0.endDate >= day && $0.endDate < nextDay }
                .reduce(0.0) { $0 + $1.trainingImpulseTRIMP }
            return WidgetSnapshot.DayLoad(date: day, trimp: load)
        }
    }

    private func recentSessionsCountThisWeek(_ sessions: [CompletedWorkoutSession]) -> Int {
        let calendar = Calendar.current
        let now = Date()
        let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: now)) ?? now
        return sessions.filter { $0.endDate >= startOfWeek }.count
    }
}

extension PhoneConnectivityManager {
    func currentSnapshot() -> WatchConnectionSnapshot {
        WatchConnectionSnapshot(
            isPaired: isWatchPaired,
            isAppInstalled: isWatchAppInstalled,
            isReachable: isWatchReachable,
            lastSyncDate: lastWatchSyncDate,
            batteryPercentage: watchBatteryPercentage
        )
    }
}
