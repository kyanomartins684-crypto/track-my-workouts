import Foundation
import HealthKit
import WatchConnectivity
import WatchKit

@MainActor
public final class WatchWorkoutSessionManager: NSObject, ObservableObject, HKWorkoutSessionDelegate, HKLiveWorkoutBuilderDelegate {
    public static let shared = WatchWorkoutSessionManager()

    @Published public private(set) var isWorkoutActive: Bool = false
    @Published public private(set) var isPaused: Bool = false
    @Published public private(set) var workoutTitle: String = ""
    @Published public private(set) var discipline: WorkoutDiscipline = .strengthHypertrophy
    @Published public private(set) var startDate: Date = Date()
    @Published public private(set) var currentHeartRateBPM: Double = 0
    @Published public private(set) var averageHeartRateBPM: Double = 0
    @Published public private(set) var peakHeartRateBPM: Double = 0
    @Published public private(set) var activeKilocalories: Double = 0
    @Published public private(set) var currentZone: HeartRateZone = .zone1
    @Published public private(set) var targetZone: HeartRateZone = .zone2
    @Published public private(set) var zoneProgress: Double = 0.0
    @Published public private(set) var zoneDurations: [Int: TimeInterval] = [1: 0, 2: 0, 3: 0, 4: 0, 5: 0]
    @Published public private(set) var activeExerciseName: String = ""
    @Published public private(set) var activeSetLabel: String = ""
    @Published public private(set) var restTimerEndDate: Date?
    @Published public private(set) var zoneAlertBannerText: String?
    @Published public private(set) var lastCompletedSession: CompletedWorkoutSession?
    @Published public private(set) var loggedSets: [WatchLoggedSet] = []

    public struct WatchLoggedSet: Identifiable, Sendable {
        public let id = UUID()
        public let exerciseName: String
        public let setNumber: Int
        public let reps: Int
        public let weightKg: Double
        public let rpe: Double
    }

    public private(set) var workoutID: UUID?
    public private(set) var session: HKWorkoutSession?
    public private(set) var builder: HKLiveWorkoutBuilder?

    private let healthStore = HKHealthStore()
    private let connectivityClient = WatchConnectivityClient.shared
    private var telemetryTimer: Task<Void, Never>?
    private var restTimerTask: Task<Void, Never>?
    private var zoneBreachTimer: TimeInterval = 0
    private var previousZone: HeartRateZone = .zone1

    private var maxHeartRate: Double = 190
    private var restingHeartRate: Double?

    public override init() {
        super.init()
    }

    public func configure(
        workoutID: UUID,
        title: String,
        discipline: WorkoutDiscipline,
        targetZone: HeartRateZone,
        maxHeartRate: Double,
        restingHeartRate: Double?
    ) {
        self.workoutID = workoutID
        self.workoutTitle = title
        self.discipline = discipline
        self.targetZone = targetZone
        self.maxHeartRate = maxHeartRate
        self.restingHeartRate = restingHeartRate
        self.startDate = Date()
    }

    public func startWorkoutSession(title: String, discipline: WorkoutDiscipline, maxHeartRate: Double, restingHeartRate: Double?) async {
        await requestHealthAuthorization()
        isWorkoutActive = true
        isPaused = false
        workoutTitle = title
        self.discipline = discipline
        self.maxHeartRate = maxHeartRate
        self.restingHeartRate = restingHeartRate
        startDate = Date()
        currentZone = discipline.targetZone
        targetZone = discipline.targetZone
        zoneAlertBannerText = nil
        loggedSets = []
        activeExerciseName = defaultExerciseName(for: discipline)
        activeSetLabel = "Set 1/3"

        let configuration = HKWorkoutConfiguration()
        configuration.activityType = discipline.healthKitActivityType
        configuration.locationType = .indoor

        do {
            let session = try HKWorkoutSession(healthStore: healthStore, configuration: configuration)
            self.session = session
            session.delegate = self

            let builder = session.associatedWorkoutBuilder()
            builder.dataSource = HKLiveWorkoutDataSource(healthStore: healthStore, workoutConfiguration: configuration)
            builder.delegate = self
            self.builder = builder

            session.startActivity(with: startDate)
            try await builder.beginCollection(at: startDate)

            startTelemetryPolling()
        } catch {
            isWorkoutActive = false
            print("Watch workout session start failed: \(error.localizedDescription)")
        }
    }

