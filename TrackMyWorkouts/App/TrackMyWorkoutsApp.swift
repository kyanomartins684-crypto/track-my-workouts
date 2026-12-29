import SwiftUI

@main
struct TrackMyWorkoutsApp: App {
    @StateObject private var container = AppDependencyContainer.shared
    @State private var acceptedLegalVersion: String? = AppDependencyContainer.shared.sharedDefaults?
        .string(forKey: AppIdentifiers.SharedStorageKeys.legalAcceptedVersion.rawValue)

    var body: some Scene {
        WindowGroup {
            Group {
                if acceptedLegalVersion == LegalDocuments.currentVersion {
                    rootContent
                } else {
                    LegalConsentGateView {
                        acceptedLegalVersion = LegalDocuments.currentVersion
                    }
                    .environmentObject(container)
                }
            }
            .preferredColorScheme(.dark)
        }
    }

    @ViewBuilder
    private var rootContent: some View {
        let base = RootNavigationView()
            .environmentObject(container.storeKitManager)
            .environmentObject(container.healthKitService)
            .environmentObject(container.persistenceController)
            .environmentObject(container.phoneConnectivityManager)
            .environmentObject(container.hapticAndSoundCoach)
            .environmentObject(container.activeWorkoutViewModel)
            .environmentObject(container)

        if #available(iOS 16.2, *) {
            base.environmentObject(container.liveActivityCoordinator)
        } else {
            base
        }
    }
}
