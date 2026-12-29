import Foundation
import SwiftUI

public enum HeartRateZone: Int, Codable, CaseIterable, Identifiable, Sendable {
    case zone1 = 1
    case zone2 = 2
    case zone3 = 3
    case zone4 = 4
    case zone5 = 5

    public var id: Int { rawValue }

    public var shortName: String {
        switch self {
        case .zone1: return "Z1 RECOVERY"
        case .zone2: return "Z2 AEROBIC"
        case .zone3: return "Z3 TEMPO"
        case .zone4: return "Z4 THRESHOLD"
        case .zone5: return "Z5 VO2 MAX"
        }
    }

    public var displayName: String {
        switch self {
        case .zone1: return "Zone 1 • Recovery"
        case .zone2: return "Zone 2 • Aerobic Base"
        case .zone3: return "Zone 3 • Tempo"
        case .zone4: return "Zone 4 • Threshold"
        case .zone5: return "Zone 5 • VO2 Max"
        }
    }

    public var color: ZoneColor {
        switch self {
        case .zone1: return .cyan
        case .zone2: return .emerald
        case .zone3: return .amber
        case .zone4: return .solarOrange
        case .zone5: return .crimson
        }
    }

    public var percentageBounds: ClosedRange<Double> {
        switch self {
        case .zone1: return 0.50...0.60
        case .zone2: return 0.60...0.70
        case .zone3: return 0.70...0.80
        case .zone4: return 0.80...0.90
        case .zone5: return 0.90...1.00
        }
    }

    public var coachingTagline: String {
        switch self {
        case .zone1: return "Easy conversational pace — promotes active blood flow and parasympathetic recovery."
        case .zone2: return "Optimal fat oxidation and mitochondrial density — sustain steady nasal breathing."
        case .zone3: return "Moderate aerobic power — controlled rhythmic effort."
        case .zone4: return "Lactate threshold — hard sustainable effort, push through muscular burn."
        case .zone5: return "Maximum anaerobic output — short all-out bursts only."
        }
    }
}

public struct ZoneColor {
    public let hex: String
    public let swiftUI: SwiftUI.Color
    public let uiColorHex: String

    public init(hex: String, swiftUI: SwiftUI.Color, uiColorHex: String) {
        self.hex = hex
        self.swiftUI = swiftUI
        self.uiColorHex = uiColorHex
    }

    public static let cyan = ZoneColor(
        hex: "#38BDF8",
        swiftUI: SwiftUI.Color(red: 0.22, green: 0.74, blue: 0.97),
        uiColorHex: "38BDF8"
    )

    public static let emerald = ZoneColor(
        hex: "#10B981",
        swiftUI: SwiftUI.Color(red: 0.06, green: 0.73, blue: 0.51),
        uiColorHex: "10B981"
    )

    public static let amber = ZoneColor(
        hex: "#F59E0B",
        swiftUI: SwiftUI.Color(red: 0.96, green: 0.62, blue: 0.04),
        uiColorHex: "F59E0B"
    )

    public static let solarOrange = ZoneColor(
        hex: "#F97316",
        swiftUI: SwiftUI.Color(red: 0.98, green: 0.45, blue: 0.09),
        uiColorHex: "F97316"
    )

    public static let crimson = ZoneColor(
        hex: "#EF4444",
        swiftUI: SwiftUI.Color(red: 0.94, green: 0.27, blue: 0.27),
        uiColorHex: "EF4444"
    )
}

public struct LiveTelemetryPacket: Codable, Hashable, Sendable {
    public let timestamp: Date
    public let heartRateBPM: Double
    public let activeKilocalories: Double
    public let elapsedSeconds: TimeInterval
    public let currentZone: HeartRateZone
    public let zoneFillProgress: Double
    public let cadenceStepsPerMinute: Double?
    public let distanceMeters: Double?
    public let watchBatteryLevel: Double?

    public init(
        timestamp: Date = Date(),
        heartRateBPM: Double,
        activeKilocalories: Double,
        elapsedSeconds: TimeInterval,
        currentZone: HeartRateZone,
        zoneFillProgress: Double,
        cadenceStepsPerMinute: Double? = nil,
        distanceMeters: Double? = nil,
        watchBatteryLevel: Double? = nil
    ) {
        self.timestamp = timestamp
        self.heartRateBPM = heartRateBPM
        self.activeKilocalories = activeKilocalories
        self.elapsedSeconds = elapsedSeconds
        self.currentZone = currentZone
        self.zoneFillProgress = zoneFillProgress
        self.cadenceStepsPerMinute = cadenceStepsPerMinute
        self.distanceMeters = distanceMeters
        self.watchBatteryLevel = watchBatteryLevel
    }
}

