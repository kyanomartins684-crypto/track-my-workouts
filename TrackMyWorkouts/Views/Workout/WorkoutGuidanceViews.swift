import SwiftUI

// MARK: - Pickers (onboarding + settings)

struct TrainingGoalPicker: View {
    @EnvironmentObject var container: AppDependencyContainer
    @State private var selected: TrainingGoal = .generalFitness

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Training Goal")
                .font(Theme.cardTitleFont(15))
                .foregroundColor(Theme.textSecondary)
            VStack(spacing: 8) {
                ForEach(TrainingGoal.allCases) { goal in
                    Button {
                        selected = goal
                        container.sharedDefaults?.set(goal.rawValue, forKey: AppIdentifiers.SharedStorageKeys.trainingGoal.rawValue)
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: goal.systemImage)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(selected == goal ? Theme.buttonTextOnAccent : Theme.accentPrimary)
                                .frame(width: 30, height: 30)
                                .background((selected == goal ? Theme.buttonTextOnAccent.opacity(0.15) : Theme.accentPrimary.opacity(0.14)).clipShape(Circle()))
                            VStack(alignment: .leading, spacing: 2) {
                                Text(goal.displayName)
                                    .font(Theme.bodyFont(15, weight: .semibold))
                                    .foregroundColor(selected == goal ? Theme.buttonTextOnAccent : Theme.textPrimary)
                                Text(goal.summary)
                                    .font(Theme.captionFont(12))
                                    .foregroundColor(selected == goal ? Theme.buttonTextOnAccent.opacity(0.8) : Theme.textSecondary)
                                    .multilineTextAlignment(.leading)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            Spacer(minLength: 0)
                            if selected == goal {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(Theme.buttonTextOnAccent)
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .background(selected == goal ? Theme.accentPrimary : Theme.cardSecondary)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .onAppear { selected = container.trainingGoal() }
    }
}

struct ExperienceLevelPicker: View {
    @EnvironmentObject var container: AppDependencyContainer
    @State private var selected: ExperienceLevel = .beginner

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Experience Level")
                .font(Theme.cardTitleFont(15))
                .foregroundColor(Theme.textSecondary)
            HStack(spacing: 10) {
                ForEach(ExperienceLevel.allCases) { level in
                    Button {
                        selected = level
                        container.sharedDefaults?.set(level.rawValue, forKey: AppIdentifiers.SharedStorageKeys.experienceLevel.rawValue)
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: level.systemImage)
                                .font(.system(size: 18, weight: .semibold))
                            Text(level.displayName)
                                .font(Theme.bodyFont(13, weight: .semibold))
                        }
                        .foregroundColor(selected == level ? Theme.buttonTextOnAccent : Theme.textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(selected == level ? Theme.accentPrimary : Theme.cardSecondary)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
            Text(selected.summary)
                .font(Theme.captionFont(13))
                .foregroundColor(Theme.textSecondary)
        }
        .onAppear { selected = container.experienceLevel() }
    }
}

// MARK: - Settings sheet

struct TrainingPreferencesView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Your goal and level change your warm-ups, cool-downs, rest timers, exercise options and progression advice. Your saved workouts and routines do not change.")
                        .font(Theme.bodyFont(15))
                        .foregroundColor(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    TrainingGoalPicker()
                    ExperienceLevelPicker()
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .background(Theme.canvasObsidian.ignoresSafeArea())
            .navigationTitle("Training Preferences")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundColor(Theme.accentPrimary)
                        .font(Theme.bodyFont(16, weight: .semibold))
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

// MARK: - Session guidance card (Workout hub)

struct SessionGuidanceCard: View {
    @EnvironmentObject var container: AppDependencyContainer
    @State private var weeklySessions = 0

    private var guidance: SessionGuidance {
        WorkoutGuidanceEngine.sessionGuidance(
            for: nil,
            discipline: .strengthHypertrophy,
            level: container.experienceLevel(),
            goal: container.trainingGoal(),
            weeklySessionsLast7Days: weeklySessions,
            targetWeeklyWorkouts: container.targetWeeklyWorkouts()
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            header
            restDayRow
            guidanceBlock(title: "Warm-Up", icon: "figure.flexibility", items: guidance.warmUp)
            Divider().background(Theme.borderHairline)
            guidanceBlock(title: "Cool-Down", icon: "figure.cooldown", items: guidance.coolDown)
            Divider().background(Theme.borderHairline)
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .foregroundColor(Theme.accentPrimary)
                    .frame(width: 24)
                VStack(alignment: .leading, spacing: 3) {
                    Text("Progression")
                        .font(Theme.bodyFont(15, weight: .semibold))
                        .foregroundColor(Theme.textPrimary)
                    Text(guidance.progressionAdvice)
                        .font(Theme.bodyFont(14))
                        .foregroundColor(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "timer")
                    .foregroundColor(Theme.accentPrimary)
                    .frame(width: 24)
                Text(guidance.restAdvice)
                    .font(Theme.bodyFont(14))
                    .foregroundColor(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(18)
        .background(Theme.cardElevated)
        .clipShape(RoundedRectangle(cornerRadius: Theme.cardCorner, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: Theme.cardCorner, style: .continuous)
                .stroke(Theme.borderHairline, lineWidth: 1)
        )
        .padding(.horizontal, 16)
        .onAppear(perform: loadWeeklySessions)
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Your Plan Today")
                    .font(Theme.cardTitleFont(19))
                    .foregroundColor(Theme.textPrimary)
                Text("Matched to \(container.trainingGoal().displayName) · \(container.experienceLevel().displayName)")
                    .font(Theme.captionFont(13))
                    .foregroundColor(Theme.accentPrimary)
            }
            Spacer()
            NavigationLink {
                TrainingPreferencesView()
            } label: {
                Text("Change")
                    .font(Theme.bodyFont(13, weight: .semibold))
                    .foregroundColor(Theme.accentPrimary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(Theme.accentPrimary.opacity(0.14).clipShape(Capsule()))
            }
        }
    }

    private var restDayRow: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: guidance.shouldTakeRestDay ? "bed.double.fill" : "calendar")
                .foregroundColor(guidance.shouldTakeRestDay ? Theme.amber : Theme.accentPrimary)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 3) {
                Text(guidance.shouldTakeRestDay ? "Rest Day" : "Rest Days")
                    .font(Theme.bodyFont(15, weight: .semibold))
                    .foregroundColor(guidance.shouldTakeRestDay ? Theme.amber : Theme.textPrimary)
                Text(guidance.restDayAdvice)
                    .font(Theme.bodyFont(14))
                    .foregroundColor(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background((guidance.shouldTakeRestDay ? Theme.amber : Theme.accentPrimary).opacity(0.10))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func guidanceBlock(title: String, icon: String, items: [GuidanceItem]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .foregroundColor(Theme.accentPrimary)
                    .frame(width: 24)
                Text(title)
                    .font(Theme.bodyFont(15, weight: .semibold))
                    .foregroundColor(Theme.textPrimary)
            }
            ForEach(items) { item in
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.title)
                        .font(Theme.bodyFont(14, weight: .semibold))
                        .foregroundColor(Theme.textPrimary.opacity(0.95))
                    Text(item.detail)
                        .font(Theme.bodyFont(14))
                        .foregroundColor(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.leading, 32)
            }
        }
    }

    private func loadWeeklySessions() {
        let sessions = (try? container.persistenceController.fetchCompletedSessions(limit: 40)) ?? []
        let weekAgo = Date().addingTimeInterval(-7 * 24 * 60 * 60)
        weeklySessions = sessions.filter { $0.startDate >= weekAgo }.count
    }
}

// MARK: - Active workout guidance panel

struct ActiveExerciseGuidanceCard: View {
    @ObservedObject var viewModel: ActiveWorkoutViewModel
    @EnvironmentObject var container: AppDependencyContainer
    @State private var isExpanded = false

    private var guidance: SessionGuidance {
        WorkoutGuidanceEngine.sessionGuidance(
            for: nil,
            discipline: viewModel.discipline,
            level: container.experienceLevel(),
            goal: container.trainingGoal(),
            weeklySessionsLast7Days: 0,
            targetWeeklyWorkouts: container.targetWeeklyWorkouts()
        )
    }

    private var currentExercise: ExerciseDefinition? {
        guard viewModel.activeExerciseIndex < viewModel.exerciseBlocks.count else { return nil }
        return viewModel.exerciseBlocks[viewModel.activeExerciseIndex].exercise
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) { isExpanded.toggle() }
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "lightbulb.fill")
                        .foregroundColor(Theme.accentPrimary)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Form Tips & Options")
                            .font(Theme.cardTitleFont(16))
                            .foregroundColor(Theme.textPrimary)
                        if let exercise = currentExercise {
                            Text(exercise.name)
                                .font(Theme.captionFont(13))
                                .foregroundColor(Theme.textSecondary)
                        }
                    }
                    Spacer()
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Theme.textSecondary)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if isExpanded {
                if let exercise = currentExercise {
                    exerciseSection(WorkoutGuidanceEngine.exerciseGuidance(for: exercise, level: container.experienceLevel()))
                }
                Divider().background(Theme.borderHairline)
                compactList(title: "Warm-Up", items: guidance.warmUp)
                Divider().background(Theme.borderHairline)
                compactList(title: "Cool-Down", items: guidance.coolDown)
                Divider().background(Theme.borderHairline)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Progression")
                        .font(Theme.bodyFont(14, weight: .semibold))
                        .foregroundColor(Theme.textPrimary)
                    Text(guidance.progressionAdvice)
                        .font(Theme.bodyFont(13))
                        .foregroundColor(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(16)
        .background(Theme.cardElevated)
        .clipShape(RoundedRectangle(cornerRadius: Theme.cardCorner, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: Theme.cardCorner, style: .continuous)
                .stroke(Theme.borderHairline, lineWidth: 1)
        )
    }

    @ViewBuilder
    private func exerciseSection(_ variation: ExerciseVariation) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(variation.formTips, id: \.self) { tip in
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 13))
                        .foregroundColor(Theme.accentPrimary)
                        .padding(.top, 2)
                    Text(tip)
                        .font(Theme.bodyFont(14))
                        .foregroundColor(Theme.textPrimary.opacity(0.92))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            optionRow(label: "Easier", icon: "arrow.down.circle.fill", text: variation.easier, color: Theme.success)
            optionRow(label: "Harder", icon: "arrow.up.circle.fill", text: variation.harder, color: Theme.amber)
        }
    }

    private func optionRow(label: String, icon: String, text: String, color: Color) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 22)
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(Theme.captionFont(13))
                    .foregroundColor(color)
                Text(text)
                    .font(Theme.bodyFont(14))
                    .foregroundColor(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(color.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func compactList(title: String, items: [GuidanceItem]) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(Theme.bodyFont(14, weight: .semibold))
                .foregroundColor(Theme.textPrimary)
            ForEach(items) { item in
                Text("• \(item.title): \(item.detail)")
                    .font(Theme.bodyFont(13))
                    .foregroundColor(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

// MARK: - Rest day banner (Dashboard)

struct RestDayBanner: View {
    let goal: TrainingGoal
    let level: ExperienceLevel
    let weeklySessions: Int
    let targetWeekly: Int

    var body: some View {
        let guidance = WorkoutGuidanceEngine.sessionGuidance(
            for: nil,
            discipline: .strengthHypertrophy,
            level: level,
            goal: goal,
            weeklySessionsLast7Days: weeklySessions,
            targetWeeklyWorkouts: targetWeekly
        )
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "bed.double.fill")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(Theme.amber)
            VStack(alignment: .leading, spacing: 4) {
                Text("Rest Day Recommended")
                    .font(Theme.cardTitleFont(16))
                    .foregroundColor(Theme.amber)
                Text(guidance.restDayAdvice)
                    .font(Theme.bodyFont(14))
                    .foregroundColor(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                Text("Recovery is when your body adapts. Walk, stretch or do light mobility today.")
                    .font(Theme.bodyFont(14))
                    .foregroundColor(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .background(Theme.cardElevated)
        .clipShape(RoundedRectangle(cornerRadius: Theme.cardCorner, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: Theme.cardCorner, style: .continuous)
                .stroke(Theme.amber.opacity(0.4), lineWidth: 1)
        )
    }
}
