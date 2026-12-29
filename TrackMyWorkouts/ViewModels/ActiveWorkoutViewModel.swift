import Foundation
import SwiftUI

@MainActor
public final class ActiveWorkoutViewModel: ObservableObject {
    public enum WorkoutPhase: String {
        case idle
        case active
        case resting
        case complete
    }

    @Published public private(set) var phase: WorkoutPhase = .idle
    @Published public private(set) var workoutID: UUID?
    @Published public private(set) var workoutTitle: String = ""
    @Published public private(set) var discipline: WorkoutDiscipline = .strengthHypertrophy
    @Published public private(set) var startDate: Date = Date()
    @Published public private(set) var elapsedSeconds: TimeInterval = 0
    @Published public private(set) var currentBPM: Double = 0
    @Published public private(set) var averageBPM: Double = 0
    @Published public private(set) var peakBPM: Double = 0
    @Published public private(set) var activeKcal: Double = 0
    @Published public private(set) var currentZone: HeartRateZone = .zone1
    @Published public private(set) var zoneDurations: [Int: TimeInterval] = [1: 0, 2: 0, 3: 0, 4: 0, 5: 0]
    @Published public var exerciseBlocks: [ExerciseLogBlock] = []
    @Published public private(set) var activeExerciseIndex: Int = 0
    @Published public private(set) var activeSetIndex: Int = 0
    @Published public private(set) var currentExerciseName: String = ""
    @Published public private(set) var currentSetLabel: String = ""
    @Published public private(set) var restTimerEndDate: Date?
    @Published public private(set) var restTimerTotalSeconds: Int = 90
    @Published public private(set) var isWatchConnected: Bool = false
    @Published public private(set) var isPaused: Bool = false

    @Published public var totalVolumeKg: Double = 0
    @Published public var newEstimated1RMs: [UUID: Double] = [:]

    private let container: AppDependencyContainer
    private var elapsedTask: Task<Void, Never>?
    private var telemetryTask: Task<Void, Never>?
    private var restTask: Task<Void, Never>?
    private var lastZone: HeartRateZone = .zone1
    private var secondsOutsideTargetZone: TimeInterval = 0
    private var beatCount = 0

    public init(container: AppDependencyContainer? = nil) {
        self.container = container ?? .shared
    }

    // MARK: - Lifecycle

    public func startWorkout(routine: WorkoutRoutineTemplate?, discipline: WorkoutDiscipline, title: String) async -> Bool {
        let started = prepareWorkout(routine: routine, discipline: discipline, title: title)
        guard started else { return false }

        if #available(iOS 16.2, *),
           container.liveActivityCoordinator.evaluateStartConditions(tier: container.subscriptionTier()),
           let first = exerciseBlocks.first?.exercise {
            await launchLiveActivity(for: discipline, title: title, initialExercise: first)
        }
        return true
    }

    public func startWorkoutStandalone(title: String, discipline: WorkoutDiscipline, exercise: ExerciseDefinition) async -> Bool {
        let block = ExerciseLogBlock(
            exercise: exercise,
            sets: makeSets(for: exercise)
        )
        let routine = WorkoutRoutineTemplate(
            name: title,
            subtitle: discipline.displayName,
            discipline: discipline,
            estimatedDurationMinutes: 45,
            exercises: [block],
            requiredTier: .free,
            isSystemPreset: false
        )
        return await startWorkout(routine: routine, discipline: discipline, title: title)
    }

    private func prepareWorkout(routine: WorkoutRoutineTemplate?, discipline: WorkoutDiscipline, title: String) -> Bool {
        reset()

        let blocks: [ExerciseLogBlock]
        if let routine = routine, !routine.exercises.isEmpty {
            blocks = routine.exercises
        } else if let exercise = container.defaultFirstExercise(for: discipline) {
            blocks = [ExerciseLogBlock(exercise: exercise, sets: makeSets(for: exercise))]
        } else {
            return false
        }

        workoutID = UUID()
        workoutTitle = title
        self.discipline = discipline
        startDate = Date()
        restTimerTotalSeconds = container.defaultRestTimerSeconds()
        exerciseBlocks = blocks
        activeExerciseIndex = 0
        activeSetIndex = 0
        phase = .active
        isWatchConnected = container.phoneConnectivityManager.isWatchReachable

        if container.isFeatureUnlocked(.elite) {
            applyAIProgressions()
        }
        refreshLabels()
        startTimers()
        sendPhoneInitiatedStart()
        return true
    }