    public func pauseWorkoutSession() {
        guard isWorkoutActive else { return }
        isPaused = true
        session?.pause()
        stopTelemetryPolling()
        connectivityClient.sendAction(.workoutStateChanged(isPaused: true, elapsedSeconds: Date().timeIntervalSince(startDate)))
    }

    public func resumeWorkoutSession() {
        guard isWorkoutActive else { return }
        isPaused = false
        session?.resume()
        startTelemetryPolling()
        connectivityClient.sendAction(.workoutStateChanged(isPaused: false, elapsedSeconds: Date().timeIntervalSince(startDate)))
    }

    public func endWorkoutSession() async -> CompletedWorkoutSession? {
        guard isWorkoutActive else { return nil }

        stopTelemetryPolling()
        stopRestTimer()

        let endDate = Date()

        do {
            session?.end()
            try await builder?.endCollection(at: endDate)
            guard let hkWorkout = try await builder?.finishWorkout() else {
                return nil
            }

            let blocks = buildExerciseBlocks()
            let totalVolume = blocks.reduce(0.0) { $0 + $1.totalWorkingVolumeKg }
            let trimp: Double
            if averageHeartRateBPM > 0 {
                trimp = HeartRateZoneCalculator.calculateSessionTRIMP(
                    durationMinutes: endDate.timeIntervalSince(startDate) / 60.0,
                    averageHR: averageHeartRateBPM,
                    maxHR: maxHeartRate,
                    restingHR: restingHeartRate ?? 60
                )
            } else {
                trimp = 0
            }

            let completed = CompletedWorkoutSession(
                id: workoutID ?? UUID(),
                routineTemplateID: nil,
                title: workoutTitle,
                discipline: discipline,
                startDate: startDate,
                endDate: endDate,
                durationSeconds: endDate.timeIntervalSince(startDate),
                exerciseBlocks: blocks,
                averageHeartRateBPM: averageHeartRateBPM,
                peakHeartRateBPM: peakHeartRateBPM,
                activeEnergyKcal: activeKilocalories,
                totalVolumeKg: totalVolume,
                trainingImpulseTRIMP: trimp,
                zoneDurationsSeconds: zoneDurations,
                recordedWithAppleWatch: true,
                healthKitWorkoutUUID: hkWorkout.uuid
            )

            connectivityClient.sendWorkoutFinished(completed)
            lastCompletedSession = completed
            resetState()
            return completed
        } catch {
            resetState()
            return nil
        }
    }

    public func clearCompletedSession() {
        lastCompletedSession = nil
    }

    public func setActiveExercise(name: String, setLabel: String) {
        activeExerciseName = name
        activeSetLabel = setLabel
        connectivityClient.sendAction(.activeExerciseSetUpdated(
            exerciseName: name,
            setNumber: Int(activeSetLabel.components(separatedBy: " ").first ?? "1") ?? 1,
            totalSets: Int(activeSetLabel.components(separatedBy: "/").last ?? "1") ?? 1,
            targetReps: 8,
            weightDisplay: setLabel
        ))
    }

    public func startRestTimer(seconds: Int) {
        restTimerEndDate = Date().addingTimeInterval(TimeInterval(seconds))
        connectivityClient.sendAction(.restTimerSynchronized(
            remainingSeconds: seconds,
            totalDurationSeconds: seconds,
            isRunning: true
        ))
        startRestTimerPolling(seconds: seconds)
    }

