import Foundation
import HealthKit
import StoreKit

public enum WeightUnit: String, Codable, CaseIterable, Sendable, Identifiable {
    case kilograms = "kg"
    case pounds = "lbs"

    public var id: String { rawValue }

    public var conversionFactor: Double {
        switch self {
        case .kilograms: return 1.0
        case .pounds: return 2.20462
        }
    }

    public func format(_ weightInKg: Double) -> String {
        let value = convertFromKg(weightInKg)
        let unit = rawValue.uppercased()
        return String(format: "%.1f %@", value, unit)
    }

    public func convertFromKg(_ kg: Double) -> Double {
        kg * conversionFactor
    }

    public func convertToKg(_ value: Double) -> Double {
        value / conversionFactor
    }

    public static func preferred(_ unit: WeightUnit) -> WeightUnit {
        unit
    }
}

public enum WorkoutDiscipline: String, Codable, CaseIterable, Identifiable, Sendable {
    case strengthHypertrophy = "strengthHypertrophy"
    case powerStrength = "powerStrength"
    case hiitMetabolic = "hiitMetabolic"
    case zone2Endurance = "zone2Endurance"
    case thresholdCycling = "thresholdCycling"
    case mobilityRecovery = "mobilityRecovery"

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .strengthHypertrophy: return "Strength & Hypertrophy"
        case .powerStrength: return "Heavy Strength & Power"
        case .hiitMetabolic: return "HIIT & Metabolic Conditioning"
        case .zone2Endurance: return "Zone 2 Aerobic Base Run"
        case .thresholdCycling: return "Threshold Cycling & Erg"
        case .mobilityRecovery: return "Active Mobility & Recovery"
        }
    }

    public var systemImageName: String {
        switch self {
        case .strengthHypertrophy: return "dumbbell.fill"
        case .powerStrength: return "scalemass.fill"
        case .hiitMetabolic: return "flame.fill"
        case .zone2Endurance: return "figure.run"
        case .thresholdCycling: return "bicycle"
        case .mobilityRecovery: return "figure.mind.and.body"
        }
    }

    public var healthKitActivityType: HKWorkoutActivityType {
        switch self {
        case .strengthHypertrophy: return .traditionalStrengthTraining
        case .powerStrength: return .traditionalStrengthTraining
        case .hiitMetabolic: return .highIntensityIntervalTraining
        case .zone2Endurance: return .running
        case .thresholdCycling: return .cycling
        case .mobilityRecovery: return .flexibility
        }
    }

    public var targetZone: HeartRateZone {
        switch self {
        case .strengthHypertrophy, .powerStrength, .mobilityRecovery:
            return .zone2
        case .hiitMetabolic, .thresholdCycling:
            return .zone4
        case .zone2Endurance:
            return .zone2
        }
    }
}

public enum MuscleGroup: String, Codable, CaseIterable, Identifiable, Sendable {
    case chest
    case upperBack
    case lats
    case shoulders
    case biceps
    case triceps
    case forearms
    case core
    case quadriceps
    case hamstrings
    case glutes
    case calves
    case cardiovascular

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .chest: return "Chest"
        case .upperBack: return "Upper Back"
        case .lats: return "Lats"
        case .shoulders: return "Shoulders"
        case .biceps: return "Biceps"
        case .triceps: return "Triceps"
        case .forearms: return "Forearms"
        case .core: return "Core"
        case .quadriceps: return "Quadriceps"
        case .hamstrings: return "Hamstrings"
        case .glutes: return "Glutes"
        case .calves: return "Calves"
        case .cardiovascular: return "Cardiovascular"
        }
    }

    public var recoveryWindowHours: Double {
        switch self {
        case .quadriceps, .hamstrings, .glutes, .lats, .chest, .upperBack:
            return 72.0
        case .shoulders, .biceps, .triceps, .calves, .core, .forearms:
            return 48.0
        case .cardiovascular:
            return 24.0
        }
    }

    public var isAnterior: Bool {
        switch self {
        case .chest, .quadriceps, .biceps, .forearms, .core, .cardiovascular:
            return true
        case .upperBack, .lats, .shoulders, .triceps, .hamstrings, .glutes, .calves:
            return false
        }
    }

    public var anatomicalDisplayName: String {
        switch self {
        case .chest: return "Chest"
        case .upperBack: return "Upper Back"
        case .lats: return "Lats"
        case .shoulders: return "Shoulders"
        case .biceps: return "Biceps"
        case .triceps: return "Triceps"
        case .forearms: return "Forearms"
        case .core: return "Core"
        case .quadriceps: return "Quads"
        case .hamstrings: return "Hamstrings"
        case .glutes: return "Glutes"
        case .calves: return "Calves"
        case .cardiovascular: return "Heart & Lungs"
        }
    }
}