public enum ReadinessState: String, Codable, Sendable, Identifiable {
    case peakPrime
    case readyToTrain
    case moderateStrain
    case recoveryNeeded

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .peakPrime: return "Peak & Prime"
        case .readyToTrain: return "Ready to Train"
        case .moderateStrain: return "Moderate Strain"
        case .recoveryNeeded: return "Recovery Needed"
        }
    }

    public var descriptionText: String {
        switch self {
        case .peakPrime: return "Your body is fresh and primed to absorb high-quality training."
        case .readyToTrain: return "You are in a good position to train normally today."
        case .moderateStrain: return "Fatigue is accumulating. Consider a lighter session or a technical focus."
        case .recoveryNeeded: return "Prioritise sleep, mobility, and light activity before your next hard session."
        }
    }

    public static func state(for score: Int) -> ReadinessState {
        switch score {
        case 85...100: return .peakPrime
        case 65...84: return .readyToTrain
        case 45...64: return .moderateStrain
        default: return .recoveryNeeded
        }
    }
}

public struct DailyReadinessReport: Codable, Identifiable, Sendable {
    public let id: UUID
    public let date: Date
    public let overallScore: Int
    public let readinessState: ReadinessState
    public let latestHRVMilliseconds: Double
    public let baselineHRVMilliseconds: Double
    public let hrvPercentageDelta: Double
    public let latestRestingHeartRateBPM: Double
    public let baselineRestingHeartRateBPM: Double
    public let sleepDurationHours: Double
    public let restorativeSleepMinutes: Double
    public let acuteWorkloadTRIMP: Double
    public let chronicWorkloadTRIMP: Double
    public let acwrRatio: Double
    public let recommendedDiscipline: WorkoutDiscipline
    public let coachingHeadline: String
    public let coachingExplanation: String

    public init(
        id: UUID = UUID(),
        date: Date = Date(),
        overallScore: Int,
        readinessState: ReadinessState,
        latestHRVMilliseconds: Double,
        baselineHRVMilliseconds: Double,
        hrvPercentageDelta: Double,
        latestRestingHeartRateBPM: Double,
        baselineRestingHeartRateBPM: Double,
        sleepDurationHours: Double,
        restorativeSleepMinutes: Double,
        acuteWorkloadTRIMP: Double,
        chronicWorkloadTRIMP: Double,
        acwrRatio: Double,
        recommendedDiscipline: WorkoutDiscipline,
        coachingHeadline: String,
        coachingExplanation: String
    ) {
        self.id = id
        self.date = date
        self.overallScore = overallScore
        self.readinessState = readinessState
        self.latestHRVMilliseconds = latestHRVMilliseconds
        self.baselineHRVMilliseconds = baselineHRVMilliseconds
        self.hrvPercentageDelta = hrvPercentageDelta
        self.latestRestingHeartRateBPM = latestRestingHeartRateBPM
        self.baselineRestingHeartRateBPM = baselineRestingHeartRateBPM
        self.sleepDurationHours = sleepDurationHours
        self.restorativeSleepMinutes = restorativeSleepMinutes
        self.acuteWorkloadTRIMP = acuteWorkloadTRIMP
        self.chronicWorkloadTRIMP = chronicWorkloadTRIMP
        self.acwrRatio = acwrRatio
        self.recommendedDiscipline = recommendedDiscipline
        self.coachingHeadline = coachingHeadline
        self.coachingExplanation = coachingExplanation
    }
}

public struct MuscleRecoveryStatus: Codable, Identifiable, Sendable {
    public let muscle: MuscleGroup
    public let recoveryPercentage: Int
    public let hoursUntilFullRecovery: Int
    public let lastTrainedDate: Date?

    public var id: String { muscle.id }

    public var recoveryTier: MuscleRecoveryTier {
        switch recoveryPercentage {
        case 80...100: return .prime
        case 40...79: return .recharging
        default: return .fatigued
        }
    }
}

public enum MuscleRecoveryTier: String, Sendable {
    case prime
    case recharging
    case fatigued

    public var displayName: String {
        switch self {
        case .prime: return "Prime"
        case .recharging: return "Recharging"
        case .fatigued: return "Fatigued"
        }
    }
}

public struct MuscleRecoverySnapshot: Sendable {
    public let statuses: [MuscleRecoveryStatus]
    public let timestamp: Date

    public init(statuses: [MuscleRecoveryStatus], timestamp: Date = Date()) {
        self.statuses = statuses
        self.timestamp = timestamp
    }

    public func status(for muscle: MuscleGroup) -> MuscleRecoveryStatus? {
        statuses.first { $0.muscle == muscle }
    }
}
