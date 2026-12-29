#if !targetEnvironment(macCatalyst)
import ActivityKit
import Foundation

@available(iOS 16.1, *)
public struct WorkoutLiveActivityAttributes: ActivityAttributes {
    public static let contentStateType = ContentState.self

    public let workoutID: UUID
    public let workoutTitle: String
    public let disciplineSymbol: String
    public let startDate: Date

    public init(
        workoutID: UUID,
        workoutTitle: String,
        disciplineSymbol: String,
        startDate: Date
    ) {
        self.workoutID = workoutID
        self.workoutTitle = workoutTitle
        self.disciplineSymbol = disciplineSymbol
        self.startDate = startDate
    }

    public struct ContentState: Codable, Hashable {
        public var heartRateBPM: Int
        public var zoneNumber: Int
        public var zoneShortLabel: String
        public var zoneColorHex: String
        public var activeCalories: Int
        public var currentExerciseName: String
        public var setProgressLabel: String
        public var restEndDate: Date?
        public var isPaused: Bool
        public var isWatchConnected: Bool

        public init(
            heartRateBPM: Int,
            zoneNumber: Int,
            zoneShortLabel: String,
            zoneColorHex: String,
            activeCalories: Int,
            currentExerciseName: String,
            setProgressLabel: String,
            restEndDate: Date? = nil,
            isPaused: Bool = false,
            isWatchConnected: Bool = true
        ) {
            self.heartRateBPM = heartRateBPM
            self.zoneNumber = zoneNumber
            self.zoneShortLabel = zoneShortLabel
            self.zoneColorHex = zoneColorHex
            self.activeCalories = activeCalories
            self.currentExerciseName = currentExerciseName
            self.setProgressLabel = setProgressLabel
            self.restEndDate = restEndDate
            self.isPaused = isPaused
            self.isWatchConnected = isWatchConnected
        }

        public var hasActiveRest: Bool {
            restEndDate != nil && restEndDate! > Date()
        }
    }
}

#else
import Foundation

public struct WorkoutLiveActivityAttributes {
    public let workoutID: UUID
    public let workoutTitle: String
    public let disciplineSymbol: String
    public let startDate: Date

    public init(workoutID: UUID, workoutTitle: String, disciplineSymbol: String, startDate: Date) {
        self.workoutID = workoutID
        self.workoutTitle = workoutTitle
        self.disciplineSymbol = disciplineSymbol
        self.startDate = startDate
    }

    public struct ContentState: Codable, Hashable {
        public var heartRateBPM: Int
        public var zoneNumber: Int
        public var zoneShortLabel: String
        public var zoneColorHex: String
        public var activeCalories: Int
        public var currentExerciseName: String
        public var setProgressLabel: String
        public var restEndDate: Date?
        public var isPaused: Bool
        public var isWatchConnected: Bool

        public init(
            heartRateBPM: Int,
            zoneNumber: Int,
            zoneShortLabel: String,
            zoneColorHex: String,
            activeCalories: Int,
            currentExerciseName: String,
            setProgressLabel: String,
            restEndDate: Date? = nil,
            isPaused: Bool = false,
            isWatchConnected: Bool = true
        ) {
            self.heartRateBPM = heartRateBPM
            self.zoneNumber = zoneNumber
            self.zoneShortLabel = zoneShortLabel
            self.zoneColorHex = zoneColorHex
            self.activeCalories = activeCalories
            self.currentExerciseName = currentExerciseName
            self.setProgressLabel = setProgressLabel
            self.restEndDate = restEndDate
            self.isPaused = isPaused
            self.isWatchConnected = isWatchConnected
        }
    }
}
#endif