public enum EquipmentType: String, Codable, CaseIterable, Sendable, Identifiable {
    case barbell
    case dumbbell
    case kettlebell
    case cableMachine
    case plateLoadedMachine
    case bodyweight
    case pullUpBar
    case cardioErgometer

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .barbell: return "Barbell"
        case .dumbbell: return "Dumbbell"
        case .kettlebell: return "Kettlebell"
        case .cableMachine: return "Cable Machine"
        case .plateLoadedMachine: return "Plate-Loaded Machine"
        case .bodyweight: return "Bodyweight"
        case .pullUpBar: return "Pull-Up Bar"
        case .cardioErgometer: return "Cardio Ergometer"
        }
    }

    public var systemImageName: String {
        switch self {
        case .barbell: return "scalemass.fill"
        case .dumbbell: return "dumbbell.fill"
        case .kettlebell: return "figure.cooldown"
        case .cableMachine: return "cablecar.fill"
        case .plateLoadedMachine: return "gearshape.fill"
        case .bodyweight: return "figure.flexibility"
        case .pullUpBar: return "barbell"
        case .cardioErgometer: return "heart.fill"
        }
    }
}

public struct ExerciseDefinition: Codable, Identifiable, Hashable, Sendable {
    public let id: UUID
    public let name: String
    public let primaryMuscle: MuscleGroup
    public let secondaryMuscles: [MuscleGroup]
    public let equipment: EquipmentType
    public let defaultRestSeconds: Int
    public let isCompound: Bool
    public let minimumRepTarget: Int
    public let maximumRepTarget: Int
    public let coachingFormCue: String
    public let requiredTier: SubscriptionTier

    public init(
        id: UUID,
        name: String,
        primaryMuscle: MuscleGroup,
        secondaryMuscles: [MuscleGroup],
        equipment: EquipmentType,
        defaultRestSeconds: Int,
        isCompound: Bool,
        minimumRepTarget: Int,
        maximumRepTarget: Int,
        coachingFormCue: String,
        requiredTier: SubscriptionTier
    ) {
        self.id = id
        self.name = name
        self.primaryMuscle = primaryMuscle
        self.secondaryMuscles = secondaryMuscles
        self.equipment = equipment
        self.defaultRestSeconds = defaultRestSeconds
        self.isCompound = isCompound
        self.minimumRepTarget = minimumRepTarget
        self.maximumRepTarget = maximumRepTarget
        self.coachingFormCue = coachingFormCue
        self.requiredTier = requiredTier
    }

