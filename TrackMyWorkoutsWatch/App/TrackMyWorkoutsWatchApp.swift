import SwiftUI

@main
struct TrackMyWorkoutsWatchApp: App {
    @StateObject private var sessionManager = WatchWorkoutSessionManager()
    @StateObject private var connectivityClient = WatchConnectivityClient.shared

    var body: some Scene {
        WindowGroup {
            WatchRootPagingView()
                .environmentObject(sessionManager)
                .environmentObject(connectivityClient)
                .task {
                    #if DEBUG
                    guard ProcessInfo.processInfo.arguments.contains("-TMWStartWorkoutOnLaunch"),
                          !sessionManager.isWorkoutActive else { return }
                    await sessionManager.startWorkoutSession(
                        title: "Strength & Hypertrophy",
                        discipline: .strengthHypertrophy,
                        maxHeartRate: 190,
                        restingHeartRate: nil
                    )
                    #endif
                }
        }
    }
}
