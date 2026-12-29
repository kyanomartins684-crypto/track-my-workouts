import Foundation
import HealthKit

@MainActor
public final class HealthKitService: NSObject, ObservableObject {
    public static let shared = HealthKitService()

    public private(set) var isHealthAvailable: Bool = false
    public private(set) var isAuthorized: Bool = false

    private let healthStore = HKHealthStore()
    private let heartRateUnit = HKUnit.count().unitDivided(by: .minute())

    private let readTypes: Set<HKObjectType> = {
        var types = Set<HKObjectType>()
        if let hr = HKQuantityType.quantityType(forIdentifier: .heartRate) { types.insert(hr) }
        if let hrv = HKQuantityType.quantityType(forIdentifier: .heartRateVariabilitySDNN) { types.insert(hrv) }
        if let rhr = HKQuantityType.quantityType(forIdentifier: .restingHeartRate) { types.insert(rhr) }
        if let ae = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned) { types.insert(ae) }
        if let be = HKQuantityType.quantityType(forIdentifier: .basalEnergyBurned) { types.insert(be) }
        if let vo2 = HKQuantityType.quantityType(forIdentifier: .vo2Max) { types.insert(vo2) }
        if let bm = HKQuantityType.quantityType(forIdentifier: .bodyMass) { types.insert(bm) }
        if let sleep = HKCategoryType.categoryType(forIdentifier: .sleepAnalysis) { types.insert(sleep) }
        types.insert(HKObjectType.workoutType())
        if let dob = HKObjectType.characteristicType(forIdentifier: .dateOfBirth) { types.insert(dob) }
        return types
    }()

    private let writeTypes: Set<HKSampleType> = {
        var types = Set<HKSampleType>()
        types.insert(HKObjectType.workoutType())
        if let ae = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned) { types.insert(ae) }
        if let hr = HKQuantityType.quantityType(forIdentifier: .heartRate) { types.insert(hr) }
        return types
    }()

    private var cachedDOBComponents: DateComponents?

    private override init() {
        super.init()
        isHealthAvailable = HKHealthStore.isHealthDataAvailable()
    }

    public func requestPermissions() async throws -> Bool {
        guard isHealthAvailable else { return false }
        return try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Bool, Error>) in
            healthStore.requestAuthorization(toShare: writeTypes, read: readTypes) { success, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                Task { @MainActor in
                    self.isAuthorized = success
                    if success {
                        self.cachedDOBComponents = (try? self.healthStore.dateOfBirthComponents())
                    }
                }
                continuation.resume(returning: success)
            }
        }
    }

    // MARK: - Heart Rate

    public func fetchBiologicalMaxHeartRate() -> Double {
        if let age = ageFromDOB() {
            return HeartRateZoneCalculator.estimatedMaxHeartRate(age: age)
        }
        return measuredMaxHeartRate ?? HeartRateZoneCalculator.estimatedMaxHeartRate(age: nil)
    }

    public var measuredMaxHeartRate: Double? {
        get {
            guard let defaults = UserDefaults(suiteName: AppIdentifiers.appGroupID) else { return nil }
            let value = defaults.double(forKey: AppIdentifiers.SharedStorageKeys.userMaxHeartRate.rawValue)
            return value > 0 ? value : nil
        }
        set {
            UserDefaults(suiteName: AppIdentifiers.appGroupID)?
                .set(newValue, forKey: AppIdentifiers.SharedStorageKeys.userMaxHeartRate.rawValue)
        }
    }

    public var measuredRestingHeartRate: Double? {
        get {
            guard let defaults = UserDefaults(suiteName: AppIdentifiers.appGroupID) else { return nil }
            let value = defaults.double(forKey: AppIdentifiers.SharedStorageKeys.userRestingHeartRate.rawValue)
            return value > 0 ? value : nil
        }
        set {
            UserDefaults(suiteName: AppIdentifiers.appGroupID)?
                .set(newValue, forKey: AppIdentifiers.SharedStorageKeys.userRestingHeartRate.rawValue)
        }
    }

    public func fetchLatestRestingHeartRate() -> Double? {
        measuredRestingHeartRate
    }

    public func fetchMostRecentHeartRate() async throws -> Double? {
        let sample = try await fetchMostRecentQuantitySample(for: .heartRate)
        return sample?.quantity.doubleValue(for: heartRateUnit)
    }

    public func fetch30DayHRVSeries() async throws -> [(date: Date, sdnnMs: Double)] {
        let series = try await fetchQuantitySeries(
            for: .heartRateVariabilitySDNN,
            unit: HKUnit.secondUnit(with: .milli),
            days: 30
        )
        return series.map { (date: $0.date, sdnnMs: $0.value) }
    }

    public func fetch30DayRestingHeartRateSeries() async throws -> [(date: Date, bpm: Double)] {
        let series = try await fetchQuantitySeries(for: .restingHeartRate, unit: heartRateUnit, days: 30)
        return series.map { (date: $0.date, bpm: $0.value) }
    }

    public func fetchLastNightSleepBreakdown() async throws -> (totalHours: Double, deepMinutes: Double, remMinutes: Double) {
        guard let sleepType = HKCategoryType.categoryType(forIdentifier: .sleepAnalysis) else {
            return (0, 0, 0)
        }
        let calendar = Calendar.current
        let todayStart = calendar.startOfDay(for: Date())
        let yesterdayStart = calendar.date(byAdding: .day, value: -1, to: todayStart) ?? todayStart

        let predicate = HKQuery.predicateForSamples(withStart: yesterdayStart, end: todayStart, options: .strictStartDate)
        let sort = [NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)]

        return try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<(Double, Double, Double), Error>) in
            let query = HKSampleQuery(
                sampleType: sleepType,
                predicate: predicate,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: sort
            ) { _, samples, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                var totalSeconds = 0.0
                var deepSeconds = 0.0
                var remSeconds = 0.0
                let samples = samples as? [HKCategorySample] ?? []
                for sample in samples {
                    let seconds = sample.endDate.timeIntervalSince(sample.startDate)
                    totalSeconds += seconds
                    switch sample.value {
                    case HKCategoryValueSleepAnalysis.asleepDeep.rawValue:
                        deepSeconds += seconds
                    case HKCategoryValueSleepAnalysis.asleepREM.rawValue:
                        remSeconds += seconds
                    default:
                        break
                    }
                }
                if deepSeconds == 0 && totalSeconds > 0 {
                    deepSeconds = totalSeconds * 0.25
                    remSeconds = totalSeconds * 0.25
                }
                continuation.resume(
                    returning: (totalSeconds / 3600.0, deepSeconds / 60.0, remSeconds / 60.0)
                )
            }
            self.healthStore.execute(query)
        }
    }

    public func fetchRecentHealthKitWorkouts(limit: Int = 20) async throws -> [HKWorkout] {
        let workoutType = HKObjectType.workoutType()
        let startDate = Calendar.current.date(byAdding: .day, value: -90, to: Date()) ?? Date()
        let predicate = HKQuery.predicateForSamples(withStart: startDate, end: Date(), options: .strictStartDate)
        let sort = [NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)]

        return try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<[HKWorkout], Error>) in
            let query = HKSampleQuery(
                sampleType: workoutType,
                predicate: predicate,
                limit: limit,
                sortDescriptors: sort
            ) { _, samples, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                continuation.resume(returning: samples as? [HKWorkout] ?? [])
            }
            self.healthStore.execute(query)
        }
    }

    public func saveCompletedStrengthWorkout(_ session: CompletedWorkoutSession) async throws -> UUID {
        let metadata: [String: Any] = [
            HKMetadataKeyWorkoutBrandName: "Track My Workouts",
            "track_my_workouts_session_id": session.id.uuidString
        ]

        let totalEnergy = HKQuantity(unit: .kilocalorie(), doubleValue: max(0, session.activeEnergyKcal))
        let workout = HKWorkout(
            activityType: session.discipline.healthKitActivityType,
            start: session.startDate,
            end: session.endDate,
            duration: max(1, session.endDate.timeIntervalSince(session.startDate)),
            totalEnergyBurned: totalEnergy,
            totalDistance: nil,
            device: nil,
            metadata: metadata
        )

        try await healthStore.save(workout)

        if let energyType = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned),
           session.activeEnergyKcal > 0 {
            let energySample = HKQuantitySample(
                type: energyType,
                quantity: totalEnergy,
                start: session.startDate,
                end: session.endDate
            )
            try? await healthStore.save(energySample)
        }

        if let hrSamples = session.buildHeartRateSamples(), !hrSamples.isEmpty {
            try? await healthStore.save(hrSamples)
        }

        return workout.uuid
    }

    // MARK: - Private helpers

    private func ageFromDOB() -> Int? {
        guard let components = cachedDOBComponents ?? (try? healthStore.dateOfBirthComponents()),
              let dateOfBirth = Calendar.current.date(from: components) else { return nil }
        return Calendar.current.dateComponents([.year], from: dateOfBirth, to: Date()).year
    }

    private func fetchMostRecentQuantitySample(for identifier: HKQuantityTypeIdentifier) async throws -> HKQuantitySample? {
        guard let type = HKQuantityType.quantityType(forIdentifier: identifier) else { return nil }
        let predicate = HKQuery.predicateForSamples(withStart: Date.distantPast, end: Date(), options: .strictEndDate)
        let sort = [NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)]

        return try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<HKQuantitySample?, Error>) in
            let query = HKSampleQuery(sampleType: type, predicate: predicate, limit: 1, sortDescriptors: sort) { _, samples, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                continuation.resume(returning: samples?.first as? HKQuantitySample)
            }
            self.healthStore.execute(query)
        }
    }

    private func fetchQuantitySeries(
        for identifier: HKQuantityTypeIdentifier,
        unit: HKUnit,
        days: Int
    ) async throws -> [(date: Date, value: Double)] {
        guard let type = HKQuantityType.quantityType(forIdentifier: identifier) else {
            throw NSError(
                domain: "HealthKitService",
                code: 1,
                userInfo: [NSLocalizedDescriptionKey: "Unknown quantity type."]
            )
        }
        let startDate = Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        let predicate = HKQuery.predicateForSamples(withStart: startDate, end: Date(), options: .strictStartDate)
        let sort = [NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: true)]

        return try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<[(date: Date, value: Double)], Error>) in
            let query = HKSampleQuery(sampleType: type, predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: sort) { _, samples, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                let mapped: [(date: Date, value: Double)] = (samples as? [HKQuantitySample] ?? []).map { sample in
                    (date: sample.startDate, value: sample.quantity.doubleValue(for: unit))
                }
                continuation.resume(returning: mapped)
            }
            self.healthStore.execute(query)
        }
    }
}