    public func pause() {
        guard phase == .active || phase == .resting else { return }
        isPaused = true
        container.phoneConnectivityManager.sendRealTimeAction(
            .workoutStateChanged(isPaused: true, elapsedSeconds: elapsedSeconds)
        )
    }

    public func resume() {
        guard isPaused else { return }
        isPaused = false
        container.phoneConnectivityManager.sendRealTimeAction(
            .workoutStateChanged(isPaused: false, elapsedSeconds: elapsedSeconds)
        )
    }

    public func endWorkout() async {
        stopTimers()
        let session = buildSession()

        do {
            _ = try await container.persistenceController.saveCompletedSession(session)
            let hkID = try? await container.healthKitService.saveCompletedStrengthWorkout(session)
            if let hkID = hkID {
                let updated = sessionWithHealthKitID(session, hkID)
                _ = try? await container.persistenceController.saveCompletedSession(updated)
            }
        } catch {
            // Persistence failure should never block the user from finishing.
        }

        if #available(iOS 16.2, *) {
            await container.liveActivityCoordinator.endLiveActivity(
                summaryState: summaryState(for: session)
            )
        }
        container.phoneConnectivityManager.sendGuaranteedAction(
            .workoutFinishedPayload(completedSession: session)
        )
        phase = .complete
    }

    public func reset() {
        stopTimers()
        phase = .idle
        workoutID = nil
        workoutTitle = ""
        discipline = .strengthHypertrophy
        startDate = Date()
        elapsedSeconds = 0
        currentBPM = 0
        averageBPM = 0
        peakBPM = 0
        activeKcal = 0
        currentZone = .zone1
        zoneDurations = [1: 0, 2: 0, 3: 0, 4: 0, 5: 0]
        exerciseBlocks = []
        activeExerciseIndex = 0
        activeSetIndex = 0
        currentExerciseName = ""
        currentSetLabel = ""
        restTimerEndDate = nil
        isPaused = false
        totalVolumeKg = 0
        newEstimated1RMs = [:]
        lastZone = .zone1
        secondsOutsideTargetZone = 0
        beatCount = 0
    }

    // MARK: - Set logging

    public func completeCurrentSet(completedReps: Int, weightKg: Double, rpe: Double) {
        guard activeExerciseIndex < exerciseBlocks.count else { return }
        guard activeSetIndex < exerciseBlocks[activeExerciseIndex].sets.count else { return }

        exerciseBlocks[activeExerciseIndex].sets[activeSetIndex].completedReps = completedReps
        exerciseBlocks[activeExerciseIndex].sets[activeSetIndex].weightKg = weightKg
        exerciseBlocks[activeExerciseIndex].sets[activeSetIndex].rpe = rpe
        exerciseBlocks[activeExerciseIndex].sets[activeSetIndex].isCompleted = true
        exerciseBlocks[activeExerciseIndex].sets[activeSetIndex].completedAt = Date()

        let block = exerciseBlocks[activeExerciseIndex]
        let set = block.sets[activeSetIndex]

        container.hapticAndSoundCoach.playSetCompletion()
        container.phoneConnectivityManager.sendRealTimeAction(
            .watchLoggedSetCompletion(
                exerciseBlockID: block.id,
                setEntryID: set.id,
                completedReps: completedReps,
                weightKg: weightKg,
                rpe: rpe
            )
        )

        recalculateTotals()

        let isLastSetOfExercise = activeSetIndex >= block.sets.count - 1
        if isLastSetOfExercise {
            advanceExercise()
        } else {
            activeSetIndex += 1
            refreshLabels()
            if !set.isWarmup {
                beginRest(seconds: adjustedRestSeconds(for: block.exercise))
            }
        }
    }

    public func setTargetReps(_ reps: Int, exerciseIndex: Int, setIndex: Int) {
        guard exerciseIndex < exerciseBlocks.count,
              setIndex < exerciseBlocks[exerciseIndex].sets.count else { return }
        exerciseBlocks[exerciseIndex].sets[setIndex].targetReps = max(1, reps)
    }

    public func setWeight(_ weightKg: Double, exerciseIndex: Int, setIndex: Int) {
        guard exerciseIndex < exerciseBlocks.count,
              setIndex < exerciseBlocks[exerciseIndex].sets.count else { return }
        exerciseBlocks[exerciseIndex].sets[setIndex].weightKg = max(0, weightKg)
    }

    public func setWarmup(_ isWarmup: Bool, exerciseIndex: Int, setIndex: Int) {
        guard exerciseIndex < exerciseBlocks.count,
              setIndex < exerciseBlocks[exerciseIndex].sets.count else { return }
        exerciseBlocks[exerciseIndex].sets[setIndex].isWarmup = isWarmup
    }

    public func applyAITarget(exerciseIndex: Int) {
        guard exerciseIndex < exerciseBlocks.count,
              let directive = exerciseBlocks[exerciseIndex].aiProgressionRecommendation else { return }
        guard activeSetIndex < exerciseBlocks[exerciseIndex].sets.count else { return }
        exerciseBlocks[exerciseIndex].sets[activeSetIndex].weightKg = directive.recommendedWeightKg
        exerciseBlocks[exerciseIndex].sets[activeSetIndex].targetReps = directive.recommendedReps
        container.hapticAndSoundCoach.playSelectionChange()
        refreshLabels()
    }

    public func selectExercise(at index: Int) {
        guard index < exerciseBlocks.count else { return }
        activeExerciseIndex = index
        activeSetIndex = firstIncompleteSetIndex(in: exerciseBlocks[index])
        refreshLabels()
    }

    public func applyAIProgressions() {
        guard container.isFeatureUnlocked(.elite) else { return }
        let sessions = (try? container.persistenceController.fetchCompletedSessions(limit: 60)) ?? []
        for index in exerciseBlocks.indices {
            let exercise = exerciseBlocks[index].exercise
            if let directive = container.progressiveOverloadEngine.directive(for: exercise, from: sessions) {
                exerciseBlocks[index].aiProgressionRecommendation = directive
            }
        }
    }

    // MARK: - Rest timer

    public func skipRest() {
        restTask?.cancel()
        restTimerEndDate = nil
        if phase == .resting { phase = .active }
        container.phoneConnectivityManager.sendRealTimeAction(
            .restTimerSynchronized(remainingSeconds: 0, totalDurationSeconds: restTimerTotalSeconds, isRunning: false)
        )
    }

    public func adjustRestTimer(by delta: Int) {
        guard let end = restTimerEndDate else { return }
        let remaining = max(0, Int(end.timeIntervalSinceNow) + delta)
        restTimerEndDate = Date().addingTimeInterval(TimeInterval(remaining))
        restTimerTotalSeconds = max(1, remaining)
        container.phoneConnectivityManager.sendRealTimeAction(
            .restTimerSynchronized(
                remainingSeconds: remaining,
                totalDurationSeconds: restTimerTotalSeconds,
                isRunning: true
            )
        )
    }

    public var restRemainingSeconds: Int {
        guard let end = restTimerEndDate else { return 0 }
        return max(0, Int(end.timeIntervalSinceNow.rounded(.up)))
    }

    private func beginRest(seconds: Int) {
        restTimerTotalSeconds = seconds
        restTimerEndDate = Date().addingTimeInterval(TimeInterval(seconds))
        phase = .resting
        container.hapticAndSoundCoach.playRestTimerStart()
        container.phoneConnectivityManager.sendRealTimeAction(
            .restTimerSynchronized(remainingSeconds: seconds, totalDurationSeconds: seconds, isRunning: true)
        )

        restTask?.cancel()
        restTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                guard let self = self else { return }
                if self.restRemainingSeconds <= 0 {
                    self.restTimerEndDate = nil
                    if self.phase == .resting { self.phase = .active }
                    self.container.hapticAndSoundCoach.playRestTimerExpired()
                    self.container.phoneConnectivityManager.sendRealTimeAction(
                        .restTimerSynchronized(
                            remainingSeconds: 0,
                            totalDurationSeconds: self.restTimerTotalSeconds,
                            isRunning: false
                        )
                    )
                    return
                }
            }
        }
    }

    // MARK: - Telemetry

    public func updateBPM(_ bpm: Double) {
        guard bpm > 0 else { return }
        currentBPM = bpm
        peakBPM = max(peakBPM, bpm)
        beatCount += 1
        averageBPM = averageBPM == 0 ? bpm : (averageBPM * Double(beatCount - 1) + bpm) / Double(beatCount)

        let zone = HeartRateZoneCalculator.classify(
            bpm: bpm,
            maxHR: container.maxHeartRate(),
            restingHR: container.restingHeartRate()
        )
        if zone != lastZone {
            zoneDurations[lastZone.rawValue, default: 0] += 2.0
            lastZone = zone
            currentZone = zone
            pushLiveActivity(force: true)
        }
        evaluateZoneDrift(bpm: bpm)
    }

    public func updateActiveKcal(_ kcal: Double) {
        activeKcal = max(activeKcal, kcal)
    }

    private func evaluateZoneDrift(bpm: Double) {
        guard container.isFeatureUnlocked(.pro),
              container.sharedDefaults?.bool(forKey: AppIdentifiers.SharedStorageKeys.hapticZoneAlertsEnabled.rawValue) == true else {
            return
        }

        let bounds = HeartRateZoneCalculator.zoneBounds(
            for: discipline.targetZone,
            maxHR: container.maxHeartRate(),
            restingHR: container.restingHeartRate()
        )

        if bpm > bounds.upperBound || bpm < bounds.lowerBound {
            secondsOutsideTargetZone += 2.0
            if secondsOutsideTargetZone >= 12 {
                secondsOutsideTargetZone = 0
                container.hapticAndSoundCoach.playZoneDriftAboveTarget(zone: discipline.targetZone)
            }
        } else {
            secondsOutsideTargetZone = 0
        }
    }

    private func pushLiveActivity(force: Bool) {
        guard #available(iOS 16.2, *) else { return }
        Task { [weak self] in
            guard let self = self else { return }
            await self.container.liveActivityCoordinator.updateLiveActivityThrottled(
                heartRateBPM: Int(self.currentBPM),
                zoneNumber: self.currentZone.rawValue,
                zoneShortLabel: self.currentZone.shortName,
                zoneColorHex: self.currentZone.color.hex,
                activeCalories: Int(self.activeKcal),
                currentExerciseName: self.currentExerciseName,
                setProgressLabel: self.currentSetLabel,
                restEndDate: self.restTimerEndDate,
                isPaused: self.isPaused,
                isWatchConnected: self.isWatchConnected,
                force: force
            )
        }
    }

    // MARK: - Watch sync

    private func sendPhoneInitiatedStart() {
        guard let workoutID = workoutID else { return }
        container.phoneConnectivityManager.sendRealTimeAction(
            .phoneInitiatedWorkoutStart(
                workoutID: workoutID,
                title: workoutTitle,
                discipline: discipline,
                targetZone: discipline.targetZone,
                maxHeartRate: container.maxHeartRate(),
                restingHeartRate: container.restingHeartRate(),
                activeExerciseName: currentExerciseName,
                activeSetLabel: currentSetLabel
            )
        )
    }

    private func sendActiveSetUpdate() {
        guard activeExerciseIndex < exerciseBlocks.count else { return }
        let block = exerciseBlocks[activeExerciseIndex]
        guard activeSetIndex < block.sets.count else { return }
        let set = block.sets[activeSetIndex]
        container.phoneConnectivityManager.sendRealTimeAction(
            .activeExerciseSetUpdated(
                exerciseName: block.exercise.name,
                setNumber: set.setNumber,
                totalSets: block.sets.count,
                targetReps: set.targetReps,
                weightDisplay: container.preferredWeightUnit().format(set.weightKg)
            )
        )
    }

    // MARK: - Live Activity

    @available(iOS 16.2, *)
    private func launchLiveActivity(
        for discipline: WorkoutDiscipline,
        title: String,
        initialExercise: ExerciseDefinition
    ) async {
        let placeholder = CompletedWorkoutSession(
            id: workoutID ?? UUID(),
            routineTemplateID: nil,
            title: title,
            discipline: discipline,
            startDate: startDate,
            endDate: startDate,
            durationSeconds: 0,
            exerciseBlocks: exerciseBlocks,
            averageHeartRateBPM: 0,
            peakHeartRateBPM: 0,
            activeEnergyKcal: 0,
            totalVolumeKg: 0,
            trainingImpulseTRIMP: 0,
            zoneDurationsSeconds: zoneDurations,
            recordedWithAppleWatch: false
        )

        await container.liveActivityCoordinator.startLiveActivity(
            for: placeholder,
            initialState: WorkoutLiveActivityAttributes.ContentState(
                heartRateBPM: 0,
                zoneNumber: discipline.targetZone.rawValue,
                zoneShortLabel: discipline.targetZone.shortName,
                zoneColorHex: discipline.targetZone.color.hex,
                activeCalories: 0,
                currentExerciseName: initialExercise.name,
                setProgressLabel: currentSetLabel,
                restEndDate: nil,
                isPaused: false,
                isWatchConnected: isWatchConnected
            ),
            tier: container.subscriptionTier(),
            allowFreePreview: true
        )
    }

    @available(iOS 16.2, *)
    private func summaryState(for session: CompletedWorkoutSession) -> WorkoutLiveActivityAttributes.ContentState {
        WorkoutLiveActivityAttributes.ContentState(
            heartRateBPM: Int(session.averageHeartRateBPM),
            zoneNumber: currentZone.rawValue,
            zoneShortLabel: currentZone.shortName,
            zoneColorHex: currentZone.color.hex,
            activeCalories: Int(session.activeEnergyKcal),
            currentExerciseName: "Workout Complete",
            setProgressLabel: FormattingExtensions.formattedDuration(seconds: session.durationSeconds),
            restEndDate: nil,
            isPaused: true,
            isWatchConnected: false
        )
    }

    // MARK: - Helpers

    private func makeSets(for exercise: ExerciseDefinition) -> [WorkoutSetEntry] {
        (1...3).map { number in
            WorkoutSetEntry(
                setNumber: number,
                targetReps: exercise.minimumRepTarget,
                completedReps: 0,
                weightKg: 0,
                rpe: 0,
                isWarmup: false,
                isCompleted: false,
                completedAt: nil
            )
        }
    }

    /// Rest time scaled to the user's goal and experience level. Falls back to the exercise default.
    private func adjustedRestSeconds(for exercise: ExerciseDefinition) -> Int {
        let base = exercise.defaultRestSeconds > 0 ? exercise.defaultRestSeconds : container.defaultRestTimerSeconds()
        let adjusted = WorkoutGuidanceEngine.adjustedRestSeconds(
            base: base,
            goal: container.trainingGoal(),
            level: container.experienceLevel()
        )
        return max(15, adjusted)
    }

    private func firstIncompleteSetIndex(in block: ExerciseLogBlock) -> Int {
        block.sets.firstIndex(where: { !$0.isCompleted }) ?? max(0, block.sets.count - 1)
    }

    private func advanceExercise() {
        recalculateTotals()
        if activeExerciseIndex < exerciseBlocks.count - 1 {
            activeExerciseIndex += 1
            activeSetIndex = firstIncompleteSetIndex(in: exerciseBlocks[activeExerciseIndex])
            refreshLabels()
            beginRest(seconds: adjustedRestSeconds(for: exerciseBlocks[activeExerciseIndex].exercise))
        } else {
            phase = .active
            refreshLabels()
            Task { await endWorkout() }
        }
    }

    private func refreshLabels() {
        guard activeExerciseIndex < exerciseBlocks.count else { return }
        let block = exerciseBlocks[activeExerciseIndex]
        currentExerciseName = block.exercise.name

        let total = block.sets.count
        let index = min(activeSetIndex, max(0, total - 1))
        guard index < total else { return }
        let set = block.sets[index]
        let weight = container.preferredWeightUnit().format(set.weightKg)
        currentSetLabel = "Set \(index + 1)/\(total) • \(weight)"

        sendActiveSetUpdate()
        pushLiveActivity(force: false)
    }

    private func recalculateTotals() {
        totalVolumeKg = exerciseBlocks.reduce(0.0) { $0 + $1.totalWorkingVolumeKg }
        var records: [UUID: Double] = [:]
        for block in exerciseBlocks {
            let best = block.bestEstimated1RMKg
            if best > 0 { records[block.exercise.id] = best }
        }
        newEstimated1RMs = records
    }

    private func startTimers() {
        elapsedTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                guard let self = self else { return }
                guard self.phase == .active || self.phase == .resting else { return }
                self.elapsedSeconds = Date().timeIntervalSince(self.startDate)
            }
        }

        telemetryTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 2_500_000_000)
                guard let self = self else { return }
                guard self.phase == .active || self.phase == .resting else { return }
                self.pushLiveActivity(force: false)
            }
        }
    }

    private func stopTimers() {
        elapsedTask?.cancel()
        telemetryTask?.cancel()
        restTask?.cancel()
        elapsedTask = nil
        telemetryTask = nil
        restTask = nil
    }

    private func buildSession() -> CompletedWorkoutSession {
        let end = Date()
        let duration = max(1, end.timeIntervalSince(startDate))
        let maxHR = container.maxHeartRate()
        let restingHR = container.restingHeartRate() ?? 60
        let avgHR = averageBPM
        let trimp: Double
        if avgHR > 0 {
            trimp = HeartRateZoneCalculator.calculateSessionTRIMP(
                durationMinutes: duration / 60.0,
                averageHR: avgHR,
                maxHR: maxHR,
                restingHR: restingHR
            )
        } else {
            trimp = 0
        }

        return CompletedWorkoutSession(
            id: workoutID ?? UUID(),
            routineTemplateID: nil,
            title: workoutTitle,
            discipline: discipline,
            startDate: startDate,
            endDate: end,
            durationSeconds: duration,
            exerciseBlocks: exerciseBlocks,
            averageHeartRateBPM: avgHR,
            peakHeartRateBPM: peakBPM,
            activeEnergyKcal: activeKcal,
            totalVolumeKg: totalVolumeKg,
            trainingImpulseTRIMP: trimp,
            zoneDurationsSeconds: zoneDurations,
            recordedWithAppleWatch: isWatchConnected,
            healthKitWorkoutUUID: nil
        )
    }

    private func sessionWithHealthKitID(_ session: CompletedWorkoutSession, _ id: UUID) -> CompletedWorkoutSession {
        CompletedWorkoutSession(
            id: session.id,
            routineTemplateID: session.routineTemplateID,
            title: session.title,
            discipline: session.discipline,
            startDate: session.startDate,
            endDate: session.endDate,
            durationSeconds: session.durationSeconds,
            exerciseBlocks: session.exerciseBlocks,
            averageHeartRateBPM: session.averageHeartRateBPM,
            peakHeartRateBPM: session.peakHeartRateBPM,
            activeEnergyKcal: session.activeEnergyKcal,
            totalVolumeKg: session.totalVolumeKg,
            trainingImpulseTRIMP: session.trainingImpulseTRIMP,
            zoneDurationsSeconds: session.zoneDurationsSeconds,
            recordedWithAppleWatch: session.recordedWithAppleWatch,
            healthKitWorkoutUUID: id
        )
    }
}

extension AppDependencyContainer {
    func defaultFirstExercise(for discipline: WorkoutDiscipline) -> ExerciseDefinition? {
        let catalog = DefaultExerciseCatalog.allExercises(for: subscriptionTier())
        switch discipline {
        case .strengthHypertrophy:
            return catalog.first { $0.name == "Bench Press" } ?? catalog.first
        case .powerStrength:
            return catalog.first { $0.name == "Trap Bar Deadlift" } ?? catalog.first
        case .hiitMetabolic:
            return catalog.first { $0.name == "Kettlebell Swing" } ?? catalog.first
        case .zone2Endurance:
            return catalog.first { $0.primaryMuscle == .cardiovascular } ?? catalog.first
        case .thresholdCycling:
            return catalog.first { $0.equipment == .cardioErgometer } ?? catalog.first
        case .mobilityRecovery:
            return catalog.first { $0.name == "Plank" } ?? catalog.first
        }
    }
}
