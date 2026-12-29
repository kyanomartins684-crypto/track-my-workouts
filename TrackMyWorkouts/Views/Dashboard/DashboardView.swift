import SwiftUI

@MainActor
struct DashboardView: View {
    @EnvironmentObject var container: AppDependencyContainer
    @StateObject private var viewModel: DashboardViewModel
    @State private var showOnboarding = false
    @State private var showPaywall = false

    init() {
        _viewModel = StateObject(wrappedValue: DashboardViewModel(container: AppDependencyContainer.shared))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    headerSection
                    if let notice = viewModel.healthDataNotice {
                        healthNoticeCard(notice)
                    }
                    if let brief = viewModel.todaysBrief {
                        readinessSection(brief)
                        if brief.state == .recoveryNeeded {
                            restDaySection
                        }
                        trainingLoadSection
                        quickStartSection
                    } else if viewModel.isLoading {
                        ProgressView()
                            .tint(Theme.voltLime)
                            .frame(maxWidth: .infinity, minHeight: 280)
                    } else if let error = viewModel.errorMessage {
                        ErrorCard(message: error) {
                            Task { await viewModel.refresh() }
                        }
                    } else {
                        noDataSection
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .padding(.bottom, 80)
            }
            .background(Theme.canvasObsidian.ignoresSafeArea())
            .navigationTitle("Today")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showPaywall = true
                    } label: {
                        Text(container.subscriptionTier().shortName)
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .foregroundColor(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(TierBadgeBackground(tier: container.subscriptionTier()))
                            .clipShape(Capsule())
                    }
                }
            }
            .refreshable {
                await viewModel.refresh()
            }
            .task {
                if container.sharedDefaults?.bool(forKey: AppIdentifiers.SharedStorageKeys.onboardingCompleted.rawValue) != true {
                    showOnboarding = true
                }
                await viewModel.refresh()
            }
            .sheet(isPresented: $showOnboarding) {
                OnboardingFlowView()
            }
            .sheet(isPresented: $showPaywall) {
                SubscriptionPaywallView()
            }
        }
    }

    private var noDataSection: some View {
        VStack(spacing: 12) {
            Image(systemName: "heart.text.square")
                .font(.system(size: 32, weight: .semibold))
                .foregroundColor(Theme.textMuted)
            Text("No data yet")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
            Text("Allow Health access in Settings to see readiness, heart rate and sleep.")
                .font(.system(size: 13, weight: .regular))
                .foregroundColor(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(Theme.cardElevated.clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous)))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Theme.borderHairline, lineWidth: 1)
        )
    }

    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(DateFormatter.localizedString(from: Date(), dateStyle: .full, timeStyle: .none))
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Theme.textSecondary)
            }
            Spacer()
            WatchSyncStatusPill(connection: viewModel.todaysBrief?.watchConnection)
        }
        .padding(.horizontal, 4)
    }

    private func readinessSection(_ brief: DashboardViewModel.DailyBrief) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Readiness Score")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Theme.textSecondary)
                    Text("\(brief.score)")
                        .font(.system(size: 38, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    StatePill(state: brief.state)
                    Text(brief.state.descriptionText)
                        .font(.system(size: 11, weight: .regular))
                        .foregroundColor(Theme.textMuted)
                        .multilineTextAlignment(.trailing)
                }
            }

            ReadinessGaugeCard(score: brief.score, state: brief.state)

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                MetricStatTile(
                    icon: "waveform.path.ecg",
                    label: "HRV",
                    value: FormattingExtensions.formattedHRVDeltas(latest: brief.hrvMs, baseline: 40),
                    trend: brief.hrvMs > 40 ? .up : .down
                )
                MetricStatTile(
                    icon: "heart.fill",
                    label: "Resting HR",
                    value: "\(Int(brief.rhrBPM)) BPM",
                    trend: brief.rhrBPM < 60 ? .down : .up
                )
                MetricStatTile(
                    icon: "bed.double.fill",
                    label: "Sleep",
                    value: FormattingExtensions.formattedSleepHours(brief.sleepHours),
                    trend: brief.sleepHours >= 7 ? .up : .down
                )
                MetricStatTile(
                    icon: "scalemass.fill",
                    label: "ACWR",
                    value: FormattingExtensions.formattedACWR(brief.acwr),
                    trend: (brief.acwr >= 0.8 && brief.acwr <= 1.3) ? .stable : .up
                )
            }

            Button {
                Task {
                    let ok = await viewModel.launchRecommendedWorkout()
                    if ok {
                        showPaywall = false
                    }
                }
            } label: {
                HStack {
                    Image(systemName: "play.fill")
                    Text("Start \(brief.recommended.displayName)")
                        .font(.system(size: 15, weight: .semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Spacer()
                    Image(systemName: "ellipses.bubble")
                }
                .foregroundColor(.black)
                .padding(.horizontal, 18)
                .padding(.vertical, 15)
                .background(Theme.voltLime)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .padding(.top, 4)

            Text(brief.explanation)
                .font(.system(size: 13, weight: .regular))
                .foregroundColor(Theme.textSecondary)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .telemetryCardStyle()
        .telemetryCardShadow()
        .padding(.bottom, 8)
    }

    private func healthNoticeCard(_ message: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "heart.slash.fill")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Theme.amber)
            VStack(alignment: .leading, spacing: 4) {
                Text("Health data is missing")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Theme.amber)
                Text(message)
                    .font(.system(size: 13, weight: .regular))
                    .foregroundColor(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .background(Theme.amber.opacity(0.10))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Theme.amber.opacity(0.35), lineWidth: 1)
        )
    }

    private var restDaySection: some View {
        let weekAgo = Date().addingTimeInterval(-7 * 24 * 60 * 60)
        let weeklyCount = viewModel.recentSessions.filter { $0.startDate >= weekAgo }.count
        return RestDayBanner(
            goal: container.trainingGoal(),
            level: container.experienceLevel(),
            weeklySessions: weeklyCount,
            targetWeekly: container.targetWeeklyWorkouts()
        )
    }

    private var trainingLoadSection: some View {
        WeeklyTrainingLoadChartCard(
            sessions: viewModel.recentSessions,
            viewModel: container.analyticsViewModel
        )
    }

    private var quickStartSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Quick Start")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)
            QuickStartRoutineCarousel(
                routines: container.workoutLibraryViewModel.allRoutines(for: container.subscriptionTier())
            )
        }
        .telemetryCardStyle()
        .padding(.bottom, 8)
    }
}

