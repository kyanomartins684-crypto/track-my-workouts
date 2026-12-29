import Foundation
import WatchConnectivity

@MainActor
public final class PhoneConnectivityManager: NSObject, ObservableObject, WCSessionDelegate {
    public static let shared = PhoneConnectivityManager()

    @Published public private(set) var isWatchPaired: Bool = false
    @Published public private(set) var isWatchAppInstalled: Bool = false
    @Published public private(set) var isWatchReachable: Bool = false
    @Published public private(set) var lastWatchSyncDate: Date?
    @Published public private(set) var watchBatteryPercentage: Int?

    public let incomingActions: AsyncStream<WatchWireAction>
    private let incomingContinuation: AsyncStream<WatchWireAction>.Continuation

    private var session: WCSession?
    private var bufferedGuaranteed: [WatchWireAction] = []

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

    public var isSessionActive: Bool {
        WCSession.isSupported() && WCSession.default.activationState == .activated
    }

    // MARK: - Outbound

    public func sendRealTimeAction(_ action: WatchWireAction) {
        guard let session = session, session.isReachable else {
            sendGuaranteedAction(action)
            return
        }
        let data = Self.encode(action)
        session.sendMessageData(data, replyHandler: nil) { _ in
            Task { @MainActor [weak self] in
                self?.sendGuaranteedAction(action)
            }
        }
        lastWatchSyncDate = Date()
    }

    public func sendGuaranteedAction(_ action: WatchWireAction) {
        let data = Self.encode(action)

        if let session = session, session.isReachable {
            session.sendMessageData(data, replyHandler: nil) { _ in
                // Delivery failed; fall through to the queued channel below.
            }
        }
        session?.transferUserInfo([WatchWireEnvelope.transferKey: data])
        lastWatchSyncDate = Date()
    }

    // MARK: - WCSessionDelegate

    public nonisolated func session(
        _ session: WCSession,
        activationDidCompleteWith activationState: WCSessionActivationState,
        error: Error?
    ) {
        let paired = session.isPaired
        let installed = session.isWatchAppInstalled
        let reachable = session.isReachable
        Task { @MainActor [weak self] in
            guard let self = self else { return }
            self.isWatchPaired = paired
            self.isWatchAppInstalled = installed
            self.isWatchReachable = reachable
            self.lastWatchSyncDate = Date()
        }
    }

    public nonisolated func sessionReachabilityDidChange(_ session: WCSession) {
        let reachable = session.isReachable
        Task { @MainActor [weak self] in
            self?.isWatchReachable = reachable
            self?.lastWatchSyncDate = Date()
        }
    }

    public nonisolated func sessionWatchStateDidChange(_ session: WCSession) {
        let paired = session.isPaired
        let installed = session.isWatchAppInstalled
        Task { @MainActor [weak self] in
            self?.isWatchPaired = paired
            self?.isWatchAppInstalled = installed
        }
    }

    public nonisolated func sessionDidBecomeInactive(_ session: WCSession) {
        Task { @MainActor [weak self] in
            self?.lastWatchSyncDate = Date()
        }
    }

    public nonisolated func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }

    public nonisolated func session(_ session: WCSession, didReceiveMessageData messageData: Data) {
        Self.handleIncoming(messageData)
    }

    public nonisolated func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
        if let data = userInfo[WatchWireEnvelope.transferKey] as? Data {
            Self.handleIncoming(data)
        }
    }

    public nonisolated func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        if let data = applicationContext[WatchWireEnvelope.applicationContextKey] as? Data {
            Self.handleIncoming(data)
        }
    }

    // MARK: - Helpers

    private static func encode(_ action: WatchWireAction) -> Data {
        (try? JSONEncoder().encode(WatchWireEnvelope(action: action))) ?? Data()
    }

    private nonisolated static func handleIncoming(_ data: Data) {
        guard let envelope = try? JSONDecoder().decode(WatchWireEnvelope.self, from: data) else { return }
        let action = envelope.action
        Task { @MainActor in
            shared.lastWatchSyncDate = Date()
            shared.incomingContinuation.yield(action)
        }
    }
}
