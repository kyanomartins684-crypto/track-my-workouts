import Foundation
import SwiftUI

@MainActor
public final class AppDependencyContainer: ObservableObject {
    public static let shared = AppDependencyContainer()

    public let storeKitManager = StoreKitManager.shared
    public let healthKitService = HealthKitService.shared
    public let persistenceController = PersistenceController.shared
    public let phoneConnectivityManager = PhoneConnectivityManager.shared
    public let liveActivityCoordinator = LiveActivityCoordinator.shared
    public let hapticAndSoundCoach = HapticAndSoundCoach.shared

    public lazy var readinessScoreEngine = ReadinessScoreEngine()
    public lazy var muscleFatigueDecayEngine = MuscleFatigueDecayEngine()
    public lazy var progressiveOverloadEngine = ProgressiveOverloadEngine(
        exerciseCatalog: DefaultExerciseCatalog.allExercises(for: storeKitManager.activeTier)
            .reduce(into: [:]) { $0[$1.id] = $1 }
    )

    public lazy var workoutLibraryViewModel = WorkoutLibraryViewModel(container: self)
    public lazy var activeWorkoutViewModel = ActiveWorkoutViewModel(container: self)
    public lazy var dashboardViewModel = DashboardViewModel(container: self)
    public lazy var analyticsViewModel = AnalyticsViewModel(container: self)
    public lazy var paywallViewModel = PaywallViewModel(container: self)

    public var sharedDefaults: UserDefaults? {
        UserDefaults(suiteName: AppIdentifiers.appGroupID)
    }

    private var watchActionsTask: Task<Void, Never>?

    private init() {}

    /// Saves workouts that finish on the Apple Watch so they appear on the phone.
    public func startWatchWorkoutSync() {
        guard watchActionsTask == nil else { return }
        watchActionsTask = Task { [weak self] in
            guard let self = self else { return }
            for await action in self.phoneConnectivityManager.incomingActions {
                switch action {
                case .workoutFinishedPayload(let session):
                    self.persistWatchSession(session)
                default:
                    break
                }
            }
        }
    }

    private func persistWatchSession(_ session: CompletedWorkoutSession) {
        let existing = (try? persistenceController.fetchCompletedSessions(limit: 100)) ?? []
        guard !existing.contains(where: { $0.id == session.id }) else { return }
        Task { [weak self] in
            guard let self = self else { return }
            _ = try? await self.persistenceController.saveCompletedSession(session)
            NotificationCenter.default.post(name: .tmwWatchWorkoutSaved, object: nil)
            await self.dashboardViewModel.refresh()
        }
    }

    public func maxHeartRate() -> Double {
        healthKitService.fetchBiologicalMaxHeartRate()
    }

    public func restingHeartRate() -> Double? {
        healthKitService.fetchLatestRestingHeartRate() ?? sharedDefaults?.double(forKey: AppIdentifiers.SharedStorageKeys.userRestingHeartRate.rawValue)
    }

    public func preferredWeightUnit() -> WeightUnit {
        guard let raw = sharedDefaults?.string(forKey: AppIdentifiers.SharedStorageKeys.preferredWeightUnit.rawValue),
              let unit = WeightUnit(rawValue: raw) else {
            return .kilograms
        }
        return unit
    }

    public func trainingGoal() -> TrainingGoal {
        guard let raw = sharedDefaults?.string(forKey: AppIdentifiers.SharedStorageKeys.trainingGoal.rawValue),
              let goal = TrainingGoal(rawValue: raw) else {
            return .generalFitness
        }
        return goal
    }

    public func experienceLevel() -> ExperienceLevel {
        guard let raw = sharedDefaults?.string(forKey: AppIdentifiers.SharedStorageKeys.experienceLevel.rawValue),
              let level = ExperienceLevel(rawValue: raw) else {
            return .beginner
        }
        return level
    }

    public func targetWeeklyWorkouts() -> Int {
        let value = sharedDefaults?.integer(forKey: AppIdentifiers.SharedStorageKeys.targetWeeklyWorkouts.rawValue) ?? 0
        return value > 0 ? value : 4
    }

    public func defaultRestTimerSeconds() -> Int {
        let raw = sharedDefaults?.integer(forKey: AppIdentifiers.SharedStorageKeys.defaultRestTimerSeconds.rawValue) ?? 0
        if raw > 0 { return raw }
        return Theme.defaultRestTimerSeconds
    }

    public func subscriptionTier() -> SubscriptionTier {
        storeKitManager.activeTier
    }

    public func isFeatureUnlocked(_ tier: SubscriptionTier) -> Bool {
        storeKitManager.isFeatureUnlocked(tier)
    }

    public func startup() async {
        await storeKitManager.loadStoreProducts()
        await storeKitManager.refreshEntitlements()
        _ = try? await healthKitService.requestPermissions()
        storeKitManager.startTransactionObserver()
        phoneConnectivityManager.activateSession()
        startWatchWorkoutSync()
        hapticAndSoundCoach.applyUserPreferences(sharedDefaults: sharedDefaults)
    }
}

extension Notification.Name {
    static let tmwWatchWorkoutSaved = Notification.Name("tmwWatchWorkoutSaved")
}
