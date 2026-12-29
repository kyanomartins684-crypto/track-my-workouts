import SwiftUI

struct RootNavigationView: View {
    @EnvironmentObject var storeKitManager: StoreKitManager
    @EnvironmentObject var phoneConnectivityManager: PhoneConnectivityManager
    @EnvironmentObject var activeWorkoutViewModel: ActiveWorkoutViewModel

    @State private var selectedTab: Tab = .today
    @State private var showActiveWorkout = false

    enum Tab: String, CaseIterable {
        case today = "Today"
        case workouts = "Workouts"
        case recovery = "Recovery"
        case membership = "Membership"
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                DashboardView()
                    .tabItem {
                        Label(Tab.today.rawValue, systemImage: "house.fill")
                    }
                    .tag(Tab.today)

                WorkoutHubView()
                    .tabItem {
                        Label(Tab.workouts.rawValue, systemImage: "figure.strengthtraining.traditional")
                    }
                    .tag(Tab.workouts)

                AnalyticsHubView()
                    .tabItem {
                        Label(Tab.recovery.rawValue, systemImage: "chart.bar.fill")
                    }
                    .tag(Tab.recovery)

                SubscriptionSettingsView()
                    .tabItem {
                        Label(Tab.membership.rawValue, systemImage: "heart.fill")
                    }
                    .tag(Tab.membership)
            }
            .tint(Theme.voltLime)
            .onOpenURL { url in
                guard let host = url.host else { return }
                switch host {
                case "workouts": selectedTab = .workouts
                case "recovery": selectedTab = .recovery
                case "membership": selectedTab = .membership
                default: selectedTab = .today
                }
            }

            VStack {
                Spacer()
                if activeWorkoutViewModel.phase != .idle && activeWorkoutViewModel.phase != .complete {
                    activeWorkoutBanner
                }
            }
            .background(
                GeometryReader { geo in
                    Color.clear.preference(
                        key: BottomSafeAreaKey.self,
                        value: geo.frame(in: .global).height
                    )
                }
            )
        }
        .sheet(isPresented: $showActiveWorkout) {
            ActiveWorkoutHostView()
        }
    }

    private var activeWorkoutBanner: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: "heart.fill")
                    .foregroundColor(Theme.electricCyan)
                Text(activeWorkoutViewModel.workoutTitle)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white)
                Spacer()
                Text(FormattingExtensions.formattedDuration(seconds: activeWorkoutViewModel.elapsedSeconds))
                    .font(.system(size: 13, weight: .medium, design: .monospaced))
                    .foregroundColor(.white.opacity(0.9))
                Button {
                    showActiveWorkout = true
                } label: {
                    Text("Resume")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Theme.voltLime)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 5)
                        .background(Theme.voltLime.opacity(0.15).clipShape(Capsule()))
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Theme.cardElevated.ignoresSafeArea(edges: .bottom).opacity(0.96))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Theme.borderHairline, lineWidth: 1)
            )
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 52)
    }

    private func tabIcon(for tab: Tab) -> String {
        switch tab {
        case .today: return "house.fill"
        case .workouts: return "figure.strengthtraining.traditional"
        case .recovery: return "chart.bar.fill"
        case .membership: return "heart.fill"
        }
    }
}

private struct BottomSafeAreaKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}
