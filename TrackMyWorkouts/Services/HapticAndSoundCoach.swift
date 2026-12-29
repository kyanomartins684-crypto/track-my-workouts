import AVFoundation
import Foundation
import UIKit

@MainActor
public final class HapticAndSoundCoach: ObservableObject {
    public static let shared = HapticAndSoundCoach()

    @Published public private(set) var isHapticsEnabled: Bool = true
    @Published public private(set) var isSoundEnabled: Bool = true

    private let impactLight = UIImpactFeedbackGenerator(style: .light)
    private let impactMedium = UIImpactFeedbackGenerator(style: .medium)
    private let impactHeavy = UIImpactFeedbackGenerator(style: .heavy)
    private let notification = UINotificationFeedbackGenerator()
    private let selection = UISelectionFeedbackGenerator()

    private var player: AVAudioPlayer?

    private init() {
        impactLight.prepare()
        impactMedium.prepare()
        impactHeavy.prepare()
        notification.prepare()
        selection.prepare()
        configureAudioSession()
    }

    public func applyUserPreferences(sharedDefaults: UserDefaults? = nil) {
        let defaults = sharedDefaults ?? UserDefaults(suiteName: AppIdentifiers.appGroupID)
        isHapticsEnabled = defaults?.bool(forKey: AppIdentifiers.SharedStorageKeys.hapticZoneAlertsEnabled.rawValue) ?? true
        // Sound enabled flag is stored separately if required; for now default true.
        isSoundEnabled = defaults?.bool(forKey: AppIdentifiers.SharedStorageKeys.hapticZoneAlertsEnabled.rawValue) ?? true
    }

    public func playSetCompletion() {
        guard isHapticsEnabled else { return }
        impactMedium.impactOccurred()
    }

    public func playRestTimerStart() {
        guard isHapticsEnabled else { return }
        impactLight.impactOccurred()
    }

    public func playRestTimerExpired() {
        guard isHapticsEnabled else { return }
        notification.notificationOccurred(.warning)
    }

    public func playZoneDriftAboveTarget(zone: HeartRateZone) {
        guard isHapticsEnabled else { return }
        notification.notificationOccurred(.warning)
        playZoneCueAudio(zone: zone, direction: .above)
    }

    public func playZoneDriftBelowTarget(zone: HeartRateZone) {
        guard isHapticsEnabled else { return }
        notification.notificationOccurred(.warning)
        playZoneCueAudio(zone: zone, direction: .below)
    }

    public func playPurchaseSuccess() {
        guard isHapticsEnabled else { return }
        notification.notificationOccurred(.success)
    }

    public func playSelectionChange() {
        guard isHapticsEnabled else { return }
        selection.selectionChanged()
    }

    public func playRepLogRipple() {
        guard isHapticsEnabled else { return }
        impactLight.impactOccurred()
    }

    public func playHeavyConfirm() {
        guard isHapticsEnabled else { return }
        impactHeavy.impactOccurred()
    }

    public func playWarmupCheck() {
        guard isHapticsEnabled else { return }
        impactLight.impactOccurred()
    }

    private func playZoneCueAudio(zone: HeartRateZone, direction: ZoneCueDirection) {
        guard isSoundEnabled else { return }
        // Use a short system beep-like audio cue if available. On iOS 16, we synthesize a brief
        // tone using the system sound server when a bundled asset is unavailable.
        guard let url = Self.systemCueURL(for: zone, direction: direction) else { return }
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.overrideOutputAudioPort(.speaker)
            player = try AVAudioPlayer(contentsOf: url)
            player?.prepareToPlay()
            player?.play()
        } catch {
            // Silently ignore audio failures so workouts never block on sound.
        }
    }

    private func configureAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try session.setActive(false, options: .notifyOthersOnDeactivation)
        } catch {
            // Audio session setup is best-effort.
        }
    }

    private static func systemCueURL(for zone: HeartRateZone, direction: ZoneCueDirection) -> URL? {
        // There is no bundled asset in this codebase; fall back to a silent cue by returning nil,
        // which makes the haptic feedback the primary indicator.
        nil
    }
}

private enum ZoneCueDirection {
    case above
    case below
}
