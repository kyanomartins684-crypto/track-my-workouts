import SwiftUI

struct WatchRootPagingView: View {
    @EnvironmentObject var sessionManager: WatchWorkoutSessionManager
    @State private var selectedPage: Page = .controls

    enum Page: Int, CaseIterable {
        case controls
        case metrics
        case logger
    }

    var body: some View {
        if let completed = sessionManager.lastCompletedSession {
            WatchWorkoutSummaryView(session: completed) {
                sessionManager.clearCompletedSession()
            }
        } else if sessionManager.isWorkoutActive {
            activeTabView
        } else {
            WatchRoutineLauncherView()
        }
    }

    private var activeTabView: some View {
        TabView(selection: $selectedPage) {
            WatchControlsView()
                .tag(Page.controls)

            WatchActiveMetricsView()
                .tag(Page.metrics)

            WatchStrengthSetLoggerView()
                .tag(Page.logger)
        }
        .tabViewStyle(.page)
    }
}
