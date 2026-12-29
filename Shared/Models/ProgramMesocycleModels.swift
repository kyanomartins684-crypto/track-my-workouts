import Foundation

public enum PeriodizationGoal: String, Codable, CaseIterable, Sendable, Identifiable {
    case hypertrophyAccumulation
    case maximalStrengthPeaking
    case hybridEnduranceStrength
    case athleticMetabolicCut

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .hypertrophyAccumulation: return "Hypertrophy Accumulation"
        case .maximalStrengthPeaking: return "Maximal Strength Peaking"
        case .hybridEnduranceStrength: return "Hybrid Endurance & Strength"
        case .athleticMetabolicCut: return "Athletic Metabolic Cut"
        }
    }

    public var descriptionText: String {
        switch self {
        case .hypertrophyAccumulation:
            return "Volume-first block that builds muscle and work capacity across the week."
        case .maximalStrengthPeaking:
            return "Heavy, low-rep peaking block designed to express true strength on the platform."
        case .hybridEnduranceStrength:
            return "Priority on strength expression balanced with aerobic requirements."
        case .athleticMetabolicCut:
            return "Metabolic and interval density block for athletic conditioning."
        }
    }

    public var primaryDiscipline: WorkoutDiscipline {
        switch self {
        case .hypertrophyAccumulation: return .strengthHypertrophy
        case .maximalStrengthPeaking: return .powerStrength
        case .hybridEnduranceStrength: return .zone2Endurance
        case .athleticMetabolicCut: return .hiitMetabolic
        }
    }
}

public struct MesocycleWeekPlan: Codable, Identifiable, Hashable, Sendable {
    public let id: UUID
    public let weekNumber: Int
    public let phaseLabel: String
    public let targetRPECeiling: Double
    public let volumeMultiplier: Double
    public let scheduledRoutines: [WorkoutRoutineTemplate]

    public init(
        id: UUID = UUID(),
        weekNumber: Int,
        phaseLabel: String,
        targetRPECeiling: Double,
        volumeMultiplier: Double,
        scheduledRoutines: [WorkoutRoutineTemplate]
    ) {
        self.id = id
        self.weekNumber = weekNumber
        self.phaseLabel = phaseLabel
        self.targetRPECeiling = targetRPECeiling
        self.volumeMultiplier = volumeMultiplier
        self.scheduledRoutines = scheduledRoutines
    }
}

public struct TrainingMesocycleProgram: Codable, Identifiable, Hashable, Sendable {
    public let id: UUID
    public let title: String
    public let description: String
    public let goal: PeriodizationGoal
    public let durationWeeks: Int
    public let weeks: [MesocycleWeekPlan]
    public let requiredTier: SubscriptionTier

    public init(
        id: UUID = UUID(),
        title: String,
        description: String,
        goal: PeriodizationGoal,
        durationWeeks: Int,
        weeks: [MesocycleWeekPlan],
        requiredTier: SubscriptionTier
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.goal = goal
        self.durationWeeks = durationWeeks
        self.weeks = weeks
        self.requiredTier = requiredTier
    }
}
