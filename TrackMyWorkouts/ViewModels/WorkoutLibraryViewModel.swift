import Foundation
import SwiftUI

@MainActor
public final class WorkoutLibraryViewModel: ObservableObject {
    @Published public private(set) var customRoutines: [WorkoutRoutineTemplate] = []
    @Published public private(set) var presetRoutines: [WorkoutRoutineTemplate] = []
    @Published public private(set) var recommendedRoutine: WorkoutRoutineTemplate?
    @Published public private(set) var isLoading = false
    @Published public private(set) var errorMessage: String?

    private let container: AppDependencyContainer

    public init(container: AppDependencyContainer? = nil) {
        self.container = container ?? .shared
    }

    public func refresh() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            customRoutines = try container.persistenceController.fetchCustomRoutines()
            presetRoutines = DefaultExerciseCatalog.presetRoutines
            await computeRecommendedRoutine()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    public func saveRoutine(_ routine: WorkoutRoutineTemplate) async -> Bool {
        do {
            _ = try await container.persistenceController.saveCustomRoutine(routine)
            await refresh()
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    public func deleteRoutine(_ routine: WorkoutRoutineTemplate) async -> Bool {
        do {
            try await container.persistenceController.deleteCustomRoutine(routine)
            await refresh()
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    public func fetchRecommendedRoutine(for discipline: WorkoutDiscipline) async -> WorkoutRoutineTemplate? {
        await computeRecommendedRoutine(for: discipline)
        return recommendedRoutine
    }

    public func allRoutines(for tier: SubscriptionTier) -> [WorkoutRoutineTemplate] {
        let custom = customRoutines.filter { $0.requiredTier <= tier }
        let preset = presetRoutines.filter { $0.requiredTier <= tier }
        return custom + preset
    }

    // MARK: - Private

    private func computeRecommendedRoutine(for discipline: WorkoutDiscipline? = nil) async {
        let target = discipline ?? (todaysRecommendedDiscipline() ?? .strengthHypertrophy)
        let filteredPresets = presetRoutines.filter { $0.discipline == target && $0.requiredTier <= container.subscriptionTier() }
        recommendedRoutine = filteredPresets.first
        if recommendedRoutine == nil {
            let fallback = presetRoutines.first { $0.requiredTier <= container.subscriptionTier() }
            recommendedRoutine = fallback
        }
    }

    private func todaysRecommendedDiscipline() -> WorkoutDiscipline? {
        let reports = (try? container.persistenceController.fetchRecentReadinessReports(limit: 1)) ?? []
        return reports.first?.recommendedDiscipline
    }
}
