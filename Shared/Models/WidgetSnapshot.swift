import Foundation

/// A small summary of the latest training state.
/// The app writes it to the shared App Group container. Home screen widgets read it.
public struct WidgetSnapshot: Codable, Equatable, Sendable {
    public struct DayLoad: Codable, Equatable, Sendable, Identifiable {
        public let date: Date
        public let trimp: Double

        public var id: Date { date }

        public init(date: Date, trimp: Double) {
            self.date = date
            self.trimp = trimp
        }
    }

    public var readinessScore: Int
    public var readinessStateRaw: String
    public var hrvMs: Double
    public var restingHRBPM: Double
    public var sleepHours: Double
    public var acwr: Double
    public var recommendedDisciplineRaw: String
    public var workoutsThisWeek: Int
    public var targetWeeklyWorkouts: Int
    public var lastSevenDays: [DayLoad]
    public var hasHealthData: Bool
    public var updatedAt: Date

    public init(
        readinessScore: Int,
        readinessStateRaw: String,
        hrvMs: Double,
        restingHRBPM: Double,
        sleepHours: Double,
        acwr: Double,
        recommendedDisciplineRaw: String,
        workoutsThisWeek: Int,
        targetWeeklyWorkouts: Int,
        lastSevenDays: [DayLoad],
        hasHealthData: Bool,
        updatedAt: Date = Date()
    ) {
        self.readinessScore = readinessScore
        self.readinessStateRaw = readinessStateRaw
        self.hrvMs = hrvMs
        self.restingHRBPM = restingHRBPM
        self.sleepHours = sleepHours
        self.acwr = acwr
        self.recommendedDisciplineRaw = recommendedDisciplineRaw
        self.workoutsThisWeek = workoutsThisWeek
        self.targetWeeklyWorkouts = targetWeeklyWorkouts
        self.lastSevenDays = lastSevenDays
        self.hasHealthData = hasHealthData
        self.updatedAt = updatedAt
    }

    public var readinessState: ReadinessState {
        ReadinessState(rawValue: readinessStateRaw) ?? .moderateStrain
    }

    public var recommendedDiscipline: WorkoutDiscipline {
        WorkoutDiscipline(rawValue: recommendedDisciplineRaw) ?? .strengthHypertrophy
    }

    public var weeklyGoalProgress: Double {
        guard targetWeeklyWorkouts > 0 else { return 0 }
        return min(Double(workoutsThisWeek) / Double(targetWeeklyWorkouts), 1.0)
    }
}

/// Reads and writes the widget summary in the shared App Group container.
public enum WidgetSnapshotStore {
    public static let storageKey = "tmw_widget_snapshot_v1"

    private static var defaults: UserDefaults? {
        UserDefaults(suiteName: AppIdentifiers.appGroupID)
    }

    public static func save(_ snapshot: WidgetSnapshot) {
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        defaults?.set(data, forKey: storageKey)
    }

    public static func load() -> WidgetSnapshot? {
        guard let data = defaults?.data(forKey: storageKey) else { return nil }
        return try? JSONDecoder().decode(WidgetSnapshot.self, from: data)
    }

    /// Used only for widget previews and the widget gallery. It contains no fake
    /// health numbers, so widgets show their empty state until real data arrives.
    public static let placeholder = WidgetSnapshot(
        readinessScore: 0,
        readinessStateRaw: ReadinessState.readyToTrain.rawValue,
        hrvMs: 0,
        restingHRBPM: 0,
        sleepHours: 0,
        acwr: 0,
        recommendedDisciplineRaw: WorkoutDiscipline.strengthHypertrophy.rawValue,
        workoutsThisWeek: 0,
        targetWeeklyWorkouts: 4,
        lastSevenDays: [],
        hasHealthData: false,
        updatedAt: Date()
    )
}
