import Foundation

public struct ProgressiveOverloadEngine {
    public let exerciseCatalog: [UUID: ExerciseDefinition]

    public init(exerciseCatalog: [UUID: ExerciseDefinition] = [:]) {
        self.exerciseCatalog = exerciseCatalog
    }

    public func directive(
        for exercise: ExerciseDefinition,
        from recentSessions: [CompletedWorkoutSession],
        todayHour: Int = 12
    ) -> ProgressionDirective? {
        let sessionsContainingExercise = recentSessions
            .filter { session in
                session.exerciseBlocks.contains { $0.exercise.id == exercise.id }
            }
            .sorted { $0.endDate > $1.endDate }

        let lastThreeSessions = Array(sessionsContainingExercise.prefix(3))
        guard lastThreeSessions.count >= 1 else { return nil }

        let mostRecentBlock = sessionsContainingExercise.first?.exerciseBlocks.first { $0.exercise.id == exercise.id }
        let mostRecentSets = mostRecentBlock?.sets.filter { !$0.isWarmup } ?? []
        let mostRecentCompleted = mostRecentSets.filter(\.isCompleted)
        guard !mostRecentCompleted.isEmpty else { return nil }

        let repsMetTarget = mostRecentCompleted.allSatisfy { $0.completedReps >= $0.targetReps }
        let repsWithOneLeft = mostRecentCompleted.allSatisfy { $0.completedReps < $0.targetReps && $0.completedReps >= $0.targetReps - 1 }
        let averageRPE = mostRecentCompleted.map(\.rpeResolved).reduce(0, +) / Double(mostRecentCompleted.count)

        let completedRepsMetMinAcrossTwoConsecutiveSessions = checkTwoConsecutiveSessionsMetMinimum(
            sessions: lastThreeSessions,
            exerciseID: exercise.id
        )

        let maxRepTarget = exercise.maximumRepTarget
        let minRepTarget = exercise.minimumRepTarget

        if repsMetTarget && averageRPE <= 8.5 {
            let overloadKg = isLowerBody(exercise) ? 5.0 : 2.5
            let newWeight = (mostRecentCompleted.first?.weightKg ?? 0) + overloadKg
            let newReps = max(minRepTarget, min(maxRepTarget, mostRecentCompleted.first?.targetReps ?? minRepTarget))
            return ProgressionDirective(
                recommendedWeightKg: newWeight,
                recommendedReps: newReps,
                rationaleBadge: formatOverloadBadge(overloadKg: overloadKg, reps: newReps, weight: newWeight),
                strategyType: .increaseLoad
            )
        }

        if !repsMetTarget && repsWithOneLeft && averageRPE <= 9.0 {
            let currentWeight = mostRecentCompleted.first?.weightKg ?? (mostRecentCompleted.first?.weightKg ?? 0)
            let newReps = min(maxRepTarget, (mostRecentCompleted.first?.completedReps ?? minRepTarget) + 1)
            return ProgressionDirective(
                recommendedWeightKg: currentWeight,
                recommendedReps: newReps,
                rationaleBadge: "+1 Rep Volume Push",
                strategyType: .increaseReps
            )
        }

        if completedRepsMetMinAcrossTwoConsecutiveSessions || averageRPE >= 9.5 {
            let currentWeight = mostRecentCompleted.first?.weightKg ?? (mostRecentCompleted.first?.weightKg ?? 0)
            let reducedWeight = currentWeight * 0.9
            return ProgressionDirective(
                recommendedWeightKg: reducedWeight,
                recommendedReps: minRepTarget,
                rationaleBadge: "Autoregulated Deload (-10%)",
                strategyType: .deloadRecovery
            )
        }

        let currentWeight = mostRecentCompleted.first?.weightKg ?? (mostRecentCompleted.first?.weightKg ?? 0)
        let targetReps = mostRecentCompleted.first?.targetReps ?? minRepTarget
        return ProgressionDirective(
            recommendedWeightKg: currentWeight,
            recommendedReps: targetReps,
            rationaleBadge: "Maintain & Consolidate",
            strategyType: .maintainConsolidate
        )
    }

    private func checkTwoConsecutiveSessionsMetMinimum(sessions: [CompletedWorkoutSession], exerciseID: UUID) -> Bool {
        let relevant = sessions.filter { session in
            session.exerciseBlocks.contains { $0.exercise.id == exerciseID }
        }
        guard relevant.count >= 2 else { return false }
        let lastTwo = Array(relevant.prefix(2))
        return lastTwo.allSatisfy { session in
            session.exerciseBlocks.first { $0.exercise.id == exerciseID }?.sets.filter { $0.isCompleted && !$0.isWarmup }.allSatisfy { $0.completedReps >= $0.targetReps } ?? false
        }
    }

    private func isLowerBody(_ exercise: ExerciseDefinition) -> Bool {
        [.quadriceps, .hamstrings, .glutes].contains(exercise.primaryMuscle)
    }

    private func formatOverloadBadge(overloadKg: Double, reps: Int, weight: Double) -> String {
        let kgStr = String(format: "%.1f kg", weight)
        return "+\(String(format: "%.1f", overloadKg)) kg Overload Ready • \(kgStr) × \(reps)"
    }
}

private extension ExerciseDefinition {
    func weightForIncrement(_ increment: Double, base: Double) -> Double {
        base + increment
    }
}

public extension CompletedWorkoutSession {
    var exerciseBlocksGroupedByExerciseID: [UUID: ExerciseLogBlock] {
        Dictionary(grouping: exerciseBlocks, by: { $0.exercise.id })
            .mapValues { blocks in
                blocks.reduce(ExerciseLogBlock(id: blocks.first!.id, exercise: blocks.first!.exercise, sets: [], aiProgressionRecommendation: nil, userNotes: "")) { result, block in
                    ExerciseLogBlock(
                        id: result.id,
                        exercise: result.exercise,
                        sets: result.sets + block.sets,
                        aiProgressionRecommendation: result.aiProgressionRecommendation,
                        userNotes: result.userNotes + (block.userNotes.isEmpty ? "" : "\n" + block.userNotes)
                    )
                }
            }
    }
}
