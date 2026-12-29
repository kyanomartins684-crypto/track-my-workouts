import Foundation
import WatchConnectivity

@MainActor
public final class WatchConnectivityClient: NSObject, ObservableObject, WCSessionDelegate {
    public static let shared = WatchConnectivityClient()

    @Published public private(set) var isReachable = false
    @Published public private(set) var lastPhoneSync: Date?
    @Published public private(set) var activationState: WCSessionActivationState = .notActivated

    public let incomingActions: AsyncStream<WatchWireAction>
    private let incomingContinuation: AsyncStream<WatchWireAction>.Continuation

    private var session: WCSession?

    private override init() {
        let pair = AsyncStream<WatchWireAction>.makeStream()
        incomingActions = pair.stream
        incomingContinuation = pair.continuation
        super.init()
    }

    public func activateSession() {
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        session.delegate = self
        session.activate()
        self.session = session
    }

    // MARK: - Outbound

    public func sendAction(_ action: WatchWireAction) {
        let data = Self.encode(action)
        guard let session = session else { return }

        if session.isReachable {
            session.sendMessageData(data, replyHandler: nil) { _ in
                // Fall through to the queued channel below on failure.
            }
        }
        session.transferUserInfo([WatchWireEnvelope.transferKey: data])
        lastPhoneSync = Date()
    }

    public func sendTelemetry(_ packet: LiveTelemetryPacket) {
        sendAction(.telemetryStreamUpdate(packet: packet))
    }

    public func sendSetCompletion(
        exerciseBlockID: UUID,
        setEntryID: UUID,
        completedReps: Int,
        weightKg: Double,
        rpe: Double
    ) {
        sendAction(.watchLoggedSetCompletion(
            exerciseBlockID: exerciseBlockID,
            setEntryID: setEntryID,
            completedReps: completedReps,
            weightKg: weightKg,
            rpe: rpe
        ))
    }

    public func sendWorkoutFinished(_ session: CompletedWorkoutSession) {
        sendAction(.workoutFinishedPayload(completedSession: session))
    }

    public func requestDataTransfer(_ action: WatchWireAction) async {
        sendAction(action)
    }

    // MARK: - WCSessionDelegate

    public nonisolated func session(
        _ session: WCSession,
        activationDidCompleteWith activationState: WCSessionActivationState,
        error: Error?
    ) {
        let reachable = session.isReachable
        Task { @MainActor [weak self] in
            guard let self = self else { return }
            self.activationState = activationState
            self.isReachable = reachable
            self.lastPhoneSync = Date()
        }
    }

    public nonisolated func sessionReachabilityDidChange(_ session: WCSession) {
        let reachable = session.isReachable
        Task { @MainActor [weak self] in
            self?.isReachable = reachable
            self?.lastPhoneSync = Date()
        }
    }

    public nonisolated func session(_ session: WCSession, didReceiveMessageData messageData: Data) {
        Self.deliver(messageData)
    }

    public nonisolated func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
        if let data = userInfo[WatchWireEnvelope.transferKey] as? Data {
            Self.deliver(data)
        }
    }

    public nonisolated func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        if let data = applicationContext[WatchWireEnvelope.applicationContextKey] as? Data {
            Self.deliver(data)
        }
    }

    // MARK: - Private

    private static func encode(_ action: WatchWireAction) -> Data {
        (try? JSONEncoder().encode(WatchWireEnvelope(action: action))) ?? Data()
    }

    private nonisolated static func deliver(_ data: Data) {
        guard let envelope = try? JSONDecoder().decode(WatchWireEnvelope.self, from: data) else { return }
        let action = envelope.action
        Task { @MainActor in
            shared.lastPhoneSync = Date()
            shared.incomingContinuation.yield(action)
        }
    }
}