private extension CompletedWorkoutSession {
    func buildHeartRateSamples() -> [HKQuantitySample]? {
        guard recordedWithAppleWatch else { return nil }
        guard let type = HKQuantityType.quantityType(forIdentifier: .heartRate) else { return nil }
        let unit = HKUnit.count().unitDivided(by: .minute())
        let maxHR = max(fallbackMaxHR(), 70)

        var samples: [HKQuantitySample] = []
        let totalSeconds = max(0, zoneDurationsSeconds.values.reduce(0, +))
        guard totalSeconds > 0 else { return nil }

        var cursor = startDate
        let sortedZones = zoneDurationsSeconds.sorted(by: { $0.key < $1.key })

        for (zone, duration) in sortedZones {
            let upper = HeartRateZoneCalculator.zoneBounds(
                for: HeartRateZone(rawValue: zone) ?? .zone1,
                maxHR: maxHR,
                restingHR: nil
            ).upperBound
            let representativeHR = min(max(upper, 70), 220)

            var remaining = duration
            while remaining > 0, cursor < endDate {
                let chunk = min(30, remaining)
                let chunkEnd = min(cursor.addingTimeInterval(chunk), endDate)
                let sample = HKQuantitySample(
                    type: type,
                    quantity: HKQuantity(unit: unit, doubleValue: representativeHR),
                    start: cursor,
                    end: chunkEnd
                )
                samples.append(sample)
                cursor = chunkEnd
                remaining -= chunk
            }
        }

        return samples.isEmpty ? nil : samples
    }

    private func fallbackMaxHR() -> Double {
        if let age = Self.userAgeFromPreferences() {
            return HeartRateZoneCalculator.estimatedMaxHeartRate(age: age)
        }
        return 190.0
    }

    private static func userAgeFromPreferences() -> Int? {
        guard let defaults = UserDefaults(suiteName: AppIdentifiers.appGroupID) else { return nil }
        let day = defaults.integer(forKey: AppIdentifiers.SharedStorageKeys.userDateOfBirthDay.rawValue)
        let month = defaults.integer(forKey: AppIdentifiers.SharedStorageKeys.userDateOfBirthMonth.rawValue)
        let year = defaults.integer(forKey: AppIdentifiers.SharedStorageKeys.userDateOfBirthYear.rawValue)
        guard year > 1900 else { return nil }
        let components = DateComponents(year: year, month: month, day: day)
        guard let dob = Calendar.current.date(from: components) else { return nil }
        return Calendar.current.dateComponents([.year], from: dob, to: Date()).year
    }
}
