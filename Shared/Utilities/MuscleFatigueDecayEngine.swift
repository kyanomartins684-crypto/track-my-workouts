import Foundation

public struct MuscleFatigueDecayEngine {
    private let considerationWindowHours: Double = 96.0
    private let secondaryMuscleWeight: Double = 0.45

    public init() {}

    public func snapshot(
        muscles: [MuscleGroup] = MuscleGroup.allCases,
        from sessions: [CompletedWorkoutSession],
        asOf date: Date = Date(),
        with exerciseCatalog: [UUID: ExerciseDefinition] = [:]
    ) -> MuscleRecoverySnapshot {
        var accumulators: [MuscleGroup: Accumulator] = [:]
        for muscle in muscles {
            accumulators[muscle] = Accumulator()
        }

        let windowStart = date.addingTimeInterval(-(considerationWindowHours * 3600.0))

        for session in sessions where session.endDate >= windowStart {
            for block in session.exerciseBlocks {
                let definition = exerciseCatalog[block.exercise.id] ?? block.exercise
                let workingSets = block.sets.filter { !$0.isWarmup && $0.isCompleted }
                guard !workingSets.isEmpty else { continue }

                let volume = workingSets.reduce(0.0) { $0 + $1.volumeLoadKg }
                let averageRPE = workingSets.reduce(0.0) { $0 + $1.rpeResolved } / Double(workingSets.count)
                let intensity = 0.5 + averageRPE / 20.0
                let ageHours = max(0.0, date.timeIntervalSince(session.endDate) / 3600.0)

                accumulators[definition.primaryMuscle]?.add(
                    load: volume * intensity,
                    ageHours: ageHours,
                    trainedAt: session.endDate
                )

                for secondary in definition.secondaryMuscles {
                    accumulators[secondary]?.add(
                        load: volume * intensity * secondaryMuscleWeight,
                        ageHours: ageHours,
                        trainedAt: session.endDate
                    )
                }
            }
        }

        let statuses = muscles.compactMap { muscle -> MuscleRecoveryStatus? in
            guard let accumulator = accumulators[muscle] else { return nil }
            return status(for: muscle, accumulator: accumulator)
        }

        return MuscleRecoverySnapshot(statuses: statuses, timestamp: date)
    }

    private func status(for muscle: MuscleGroup, accumulator: Accumulator) -> MuscleRecoveryStatus {
        let halfLifeHours = max(muscle.recoveryWindowHours / 2.0, 1.0)
        let decayConstant = log(2.0) / halfLifeHours

        let remainingFatigue = accumulator.entries.reduce(0.0) { partial, entry in
            partial + entry.load * exp(-decayConstant * entry.ageHours)
        }

        let peakLoad = accumulator.entries.map(\.load).max() ?? 0.0
        let saturationPoint = max(peakLoad * 2.0, 1.0)
        let fatigueFraction = min(max(remainingFatigue / saturationPoint, 0.0), 1.0)
        let recoveryPercentage = Int(((1.0 - fatigueFraction) * 100.0).rounded())

        let hoursUntilFullRecovery: Int
        if remainingFatigue > 0.001 && peakLoad > 0 {
            let targetFraction = min(1.0, remainingFatigue / saturationPoint)
            let currentFraction = max(targetFraction, 0.0001)
            let hours = log(targetFraction == 0 ? currentFraction : targetFraction) / -decayConstant
            hoursUntilFullRecovery = max(0, Int(hours.rounded(.up)))
        } else {
            hoursUntilFullRecovery = 0
        }

        return MuscleRecoveryStatus(
            muscle: muscle,
            recoveryPercentage: min(max(recoveryPercentage, 0), 100),
            hoursUntilFullRecovery: hoursUntilFullRecovery,
            lastTrainedDate: accumulator.lastTrainedDate
        )
    }

    private struct Entry {
        let load: Double
        let ageHours: Double
    }

    private struct Accumulator {
        var entries: [Entry] = []
        var lastTrainedDate: Date?

        mutating func add(load: Double, ageHours: Double, trainedAt date: Date) {
            guard load > 0 else { return }
            entries.append(Entry(load: load, ageHours: ageHours))
            if let existing = lastTrainedDate {
                if date > existing { lastTrainedDate = date }
            } else {
                lastTrainedDate = date
            }
        }
    }
}
