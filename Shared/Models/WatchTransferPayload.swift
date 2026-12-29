import Foundation

public struct WatchWireEnvelope: Codable, Sendable {
    public let protocolVersion: Int
    public let packetID: UUID
    public let createdAt: Date
    public let action: WatchWireAction

    public init(
        protocolVersion: Int = 1,
        packetID: UUID = UUID(),
        createdAt: Date = Date(),
        action: WatchWireAction
    ) {
        self.protocolVersion = protocolVersion
        self.packetID = packetID
        self.createdAt = createdAt
        self.action = action
    }
}

public enum WatchWireAction: Codable, Sendable {
    case phoneInitiatedWorkoutStart(
        workoutID: UUID,
        title: String,
        discipline: WorkoutDiscipline,
        targetZone: HeartRateZone,
        maxHeartRate: Double,
        restingHeartRate: Double?,
        activeExerciseName: String,
        activeSetLabel: String
    )
    case watchInitiatedWorkoutStart(
        workoutID: UUID,
        title: String,
        discipline: WorkoutDiscipline,
        startDate: Date
    )
    case telemetryStreamUpdate(packet: LiveTelemetryPacket)
    case workoutStateChanged(isPaused: Bool, elapsedSeconds: TimeInterval)
    case activeExerciseSetUpdated(
        exerciseName: String,
        setNumber: Int,
        totalSets: Int,
        targetReps: Int,
        weightDisplay: String
    )
    case restTimerSynchronized(
        remainingSeconds: Int,
        totalDurationSeconds: Int,
        isRunning: Bool
    )
    case watchLoggedSetCompletion(
        exerciseBlockID: UUID,
        setEntryID: UUID,
        completedReps: Int,
        weightKg: Double,
        rpe: Double
    )
    case triggerZoneDriftHaptic(
        targetZone: HeartRateZone,
        actualZone: HeartRateZone,
        cue: String
    )
    case workoutFinishedPayload(completedSession: CompletedWorkoutSession)
    case entitlementAndProfileSync(
        tier: SubscriptionTier,
        maxHeartRate: Double,
        restingHeartRate: Double?,
        weightUnit: WeightUnit
    )

    public var hasHighPriorityLatency: Bool {
        switch self {
        case .telemetryStreamUpdate,
             .workoutStateChanged,
             .activeExerciseSetUpdated,
             .restTimerSynchronized,
             .triggerZoneDriftHaptic,
             .watchLoggedSetCompletion:
            return true
        default:
            return false
        }
    }
}

public extension WatchWireAction {
    var workoutID: UUID? {
        switch self {
        case .phoneInitiatedWorkoutStart(let workoutID, _, _, _, _, _, _, _):
            return workoutID
        case .watchInitiatedWorkoutStart(let workoutID, _, _, _):
            return workoutID
        default:
            return nil
        }
    }

    var handoverPayload: CompletedWorkoutSession? {
        switch self {
        case .workoutFinishedPayload(let session):
            return session
        default:
            return nil
        }
    }
}

public enum WatchConnectionQuality: Sendable {
    case unknown
    case pairedButNotReachable
    case reachable
    case appNotInstalled
}

public struct WatchConnectionSnapshot: Sendable {
    public let isPaired: Bool
    public let isAppInstalled: Bool
    public let isReachable: Bool
    public let lastSyncDate: Date?
    public let batteryPercentage: Int?
    public let quality: WatchConnectionQuality

    public init(
        isPaired: Bool,
        isAppInstalled: Bool,
        isReachable: Bool,
        lastSyncDate: Date?,
        batteryPercentage: Int?
    ) {
        self.isPaired = isPaired
        self.isAppInstalled = isAppInstalled
        self.isReachable = isReachable
        self.lastSyncDate = lastSyncDate
        self.batteryPercentage = batteryPercentage
        switch (isPaired, isAppInstalled, isReachable) {
        case (true, true, true):
            self.quality = .reachable
        case (true, false, _):
            self.quality = .appNotInstalled
        case (true, true, false):
            self.quality = .pairedButNotReachable
        default:
            self.quality = .unknown
        }
    }
}

public extension WatchWireEnvelope {
    static let transferKey = "tmw_wire_envelope_v1"
    static let applicationContextKey = "tmw_application_context_v1"
}