struct StatePill: View {
    let state: ReadinessState

    var body: some View {
        Text(state.displayName)
            .font(.system(size: 11, weight: .bold, design: .monospaced))
            .foregroundColor(stateColor.foregroundColor)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(stateColor.background.opacity(0.9).clipShape(Capsule()))
    }

    private var stateColor: (foregroundColor: Color, background: Color) {
        switch state {
        case .peakPrime: return (Theme.voltLime, Theme.voltLime.opacity(0.15))
        case .readyToTrain: return (Theme.electricCyan, Theme.electricCyan.opacity(0.15))
        case .moderateStrain: return (Color(red: 0.96, green: 0.62, blue: 0.04), Color(red: 0.96, green: 0.62, blue: 0.04).opacity(0.15))
        case .recoveryNeeded: return (Theme.danger, Theme.danger.opacity(0.15))
        }
    }
}

struct TierBadgeBackground: View {
    let tier: SubscriptionTier

    var body: some View {
        switch tier {
        case .free: return Color.white.opacity(0.15).clipShape(Capsule())
        case .pro: return Theme.electricCyan.opacity(0.2).clipShape(Capsule())
        case .elite: return Theme.voltLime.opacity(0.2).clipShape(Capsule())
        }
    }
}

struct ErrorCard: View {
    let message: String
    let retry: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 28))
                .foregroundColor(Theme.amber)
            Text("Couldn't load your dashboard")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)
            Text(message)
                .font(.system(size: 13, weight: .regular))
                .foregroundColor(Theme.textSecondary)
                .multilineTextAlignment(.center)
            Button {
                retry()
            } label: {
                Text("Try Again")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.black)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Theme.voltLime)
                    .clipShape(Capsule())
            }
        }
        .padding(20)
        .background(Theme.cardElevated.clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous)))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Theme.borderHairline, lineWidth: 1)
        )
    }
}