    public static func == (lhs: ExerciseDefinition, rhs: ExerciseDefinition) -> Bool {
        lhs.id == rhs.id
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

public struct WorkoutSetEntry: Codable, Identifiable, Hashable, Sendable {
    public let id: UUID
    public var setNumber: Int
    public var targetReps: Int
    public var completedReps: Int
    public var weightKg: Double
    public var rpe: Double
    public var isWarmup: Bool
    public var isCompleted: Bool
    public var completedAt: Date?

    public init(
        id: UUID = UUID(),
        setNumber: Int,
        targetReps: Int,
        completedReps: Int = 0,
        weightKg: Double,
        rpe: Double = 0.0,
        isWarmup: Bool = false,
        isCompleted: Bool = false,
        completedAt: Date? = nil
    ) {
        self.id = id
        self.setNumber = setNumber
        self.targetReps = targetReps
        self.completedReps = completedReps
        self.weightKg = weightKg
        self.rpe = rpe
        self.isWarmup = isWarmup
        self.isCompleted = isCompleted
        self.completedAt = completedAt
    }

    public var volumeLoadKg: Double {
        guard !isWarmup && isCompleted else { return 0.0 }
        return weightKg * Double(completedReps)
    }

    public var estimatedOneRepMaxKg: Double {
        guard completedReps > 1 else { return weightKg }
        let r = Double(completedReps)
        return weightKg * (1 + r / 30.0)
    }

    public var rpeResolved: Double {
        rpe > 0 ? rpe : 7.5
    }
}

public struct ExerciseLogBlock: Codable, Identifiable, Hashable, Sendable {
    public let id: UUID
    public var exercise: ExerciseDefinition
    public var sets: [WorkoutSetEntry]
    public var aiProgressionRecommendation: ProgressionDirective?
    public var userNotes: String

    public init(
        id: UUID = UUID(),
        exercise: ExerciseDefinition,
        sets: [WorkoutSetEntry],
        aiProgressionRecommendation: ProgressionDirective? = nil,
        userNotes: String = ""
    ) {
        self.id = id
        self.exercise = exercise
        self.sets = sets
        self.aiProgressionRecommendation = aiProgressionRecommendation
        self.userNotes = userNotes
    }

    public var totalWorkingVolumeKg: Double {
        sets.reduce(0.0) { $0 + $1.volumeLoadKg }
    }

    public var completedSetsCount: Int {
        sets.filter(\.isCompleted).count
    }

    public var bestEstimated1RMKg: Double {
        sets.compactMap(\.estimatedOneRepMaxKg).max() ?? 0
    }
}

public struct WorkoutRoutineTemplate: Codable, Identifiable, Hashable, Sendable {
    public let id: UUID
    public var name: String
    public var subtitle: String
    public var discipline: WorkoutDiscipline
    public var estimatedDurationMinutes: Int
    public var exercises: [ExerciseLogBlock]
    public var requiredTier: SubscriptionTier
    public var isSystemPreset: Bool

    public init(
        id: UUID = UUID(),
        name: String,
        subtitle: String,
        discipline: WorkoutDiscipline,
        estimatedDurationMinutes: Int,
        exercises: [ExerciseLogBlock],
        requiredTier: SubscriptionTier,
        isSystemPreset: Bool
    ) {
        self.id = id
        self.name = name
        self.subtitle = subtitle
        self.discipline = discipline
        self.estimatedDurationMinutes = estimatedDurationMinutes
        self.exercises = exercises
        self.requiredTier = requiredTier
        self.isSystemPreset = isSystemPreset
    }
}

public struct CompletedWorkoutSession: Codable, Identifiable, Hashable, Sendable {
    public let id: UUID
    public let routineTemplateID: UUID?
    public var title: String
    public var discipline: WorkoutDiscipline
    public var startDate: Date
    public var endDate: Date
    public var durationSeconds: TimeInterval
    public var exerciseBlocks: [ExerciseLogBlock]
    public var averageHeartRateBPM: Double
    public var peakHeartRateBPM: Double
    public var activeEnergyKcal: Double
    public var totalVolumeKg: Double
    public var trainingImpulseTRIMP: Double
    public var zoneDurationsSeconds: [Int: TimeInterval]
    public var recordedWithAppleWatch: Bool
    public var healthKitWorkoutUUID: UUID?

    public init(
        id: UUID = UUID(),
        routineTemplateID: UUID? = nil,
        title: String,
        discipline: WorkoutDiscipline,
        startDate: Date,
        endDate: Date,
        durationSeconds: TimeInterval,
        exerciseBlocks: [ExerciseLogBlock],
        averageHeartRateBPM: Double,
        peakHeartRateBPM: Double,
        activeEnergyKcal: Double,
        totalVolumeKg: Double,
        trainingImpulseTRIMP: Double,
        zoneDurationsSeconds: [Int: TimeInterval] = [:],
        recordedWithAppleWatch: Bool = false,
        healthKitWorkoutUUID: UUID? = nil
    ) {
        self.id = id
        self.routineTemplateID = routineTemplateID
        self.title = title
        self.discipline = discipline
        self.startDate = startDate
        self.endDate = endDate
        self.durationSeconds = durationSeconds
        self.exerciseBlocks = exerciseBlocks
        self.averageHeartRateBPM = averageHeartRateBPM
        self.peakHeartRateBPM = peakHeartRateBPM
        self.activeEnergyKcal = activeEnergyKcal
        self.totalVolumeKg = totalVolumeKg
        self.trainingImpulseTRIMP = trainingImpulseTRIMP
        self.zoneDurationsSeconds = zoneDurationsSeconds
        self.recordedWithAppleWatch = recordedWithAppleWatch
        self.healthKitWorkoutUUID = healthKitWorkoutUUID
    }

    public var totalSetsCompleted: Int {
        exerciseBlocks.reduce(0) { $0 + $1.completedSetsCount }
    }
}

public enum ProgressionStrategy: String, Codable, Sendable, Identifiable {
    case increaseLoad
    case increaseReps
    case maintainConsolidate
    case deloadRecovery

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .increaseLoad: return "Increase Load"
        case .increaseReps: return "Increase Reps"
        case .maintainConsolidate: return "Maintain & Consolidate"
        case .deloadRecovery: return "Deload Recovery"
        }
    }
}

public struct ProgressionDirective: Codable, Sendable, Identifiable, Hashable {
    public let id: UUID
    public let recommendedWeightKg: Double
    public let recommendedReps: Int
    public let rationaleBadge: String
    public let strategyType: ProgressionStrategy

    public init(
        id: UUID = UUID(),
        recommendedWeightKg: Double,
        recommendedReps: Int,
        rationaleBadge: String,
        strategyType: ProgressionStrategy
    ) {
        self.id = id
        self.recommendedWeightKg = recommendedWeightKg
        self.recommendedReps = recommendedReps
        self.rationaleBadge = rationaleBadge
        self.strategyType = strategyType
    }
}
