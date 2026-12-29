import Foundation
import CoreData

@MainActor
public final class PersistenceController: ObservableObject {
    public static let shared = PersistenceController()

    public let viewContext: NSManagedObjectContext

    private let model: NSManagedObjectModel
    private let container: NSPersistentCloudKitContainer

    public init() {
        model = Self.createModel()
        container = NSPersistentCloudKitContainer(name: "TrackMyWorkoutsModel", managedObjectModel: model)

        var loadError: Error?
        if let description = container.persistentStoreDescriptions.first {
            description.setOption(true as NSNumber, forKey: NSPersistentStoreRemoteChangeNotificationPostOptionKey)
            description.setOption(true as NSNumber, forKey: NSPersistentHistoryTrackingKey)
        }
        container.loadPersistentStores { _, error in
            loadError = error
        }

        // A store that cannot be opened (for example when the CloudKit entitlement is
        // unavailable) must not take the app down. Fall back to an in-memory store so the
        // session, routine and readiness features keep working for the current run.
        if loadError != nil {
            if let description = container.persistentStoreDescriptions.first {
                description.url = URL(fileURLWithPath: "/dev/null")
            }
            container.loadPersistentStores { _, error in
                if let error = error as NSError? {
                    assertionFailure("In-memory persistence failed: \(error)")
                }
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        viewContext = container.viewContext
    }

    public func newBackgroundContext() -> NSManagedObjectContext {
        let context = container.newBackgroundContext()
        context.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        return context
    }

    // MARK: - Session CRUD

    public func saveCompletedSession(_ session: CompletedWorkoutSession) async throws -> UUID {
        let context = newBackgroundContext()
        try await context.perform {
            let entity = CDWorkoutSessionEntity(context: context)
            entity.id = session.id.uuidString
            entity.title = session.title
            entity.disciplineRaw = session.discipline.rawValue
            entity.startDate = session.startDate
            entity.endDate = session.endDate
            entity.durationSeconds = session.durationSeconds
            entity.averageHeartRateBPM = session.averageHeartRateBPM
            entity.peakHeartRateBPM = session.peakHeartRateBPM
            entity.activeEnergyKcal = session.activeEnergyKcal
            entity.totalVolumeKg = session.totalVolumeKg
            entity.trainingImpulseTRIMP = session.trainingImpulseTRIMP
            entity.recordedWithAppleWatch = session.recordedWithAppleWatch
            entity.healthKitWorkoutUUID = session.healthKitWorkoutUUID?.uuidString
            entity.routineTemplateID = session.routineTemplateID?.uuidString
            entity.exerciseBlocksData = try JSONEncoder().encode(session.exerciseBlocks)
            entity.zoneDurationsData = try JSONEncoder().encode(session.zoneDurationsSeconds)
            try context.save()
        }
        return session.id
    }

    public func fetchCompletedSessions(limit: Int? = nil) throws -> [CompletedWorkoutSession] {
        let request = NSFetchRequest<CDWorkoutSessionEntity>(entityName: "CDWorkoutSessionEntity")
        request.sortDescriptors = [NSSortDescriptor(key: "startDate", ascending: false)]
        if let limit = limit {
            request.fetchLimit = limit
        }
        let entities = try viewContext.fetch(request)
        return entities.compactMap { entity -> CompletedWorkoutSession? in
            guard let idStr = entity.id,
                  let id = UUID(uuidString: idStr),
                  let disciplineRaw = entity.disciplineRaw,
                  let discipline = WorkoutDiscipline(rawValue: disciplineRaw),
                  let startDate = entity.startDate,
                  let endDate = entity.endDate,
                  let blocksData = entity.exerciseBlocksData,
                  let blocks = try? JSONDecoder().decode([ExerciseLogBlock].self, from: blocksData),
                  let zoneData = entity.zoneDurationsData,
                  let zones = try? JSONDecoder().decode([Int: TimeInterval].self, from: zoneData) else {
                return nil
            }
            return CompletedWorkoutSession(
                id: id,
                routineTemplateID: entity.routineTemplateID.flatMap { UUID(uuidString: $0) },
                title: entity.title ?? "",
                discipline: discipline,
                startDate: startDate,
                endDate: endDate,
                durationSeconds: entity.durationSeconds,
                exerciseBlocks: blocks,
                averageHeartRateBPM: entity.averageHeartRateBPM,
                peakHeartRateBPM: entity.peakHeartRateBPM,
                activeEnergyKcal: entity.activeEnergyKcal,
                totalVolumeKg: entity.totalVolumeKg,
                trainingImpulseTRIMP: entity.trainingImpulseTRIMP,
                zoneDurationsSeconds: zones,
                recordedWithAppleWatch: entity.recordedWithAppleWatch,
                healthKitWorkoutUUID: entity.healthKitWorkoutUUID.flatMap { UUID(uuidString: $0) }
            )
        }
    }

    // MARK: - Routine CRUD

    public func saveCustomRoutine(_ routine: WorkoutRoutineTemplate) async throws -> UUID {
        let context = newBackgroundContext()
        try await context.perform {
            let entity = CDCustomRoutineEntity(context: context)
            entity.id = routine.id.uuidString
            entity.name = routine.name
            entity.subtitle = routine.subtitle
            entity.disciplineRaw = routine.discipline.rawValue
            entity.estimatedDurationMinutes = Int32(routine.estimatedDurationMinutes)
            entity.exercisesData = try JSONEncoder().encode(routine.exercises)
            entity.requiredTierRaw = Int16(routine.requiredTier.rawValue)
            entity.isSystemPreset = routine.isSystemPreset
            try context.save()
        }
        return routine.id
    }

    public func fetchCustomRoutines() throws -> [WorkoutRoutineTemplate] {
        let request = NSFetchRequest<CDCustomRoutineEntity>(entityName: "CDCustomRoutineEntity")
        request.sortDescriptors = [NSSortDescriptor(key: "name", ascending: true)]
        let entities = try viewContext.fetch(request)
        return entities.compactMap { entity -> WorkoutRoutineTemplate? in
            guard let idStr = entity.id,
                  let id = UUID(uuidString: idStr),
                  let disciplineRaw = entity.disciplineRaw,
                  let discipline = WorkoutDiscipline(rawValue: disciplineRaw),
                  let exercisesData = entity.exercisesData,
                  let exercises = try? JSONDecoder().decode([ExerciseLogBlock].self, from: exercisesData) else {
                return nil
            }
            return WorkoutRoutineTemplate(
                id: id,
                name: entity.name ?? "",
                subtitle: entity.subtitle ?? "",
                discipline: discipline,
                estimatedDurationMinutes: Int(entity.estimatedDurationMinutes),
                exercises: exercises,
                requiredTier: SubscriptionTier(rawValue: Int(entity.requiredTierRaw)) ?? .free,
                isSystemPreset: entity.isSystemPreset
            )
        }
    }

    public func deleteCustomRoutine(_ routine: WorkoutRoutineTemplate) async throws {
        let context = newBackgroundContext()
        try await context.perform {
            let request = NSFetchRequest<CDCustomRoutineEntity>(entityName: "CDCustomRoutineEntity")
            request.predicate = NSPredicate(format: "id == %@", routine.id.uuidString)
            if let entity = try? context.fetch(request).first {
                context.delete(entity)
                try context.save()
            }
        }
    }

    // MARK: - Readiness CRUD

    public func saveReadinessReport(_ report: DailyReadinessReport) async throws {
        let context = newBackgroundContext()
        try await context.perform {
            let entity = CDDailyReadinessEntity(context: context)
            entity.id = report.id.uuidString
            entity.date = report.date
            entity.overallScore = Int16(report.overallScore)
            entity.readinessStateRaw = report.readinessState.rawValue
            entity.latestHRVMilliseconds = report.latestHRVMilliseconds
            entity.baselineHRVMilliseconds = report.baselineHRVMilliseconds
            entity.hrvPercentageDelta = report.hrvPercentageDelta
            entity.latestRestingHeartRateBPM = report.latestRestingHeartRateBPM
            entity.baselineRestingHeartRateBPM = report.baselineRestingHeartRateBPM
            entity.sleepDurationHours = report.sleepDurationHours
            entity.restorativeSleepMinutes = report.restorativeSleepMinutes
            entity.acuteWorkloadTRIMP = report.acuteWorkloadTRIMP
            entity.chronicWorkloadTRIMP = report.chronicWorkloadTRIMP
            entity.acwrRatio = report.acwrRatio
            entity.coachingHeadline = report.coachingHeadline
            entity.coachingExplanation = report.coachingExplanation
            entity.recommendedDisciplineRaw = report.recommendedDiscipline.rawValue
            try context.save()
        }
    }

    public func fetchRecentReadinessReports(limit: Int = 30) throws -> [DailyReadinessReport] {
        let request = NSFetchRequest<CDDailyReadinessEntity>(entityName: "CDDailyReadinessEntity")
        request.sortDescriptors = [NSSortDescriptor(key: "date", ascending: false)]
        request.fetchLimit = limit
        let entities = try viewContext.fetch(request)
        return entities.compactMap { entity -> DailyReadinessReport? in
            guard let idStr = entity.id,
                  let id = UUID(uuidString: idStr),
                  let date = entity.date,
                  let readinessRaw = entity.readinessStateRaw,
                  let readiness = ReadinessState(rawValue: readinessRaw),
                  let disciplineRaw = entity.recommendedDisciplineRaw,
                  let discipline = WorkoutDiscipline(rawValue: disciplineRaw) else {
                return nil
            }
            return DailyReadinessReport(
                id: id,
                date: date,
                overallScore: Int(entity.overallScore),
                readinessState: readiness,
                latestHRVMilliseconds: entity.latestHRVMilliseconds,
                baselineHRVMilliseconds: entity.baselineHRVMilliseconds,
                hrvPercentageDelta: entity.hrvPercentageDelta,
                latestRestingHeartRateBPM: entity.latestRestingHeartRateBPM,
                baselineRestingHeartRateBPM: entity.baselineRestingHeartRateBPM,
                sleepDurationHours: entity.sleepDurationHours,
                restorativeSleepMinutes: entity.restorativeSleepMinutes,
                acuteWorkloadTRIMP: entity.acuteWorkloadTRIMP,
                chronicWorkloadTRIMP: entity.chronicWorkloadTRIMP,
                acwrRatio: entity.acwrRatio,
                recommendedDiscipline: discipline,
                coachingHeadline: entity.coachingHeadline ?? "",
                coachingExplanation: entity.coachingExplanation ?? ""
            )
        }
    }

    // MARK: - Export

    public func exportAllDataAsJSON() throws -> URL {
        let sessions = try fetchCompletedSessions()
        let reports = try fetchRecentReadinessReports(limit: 500)
        let routines = try fetchCustomRoutines()
        let payload: [String: Any] = [
            "exportedAt": ISO8601DateFormatter().string(from: Date()),
            "sessions": sessions.map { session in
                [
                    "id": session.id.uuidString,
                    "title": session.title,
                    "discipline": session.discipline.rawValue,
                    "startDate": ISO8601DateFormatter().string(from: session.startDate),
                    "endDate": ISO8601DateFormatter().string(from: session.endDate),
                    "durationSeconds": session.durationSeconds,
                    "averageHeartRateBPM": session.averageHeartRateBPM,
                    "peakHeartRateBPM": session.peakHeartRateBPM,
                    "activeEnergyKcal": session.activeEnergyKcal,
                    "totalVolumeKg": session.totalVolumeKg,
                    "trainingImpulseTRIMP": session.trainingImpulseTRIMP,
                    "recordedWithAppleWatch": session.recordedWithAppleWatch,
                    "exerciseBlocks": session.exerciseBlocks.map { block in
                        [
                            "exerciseName": block.exercise.name,
                            "primaryMuscle": block.exercise.primaryMuscle.rawValue,
                            "sets": block.sets.map { set in
                                [
                                    "setNumber": set.setNumber,
                                    "targetReps": set.targetReps,
                                    "completedReps": set.completedReps,
                                    "weightKg": set.weightKg,
                                    "rpe": set.rpe,
                                    "isWarmup": set.isWarmup,
                                    "isCompleted": set.isCompleted
                                ]
                            },
                            "totalWorkingVolumeKg": block.totalWorkingVolumeKg,
                            "completedSetsCount": block.completedSetsCount,
                            "bestEstimated1RMKg": block.bestEstimated1RMKg
                        ]
                    }
                ]
            },
            "readinessReports": reports.map { report in
                [
                    "date": ISO8601DateFormatter().string(from: report.date),
                    "overallScore": report.overallScore,
                    "readinessState": report.readinessState.rawValue,
                    "latestHRVMilliseconds": report.latestHRVMilliseconds,
                    "baselineHRVMilliseconds": report.baselineHRVMilliseconds,
                    "latestRestingHeartRateBPM": report.latestRestingHeartRateBPM,
                    "baselineRestingHeartRateBPM": report.baselineRestingHeartRateBPM,
                    "sleepDurationHours": report.sleepDurationHours,
                    "acwrRatio": report.acwrRatio
                ]
            },
            "customRoutines": routines.map { routine in
                [
                    "id": routine.id.uuidString,
                    "name": routine.name,
                    "subtitle": routine.subtitle,
                    "discipline": routine.discipline.rawValue,
                    "estimatedDurationMinutes": routine.estimatedDurationMinutes,
                    "exercises": routine.exercises.map { block in
                        [
                            "exerciseName": block.exercise.name,
                            "primaryMuscle": block.exercise.primaryMuscle.rawValue,
                            "sets": block.sets.map { set in
                                [
                                    "setNumber": set.setNumber,
                                    "targetReps": set.targetReps,
                                    "completedReps": set.completedReps,
                                    "weightKg": set.weightKg
                                ]
                            }
                        ]
                    }
                ]
            }
        ]
        let data = try JSONSerialization.data(withJSONObject: payload, options: [.prettyPrinted, .sortedKeys])
        let fileURL = try temporaryExportURL(prefix: "tmw_export_json_")
        try data.write(to: fileURL)
        return fileURL
    }

    public func exportAllDataAsCSV() throws -> URL {
        let sessions = try fetchCompletedSessions()
        var csv = "SessionID,Title,Discipline,StartDate,EndDate,DurationSeconds,AverageBPM,PeakBPM,ActiveKcal,TotalVolumeKg,TRIMP,RecordedWithWatch\n"
        for session in sessions {
            let row = [
                session.id.uuidString,
                escapeCSV(session.title),
                session.discipline.rawValue,
                ISO8601DateFormatter().string(from: session.startDate),
                ISO8601DateFormatter().string(from: session.endDate),
                String(format: "%.0f", session.durationSeconds),
                String(format: "%.1f", session.averageHeartRateBPM),
                String(format: "%.1f", session.peakHeartRateBPM),
                String(format: "%.1f", session.activeEnergyKcal),
                String(format: "%.1f", session.totalVolumeKg),
                String(format: "%.1f", session.trainingImpulseTRIMP),
                session.recordedWithAppleWatch ? "YES" : "NO"
            ].joined(separator: ",")
            csv += row + "\n"
        }
        let fileURL = try temporaryExportURL(prefix: "tmw_export_csv_")
        try csv.write(to: fileURL, atomically: true, encoding: .utf8)
        return fileURL
    }

    private func escapeCSV(_ value: String) -> String {
        let escaped = value.replacingOccurrences(of: "\"", with: "\"\"")
        return "\"\(escaped)\""
    }

    private func temporaryExportURL(prefix: String) throws -> URL {
        let directory = FileManager.default.temporaryDirectory
        let filename = "\(prefix)\(Date().timeIntervalSince1970).\(prefix.contains("json") ? "json" : "csv")"
        let fileURL = directory.appendingPathComponent(filename)
        return fileURL
    }

    // MARK: - Model generation

    private static func attribute(
        _ name: String,
        type: NSAttributeType,
        defaultValue: Any? = nil
    ) -> NSAttributeDescription {
        let attribute = NSAttributeDescription()
        attribute.name = name
        attribute.attributeType = type
        attribute.isOptional = true
        if let defaultValue = defaultValue {
            attribute.defaultValue = defaultValue
        }
        return attribute
    }

    private static func createModel() -> NSManagedObjectModel {
        let model = NSManagedObjectModel()

        let sessionEntity = NSEntityDescription()
        sessionEntity.name = "CDWorkoutSessionEntity"
        sessionEntity.managedObjectClassName = "CDWorkoutSessionEntity"
        sessionEntity.properties = [
            attribute("id", type: .stringAttributeType),
            attribute("title", type: .stringAttributeType, defaultValue: ""),
            attribute("disciplineRaw", type: .stringAttributeType, defaultValue: ""),
            attribute("startDate", type: .dateAttributeType),
            attribute("endDate", type: .dateAttributeType),
            attribute("durationSeconds", type: .doubleAttributeType, defaultValue: 0.0),
            attribute("averageHeartRateBPM", type: .doubleAttributeType, defaultValue: 0.0),
            attribute("peakHeartRateBPM", type: .doubleAttributeType, defaultValue: 0.0),
            attribute("activeEnergyKcal", type: .doubleAttributeType, defaultValue: 0.0),
            attribute("totalVolumeKg", type: .doubleAttributeType, defaultValue: 0.0),
            attribute("trainingImpulseTRIMP", type: .doubleAttributeType, defaultValue: 0.0),
            attribute("recordedWithAppleWatch", type: .booleanAttributeType, defaultValue: false),
            attribute("healthKitWorkoutUUID", type: .stringAttributeType),
            attribute("routineTemplateID", type: .stringAttributeType),
            attribute("exerciseBlocksData", type: .binaryDataAttributeType),
            attribute("zoneDurationsData", type: .binaryDataAttributeType)
        ]

        let routineEntity = NSEntityDescription()
        routineEntity.name = "CDCustomRoutineEntity"
        routineEntity.managedObjectClassName = "CDCustomRoutineEntity"
        routineEntity.properties = [
            attribute("id", type: .stringAttributeType),
            attribute("name", type: .stringAttributeType, defaultValue: ""),
            attribute("subtitle", type: .stringAttributeType, defaultValue: ""),
            attribute("disciplineRaw", type: .stringAttributeType, defaultValue: ""),
            attribute("estimatedDurationMinutes", type: .integer32AttributeType, defaultValue: 0),
            attribute("exercisesData", type: .binaryDataAttributeType),
            attribute("requiredTierRaw", type: .integer16AttributeType, defaultValue: 0),
            attribute("isSystemPreset", type: .booleanAttributeType, defaultValue: false)
        ]

        let readinessEntity = NSEntityDescription()
        readinessEntity.name = "CDDailyReadinessEntity"
        readinessEntity.managedObjectClassName = "CDDailyReadinessEntity"
        readinessEntity.properties = [
            attribute("id", type: .stringAttributeType),
            attribute("date", type: .dateAttributeType),
            attribute("overallScore", type: .integer16AttributeType, defaultValue: 0),
            attribute("readinessStateRaw", type: .stringAttributeType, defaultValue: ""),
            attribute("latestHRVMilliseconds", type: .doubleAttributeType, defaultValue: 0.0),
            attribute("baselineHRVMilliseconds", type: .doubleAttributeType, defaultValue: 0.0),
            attribute("hrvPercentageDelta", type: .doubleAttributeType, defaultValue: 0.0),
            attribute("latestRestingHeartRateBPM", type: .doubleAttributeType, defaultValue: 0.0),
            attribute("baselineRestingHeartRateBPM", type: .doubleAttributeType, defaultValue: 0.0),
            attribute("sleepDurationHours", type: .doubleAttributeType, defaultValue: 0.0),
            attribute("restorativeSleepMinutes", type: .doubleAttributeType, defaultValue: 0.0),
            attribute("acuteWorkloadTRIMP", type: .doubleAttributeType, defaultValue: 0.0),
            attribute("chronicWorkloadTRIMP", type: .doubleAttributeType, defaultValue: 0.0),
            attribute("acwrRatio", type: .doubleAttributeType, defaultValue: 0.0),
            attribute("coachingHeadline", type: .stringAttributeType, defaultValue: ""),
            attribute("coachingExplanation", type: .stringAttributeType, defaultValue: ""),
            attribute("recommendedDisciplineRaw", type: .stringAttributeType, defaultValue: "")
        ]

        model.entities = [sessionEntity, routineEntity, readinessEntity]
        return model
    }
}

@objc(CDWorkoutSessionEntity)
public class CDWorkoutSessionEntity: NSManagedObject {
    @NSManaged public var id: String?
    @NSManaged public var title: String?
    @NSManaged public var disciplineRaw: String?
    @NSManaged public var startDate: Date?
    @NSManaged public var endDate: Date?
    @NSManaged public var durationSeconds: Double
    @NSManaged public var averageHeartRateBPM: Double
    @NSManaged public var peakHeartRateBPM: Double
    @NSManaged public var activeEnergyKcal: Double
    @NSManaged public var totalVolumeKg: Double
    @NSManaged public var trainingImpulseTRIMP: Double
    @NSManaged public var recordedWithAppleWatch: Bool
    @NSManaged public var healthKitWorkoutUUID: String?
    @NSManaged public var routineTemplateID: String?
    @NSManaged public var exerciseBlocksData: Data?
    @NSManaged public var zoneDurationsData: Data?
}

@objc(CDCustomRoutineEntity)
public class CDCustomRoutineEntity: NSManagedObject {
    @NSManaged public var id: String?
    @NSManaged public var name: String?
    @NSManaged public var subtitle: String?
    @NSManaged public var disciplineRaw: String?
    @NSManaged public var estimatedDurationMinutes: Int32
    @NSManaged public var exercisesData: Data?
    @NSManaged public var requiredTierRaw: Int16
    @NSManaged public var isSystemPreset: Bool
}

@objc(CDDailyReadinessEntity)
public class CDDailyReadinessEntity: NSManagedObject {
    @NSManaged public var id: String?
    @NSManaged public var date: Date?
    @NSManaged public var overallScore: Int16
    @NSManaged public var readinessStateRaw: String?
    @NSManaged public var latestHRVMilliseconds: Double
    @NSManaged public var baselineHRVMilliseconds: Double
    @NSManaged public var hrvPercentageDelta: Double
    @NSManaged public var latestRestingHeartRateBPM: Double
    @NSManaged public var baselineRestingHeartRateBPM: Double
    @NSManaged public var sleepDurationHours: Double
    @NSManaged public var restorativeSleepMinutes: Double
    @NSManaged public var acuteWorkloadTRIMP: Double
    @NSManaged public var chronicWorkloadTRIMP: Double
    @NSManaged public var acwrRatio: Double
    @NSManaged public var coachingHeadline: String?
    @NSManaged public var coachingExplanation: String?
    @NSManaged public var recommendedDisciplineRaw: String?
}
