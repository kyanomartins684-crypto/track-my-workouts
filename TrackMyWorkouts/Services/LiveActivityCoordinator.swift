#if !targetEnvironment(macCatalyst)
import ActivityKit
import Foundation

@available(iOS 16.2, *)
@MainActor
public final class LiveActivityCoordinator: ObservableObject {
    public static let shared = LiveActivityCoordinator()

    @Published public private(set) var isActivityActive: Bool = false

    private var currentActivity: Activity<WorkoutLiveActivityAttributes>?
    private var lastUpdateDate: Date?
    private let minimumUpdateInterval: TimeInterval = 2.5

    private init() {}

    private var activitiesAuthorized: Bool {
        ActivityAuthorizationInfo().areActivitiesEnabled
    }

    public func evaluateStartConditions(tier: SubscriptionTier, allowFreePreview: Bool = false) -> Bool {
        guard activitiesAuthorized else { return false }
        return tier >= .pro || allowFreePreview
    }

    public func startLiveActivity(
        for session: CompletedWorkoutSession,
        initialState: WorkoutLiveActivityAttributes.ContentState,
        tier: SubscriptionTier,
        allowFreePreview: Bool = false
    ) async {
        guard evaluateStartConditions(tier: tier, allowFreePreview: allowFreePreview) else { return }

        await endLiveActivityImmediately()

        let attributes = WorkoutLiveActivityAttributes(
            workoutID: session.id,
            workoutTitle: session.title,
            disciplineSymbol: session.discipline.systemImageName,
            startDate: session.startDate
        )

        do {
            let activity = try Activity.request(
                attributes: attributes,
                content: ActivityContent(state: initialState, staleDate: nil),
                pushType: nil
            )
            currentActivity = activity
            isActivityActive = true
            lastUpdateDate = Date()
        } catch {
            currentActivity = nil
            isActivityActive = false
        }
    }

    public func updateLiveActivity(
        state: WorkoutLiveActivityAttributes.ContentState,
        force: Bool = false
    ) async {
        guard let activity = currentActivity, activity.activityState == .active else { return }

        if !force, let last = lastUpdateDate, Date().timeIntervalSince(last) < minimumUpdateInterval {
            return
        }

        await activity.update(ActivityContent(state: state, staleDate: nil))
        lastUpdateDate = Date()
    }

    public func updateLiveActivityThrottled(
        heartRateBPM: Int,
        zoneNumber: Int,
        zoneShortLabel: String,
        zoneColorHex: String,
        activeCalories: Int,
        currentExerciseName: String,
        setProgressLabel: String,
        restEndDate: Date?,
        isPaused: Bool,
        isWatchConnected: Bool,
        force: Bool = false
    ) async {
        let state = WorkoutLiveActivityAttributes.ContentState(
            heartRateBPM: heartRateBPM,
            zoneNumber: zoneNumber,
            zoneShortLabel: zoneShortLabel,
            zoneColorHex: zoneColorHex,
            activeCalories: activeCalories,
            currentExerciseName: currentExerciseName,
            setProgressLabel: setProgressLabel,
            restEndDate: restEndDate,
            isPaused: isPaused,
            isWatchConnected: isWatchConnected
        )
        await updateLiveActivity(state: state, force: force)
    }

    public func endLiveActivity(
        summaryState: WorkoutLiveActivityAttributes.ContentState,
        dismissalDelaySeconds: TimeInterval = 30
    ) async {
        guard let activity = currentActivity else {
            isActivityActive = false
            return
        }

        let dismissalDate = Date().addingTimeInterval(dismissalDelaySeconds)
        await activity.end(
            ActivityContent(state: summaryState, staleDate: nil),
            dismissalPolicy: .after(dismissalDate)
        )
        currentActivity = nil
        isActivityActive = false
        lastUpdateDate = Date()
    }

    public func endLiveActivityImmediately() async {
        guard let activity = currentActivity else {
            isActivityActive = false
            return
        }
        await activity.end(nil, dismissalPolicy: .immediate)
        currentActivity = nil
        isActivityActive = false
    }
}

#else
import Foundation

@available(iOS 16.2, *)
@MainActor
public final class LiveActivityCoordinator: ObservableObject {
    public static let shared = LiveActivityCoordinator()

    @Published public private(set) var isActivityActive: Bool = false

    private init() {}

    public func evaluateStartConditions(tier: SubscriptionTier, allowFreePreview: Bool = false) -> Bool { false }

    public func startLiveActivity(
        for session: CompletedWorkoutSession,
        initialState: WorkoutLiveActivityAttributes.ContentState,
        tier: SubscriptionTier,
        allowFreePreview: Bool = false
    ) async {}

    public func updateLiveActivity(
        state: WorkoutLiveActivityAttributes.ContentState,
        force: Bool = false
    ) async {}

    public func updateLiveActivityThrottled(
        heartRateBPM: Int,
        zoneNumber: Int,
        zoneShortLabel: String,
        zoneColorHex: String,
        activeCalories: Int,
        currentExerciseName: String,
        setProgressLabel: String,
        restEndDate: Date?,
        isPaused: Bool,
        isWatchConnected: Bool,
        force: Bool = false
    ) async {}

    public func endLiveActivity(
        summaryState: WorkoutLiveActivityAttributes.ContentState,
        dismissalDelaySeconds: TimeInterval = 30
    ) async {}

    public func endLiveActivityImmediately() async {}
}
#endif