    public func cancelRestTimer() {
        restTimerEndDate = nil
        stopRestTimer()
        connectivityClient.sendAction(.restTimerSynchronized(
            remainingSeconds: 0,
            totalDurationSeconds: 0,
            isRunning: false
        ))
    }

    public func logSet(completedReps: Int, weightKg: Double, rpe: Double) {
        guard isWorkoutActive else { return }
        let name = activeExerciseName.isEmpty ? defaultExerciseName(for: discipline) : activeExerciseName
        let number = loggedSets.filter { $0.exerciseName == name }.count + 1
        loggedSets.append(WatchLoggedSet(
            exerciseName: name,
            setNumber: number,
            reps: completedReps,
            weightKg: weightKg,
            rpe: rpe
        ))
        activeSetLabel = "Set \(min(number + 1, 3))/3 • \(String(format: "%.1f", weightKg)) kg"
        connectivityClient.sendSetCompletion(
            exerciseBlockID: UUID(),
            setEntryID: UUID(),
            completedReps: completedReps,
            weightKg: weightKg,
            rpe: rpe
        )
    }

    private func requestHealthAuthorization() async {
        guard HKHealthStore.isHealthDataAvailable() else { return }
        var share = Set<HKSampleType>([HKObjectType.workoutType()])
        var read = Set<HKSampleType>([HKObjectType.workoutType()])
        if let hr = HKQuantityType.quantityType(forIdentifier: .heartRate) {
            read.insert(hr)
        }
        if let energy = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned) {
            read.insert(energy)
            share.insert(energy)
        }
        _ = try? await healthStore.requestAuthorization(toShare: share, read: read)
    }

    private func defaultExerciseName(for discipline: WorkoutDiscipline) -> String {
        let catalog = DefaultExerciseCatalog.allExercises(for: .free)
        switch discipline {
        case .strengthHypertrophy:
            return catalog.first { $0.name == "Bench Press" }?.name ?? catalog.first?.name ?? "Strength"
        case .powerStrength:
            return catalog.first { $0.name == "Trap Bar Deadlift" }?.name ?? catalog.first?.name ?? "Strength"
        case .hiitMetabolic:
            return catalog.first { $0.name == "Kettlebell Swing" }?.name ?? catalog.first?.name ?? "HIIT"
        case .zone2Endurance:
            return catalog.first { $0.primaryMuscle == .cardiovascular }?.name ?? catalog.first?.name ?? "Cardio"
        case .thresholdCycling:
            return catalog.first { $0.equipment == .cardioErgometer }?.name ?? catalog.first?.name ?? "Cycling"
        case .mobilityRecovery:
            return catalog.first { $0.name == "Plank" }?.name ?? catalog.first?.name ?? "Mobility"
        }
    }

    private func buildExerciseBlocks() -> [ExerciseLogBlock] {
        guard !loggedSets.isEmpty else { return [] }
        let catalog = DefaultExerciseCatalog.allExercises(for: .free)
        let grouped = Dictionary(grouping: loggedSets, by: \.exerciseName)
        var blocks: [ExerciseLogBlock] = []
        for (name, sets) in grouped {
            guard let exercise = catalog.first(where: { $0.name == name }) ?? catalog.first else { continue }
            let entries = sets.map { set in
                WorkoutSetEntry(
                    setNumber: set.setNumber,
                    targetReps: set.reps,
                    completedReps: set.reps,
                    weightKg: set.weightKg,
                    rpe: set.rpe,
                    isWarmup: false,
                    isCompleted: true,
                    completedAt: Date()
                )
            }
            blocks.append(ExerciseLogBlock(exercise: exercise, sets: entries))
        }
        return blocks
    }

    // MARK: - HKWorkoutSessionDelegate

    public nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didChangeTo workoutState: HKWorkoutSessionState, from oldState: HKWorkoutSessionState, date: Date) {
        Task { @MainActor in
            switch workoutState {
            case .notStarted, .prepared, .stopped:
                isWorkoutActive = false
            case .running:
                isWorkoutActive = true
                isPaused = false
            case .paused:
                isPaused = true
            case .ended:
                isWorkoutActive = false
            @unknown default:
                break
            }
        }
    }

    public nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didFailWithError error: Error) {
        Task { @MainActor in
            isWorkoutActive = false
            zoneAlertBannerText = "Workout error: \(error.localizedDescription)"
        }
    }

    // MARK: - HKLiveWorkoutBuilderDelegate

    public nonisolated func workoutBuilder(_ workoutBuilder: HKLiveWorkoutBuilder, didCollectDataOf collectedTypes: Set<HKSampleType>) {
        if let energyType = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned),
           collectedTypes.contains(energyType),
           let statistics = workoutBuilder.statistics(for: energyType),
           let quantity = statistics.sumQuantity() {
            let kcal = quantity.doubleValue(for: HKUnit.kilocalorie())
            Task { @MainActor [weak self] in
                guard let self = self else { return }
                self.activeKilocalories = max(self.activeKilocalories, kcal)
            }
        }

        guard let heartRateType = HKQuantityType.quantityType(forIdentifier: .heartRate),
              collectedTypes.contains(heartRateType),
              let statistics = workoutBuilder.statistics(for: heartRateType),
              let quantity = statistics.mostRecentQuantity() else { return }

        let bpm = quantity.doubleValue(for: HKUnit.count().unitDivided(by: .minute()))
        guard bpm > 0 else { return }

        Task { @MainActor [weak self] in
            guard let self = self else { return }
            self.updateMetrics(
                bpm: bpm,
                kcal: self.activeKilocalories,
                elapsed: Date().timeIntervalSince(self.startDate)
            )
        }
    }

    public nonisolated func workoutBuilderDidCollectEvent(_ workoutBuilder: HKLiveWorkoutBuilder) {
        // Pause/resume and marker events are mirrored from HKWorkoutSessionDelegate.
    }

    // MARK: - Private

    private func startTelemetryPolling() {
        telemetryTimer?.cancel()
        telemetryTimer = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 2_000_000_000)
                await MainActor.run {
                    self?.pollCurrentHeartRate()
                }
            }
        }
    }

    private func stopTelemetryPolling() {
        telemetryTimer?.cancel()
        telemetryTimer = nil
    }

    private func pollCurrentHeartRate() {
        let sampleType = HKQuantityType.quantityType(forIdentifier: .heartRate)!
        let predicate = HKQuery.predicateForSamples(withStart: Date().addingTimeInterval(-5), end: Date(), options: .strictEndDate)
        let sort = [NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)]

        let query = HKSampleQuery(sampleType: sampleType, predicate: predicate, limit: 1, sortDescriptors: sort) { [weak self] _, samples, _ in
            guard let sample = samples?.first as? HKQuantitySample else { return }
            let bpm = sample.quantity.doubleValue(for: HKUnit.count().unitDivided(by: .minute()))
            Task { @MainActor [weak self] in
                guard let self = self else { return }
                self.updateMetrics(bpm: bpm, kcal: self.activeKilocalories, elapsed: Date().timeIntervalSince(self.startDate))
            }
        }
        healthStore.execute(query)
    }

    private func updateMetrics(bpm: Double, kcal: Double, elapsed: TimeInterval) {
        guard bpm > 0 else { return }
        currentHeartRateBPM = bpm
        if bpm > peakHeartRateBPM { peakHeartRateBPM = bpm }

        let previousAverage = averageHeartRateBPM
        averageHeartRateBPM = (previousAverage + bpm) / 2.0

        let newZone = HeartRateZoneCalculator.classify(
            bpm: bpm,
            maxHR: maxHeartRate,
            restingHR: restingHeartRate
        )
        if newZone != previousZone {
            zoneDurations[previousZone.rawValue] = (zoneDurations[previousZone.rawValue] ?? 0) + 1.0
            previousZone = newZone
            currentZone = newZone
            zoneProgress = HeartRateZoneCalculator.normalizedZoneProgress(
                bpm: bpm,
                maxHR: maxHeartRate,
                restingHR: restingHeartRate
            )
        }

        let targetZoneBounds = HeartRateZoneCalculator.zoneBounds(for: targetZone, maxHR: maxHeartRate, restingHR: restingHeartRate)
        if bpm > targetZoneBounds.upperBound {
            zoneBreachTimer += 2.0
            if zoneBreachTimer >= 12 {
                playHapticZonesDrift(higher: true)
                zoneBreachTimer = 0
                zoneAlertBannerText = "Slow Pace • Above \(targetZone.shortName)"
            }
        } else if bpm < targetZoneBounds.lowerBound {
            zoneBreachTimer += 2.0
            if zoneBreachTimer >= 12 {
                playHapticZonesDrift(higher: false)
                zoneBreachTimer = 0
                zoneAlertBannerText = "Push Effort • Below \(targetZone.shortName)"
            }
        } else {
            zoneBreachTimer = 0
        }

        activeKilocalories = max(activeKilocalories, kcal)
        connectivityClient.sendTelemetry(LiveTelemetryPacket(
            heartRateBPM: bpm,
            activeKilocalories: activeKilocalories,
            elapsedSeconds: elapsed,
            currentZone: currentZone,
            zoneFillProgress: zoneProgress,
            cadenceStepsPerMinute: nil,
            distanceMeters: nil,
            watchBatteryLevel: Double(WKInterfaceDevice.current().batteryLevel)
        ))
    }

    private func playHapticZonesDrift(higher: Bool) {
        let defaults = UserDefaults(suiteName: "group.com.trackmyworkouts.shared")
        let alertsEnabled = defaults?.bool(forKey: "tmw_haptic_zone_alerts_enabled") ?? true
        guard alertsEnabled else { return }
        if higher {
            WKInterfaceDevice.current().play(.notification)
        } else {
            WKInterfaceDevice.current().play(.directionUp)
        }
    }

    private func startRestTimerPolling(seconds: Int) {
        restTimerTask?.cancel()
        restTimerTask = Task { [weak self] in
            var remaining = seconds
            while remaining > 0 {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                remaining -= 1
                await MainActor.run {
                    self?.restTimerEndDate = self?.restTimerEndDate?.addingTimeInterval(-1)
                    if let endDate = self?.restTimerEndDate {
                        self?.connectivityClient.sendAction(.restTimerSynchronized(
                            remainingSeconds: max(0, Int(endDate.timeIntervalSinceNow)),
                            totalDurationSeconds: seconds,
                            isRunning: true
                        ))
                    }
                }
            }
            await MainActor.run {
                self?.restTimerEndDate = nil
                self?.connectivityClient.sendAction(.restTimerSynchronized(
                    remainingSeconds: 0,
                    totalDurationSeconds: seconds,
                    isRunning: false
                ))
                WKInterfaceDevice.current().play(.notification)
            }
        }
    }

    private func stopRestTimer() {
        restTimerTask?.cancel()
        restTimerTask = nil
    }

    private func resetState() {
        isWorkoutActive = false
        isPaused = false
        workoutTitle = ""
        discipline = .strengthHypertrophy
        currentHeartRateBPM = 0
        averageHeartRateBPM = 0
        peakHeartRateBPM = 0
        activeKilocalories = 0
        currentZone = .zone1
        zoneProgress = 0
        zoneDurations = [1: 0, 2: 0, 3: 0, 4: 0, 5: 0]
        activeExerciseName = ""
        activeSetLabel = ""
        restTimerEndDate = nil
        zoneAlertBannerText = nil
        loggedSets = []
        workoutID = nil
        session = nil
        builder = nil
        zoneBreachTimer = 0
        previousZone = .zone1
    }
}
