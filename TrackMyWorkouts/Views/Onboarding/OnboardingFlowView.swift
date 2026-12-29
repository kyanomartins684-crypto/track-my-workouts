import HealthKit
import SwiftUI

struct OnboardingFlowView: View {
    @EnvironmentObject var container: AppDependencyContainer
    @Environment(\.dismiss) private var dismiss
    @State private var step: OnboardingStep = .welcome
    @State private var isRequestingPermissions = false
    @State private var onboardingCompleted = false

    enum OnboardingStep: Int, CaseIterable {
        case welcome
        case profile
    }

    var body: some View {
        VStack(spacing: 0) {
            progressHeader
            switch step {
            case .welcome:
                welcomeStep
            case .profile:
                profileStep
            }
            bottomBar
        }
        .background(Theme.canvasObsidian.ignoresSafeArea())
        .onAppear {
            if let completed = container.sharedDefaults?.bool(forKey: AppIdentifiers.SharedStorageKeys.onboardingCompleted.rawValue), completed {
                onboardingCompleted = true
            }
        }
        .onChange(of: onboardingCompleted) { completed in
            if completed {
                container.sharedDefaults?.set(true, forKey: AppIdentifiers.SharedStorageKeys.onboardingCompleted.rawValue)
                dismiss()
            }
        }
    }

    private var progressHeader: some View {
        HStack(spacing: 8) {
            ForEach(0..<OnboardingStep.allCases.count, id: \.self) { index in
                Capsule()
                    .fill(stepIndex >= index ? Theme.voltLime : Theme.cardSecondary)
                    .frame(height: 4)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 24)
        .padding(.top, 12)
    }

    private var stepIndex: Int {
        OnboardingStep.allCases.firstIndex(of: step) ?? 0
    }

    private var welcomeStep: some View {
        ScrollView {
            VStack(spacing: 20) {
                Image(systemName: "figure.run")
                    .font(.system(size: 64, weight: .medium))
                    .foregroundColor(Theme.voltLime)
                    .padding(.top, 16)
                Text("Track My Workouts")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                Text("Connect Apple Health so the app can show your real readiness, heart rate, HRV and sleep. It reads your health data and saves your finished workouts back to Health. Nothing is made up.")
                    .font(.system(size: 15, weight: .regular))
                    .foregroundColor(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 20)
                VStack(spacing: 12) {
                    PermissionRow(icon: "heart.fill", label: "Heart Rate & HRV", enabled: true)
                    PermissionRow(icon: "bed.double.fill", label: "Sleep", enabled: true)
                    PermissionRow(icon: "figure.strengthtraining.traditional", label: "Workouts", enabled: true)
                }
                .padding(.horizontal, 20)
                Text("You can change access at any time in Settings > Privacy & Security > Health.")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(Theme.textMuted)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 20)
            }
            .padding(.bottom, 16)
        }
    }

    private var profileStep: some View {
        ScrollView {
            VStack(spacing: 24) {
                Spacer(minLength: 8)
                Image(systemName: "person.fill")
                .font(.system(size: 64, weight: .medium))
                .foregroundColor(Theme.voltLime)
                .padding(.bottom, 8)
            Text("Calibrate Your Profile")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)
            Text("Set your goal, experience level, units and default rest timer. We use your goal and level to match warm-ups, cool-downs, rest days, rest timers, form tips and progression. These preferences stay in sync between iPhone and Apple Watch.")
                .font(.system(size: 15, weight: .regular))
                .foregroundColor(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            Spacer()
            VStack(spacing: 20) {
                WeightUnitPicker()
                TrainingGoalPicker()
                ExperienceLevelPicker()
                RestTimerPicker()
                DateOfBirthPicker()
                TargetWorkoutsPicker()
            }
            .padding(.horizontal, 24)
                Spacer(minLength: 8)
            }
        }
    }

    private var bottomBar: some View {
        HStack(spacing: 16) {
            if step != .welcome {
                Button {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        step = step.previousStep()
                    }
                } label: {
                    Text("Back")
                        .font(Theme.buttonFont(17))
                        .foregroundColor(Theme.textPrimary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Theme.cardSecondary.clipShape(RoundedRectangle(cornerRadius: Theme.buttonCorner, style: .continuous)))
                }
            }
            Button {
                handleContinue()
            } label: {
                Group {
                    if isRequestingPermissions {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Text(step == .profile ? "Start Lifting" : "Allow Health & Continue")
                            .font(Theme.buttonFont(18))
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                    }
                }
                .foregroundColor(Theme.buttonTextOnAccent)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(continueButtonBackground)
                .clipShape(RoundedRectangle(cornerRadius: Theme.buttonCorner, style: .continuous))
            }
            .disabled(isRequestingPermissions)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 24)
        .background(Theme.canvasObsidian.ignoresSafeArea(edges: .bottom))
    }

    private var continueButtonBackground: some View {
        Theme.voltLime
    }

    private func handleContinue() {
        switch step {
        case .welcome:
            requestPermissions()
        case .profile:
            completeOnboarding()
        }
    }

    private func requestPermissions() {
        isRequestingPermissions = true
        Task {
            do {
                _ = try await container.healthKitService.requestPermissions()
                if container.phoneConnectivityManager.isSessionActive == false {
                    container.phoneConnectivityManager.activateSession()
                }
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                await MainActor.run {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        step = .profile
                    }
                }
            } catch {
                await MainActor.run {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        step = .profile
                    }
                }
            }
            await MainActor.run {
                isRequestingPermissions = false
            }
        }
    }

    private func completeOnboarding() {
        onboardingCompleted = true
    }
}

struct FeaturePill: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Theme.voltLime)
                .frame(width: 28, height: 28)
                .background(Theme.voltLime.opacity(0.12).clipShape(Circle()))
            Text(text)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(Theme.cardSecondary.clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous)))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(Theme.borderHairline, lineWidth: 1)
        )
    }
}

struct PermissionRow: View {
    let icon: String
    let label: String
    let enabled: Bool

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(enabled ? Theme.electricCyan : Theme.textMuted)
                .frame(width: 28)
            Text(label)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white)
            Spacer()
            if enabled {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(Theme.success)
            } else {
                Text("Required")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Theme.textMuted)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .background(Theme.cardSecondary.clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous)))
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(Theme.borderHairline, lineWidth: 1)
        )
    }
}

struct WeightUnitPicker: View {
    @EnvironmentObject var container: AppDependencyContainer
    @State private var selected: WeightUnit

    init() {
        _selected = State(initialValue: .kilograms)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Preferred Weight Unit")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(Theme.textSecondary)
            HStack(spacing: 0) {
                ForEach(WeightUnit.allCases) { unit in
                    Button {
                        selected = unit
                        container.sharedDefaults?.set(unit.rawValue, forKey: AppIdentifiers.SharedStorageKeys.preferredWeightUnit.rawValue)
                    } label: {
                        Text(unit.rawValue.uppercased())
                            .font(.system(size: 13, weight: .semibold, design: .monospaced))
                            .foregroundColor(selected == unit ? .black : Theme.textSecondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 11)
                            .background(selected == unit ? Theme.voltLime : Color.clear)
                    }
                }
            }
            .background(Theme.cardSecondary.clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous)))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Theme.borderHairline, lineWidth: 1)
            )
        }
    }
}

struct RestTimerPicker: View {
    @EnvironmentObject var container: AppDependencyContainer
    @State private var selectedSeconds: Int

    init() {
        _selectedSeconds = State(initialValue: 90)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Default Rest Timer")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(Theme.textSecondary)
            HStack(spacing: 10) {
                ForEach([60, 90, 120], id: \.self) { seconds in
                    Button {
                        selectedSeconds = seconds
                        container.sharedDefaults?.set(seconds, forKey: AppIdentifiers.SharedStorageKeys.defaultRestTimerSeconds.rawValue)
                    } label: {
                        Text(FormattingExtensions.formattedDurationPlateau(seconds: Double(seconds)))
                            .font(.system(size: 13, weight: .semibold, design: .monospaced))
                            .foregroundColor(selectedSeconds == seconds ? .black : Theme.textSecondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 11)
                            .background(selectedSeconds == seconds ? Theme.voltLime : Color.clear)
                    }
                }
            }
            .background(Theme.cardSecondary.clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous)))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Theme.borderHairline, lineWidth: 1)
            )
        }
    }
}

struct DateOfBirthPicker: View {
    @EnvironmentObject var container: AppDependencyContainer
    @State private var day: Int = 1
    @State private var month: Int = 1
    @State private var year: Int = 1995

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Date of Birth")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(Theme.textSecondary)
            HStack(spacing: 12) {
                Picker("Day", selection: $day) {
                    ForEach(1...31, id: \.self) { d in
                        Text("\(d)").tag(d)
                    }
                }
                .pickerStyle(.wheel)
                .frame(width: 80, height: 120)
                .clipped()
                Picker("Month", selection: $month) {
                    ForEach(1...12, id: \.self) { m in
                        Text(monthName(m)).tag(m)
                    }
                }
                .pickerStyle(.wheel)
                .frame(width: 110, height: 120)
                .clipped()
                Picker("Year", selection: $year) {
                    ForEach(1960...2010, id: \.self) { y in
                        Text("\(y)").tag(y)
                    }
                }
                .pickerStyle(.wheel)
                .frame(width: 90, height: 120)
                .clipped()
            }
            .background(Theme.cardSecondary.clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous)))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Theme.borderHairline, lineWidth: 1)
            )
            .onChange(of: day) { _ in saveDOB() }
            .onChange(of: month) { _ in saveDOB() }
            .onChange(of: year) { _ in saveDOB() }
        }
    }

    private func monthName(_ m: Int) -> String {
        let df = DateFormatter()
        df.dateFormat = "MMMM"
        var comps = DateComponents()
        comps.month = m
        if let date = Calendar.current.date(from: comps) {
            return df.string(from: date)
        }
        return ""
    }

    private func saveDOB() {
        container.sharedDefaults?.set(day, forKey: AppIdentifiers.SharedStorageKeys.userDateOfBirthDay.rawValue)
        container.sharedDefaults?.set(month, forKey: AppIdentifiers.SharedStorageKeys.userDateOfBirthMonth.rawValue)
        container.sharedDefaults?.set(year, forKey: AppIdentifiers.SharedStorageKeys.userDateOfBirthYear.rawValue)
    }
}

struct TargetWorkoutsPicker: View {
    @EnvironmentObject var container: AppDependencyContainer
    @State private var selected: Int = 4

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Target Weekly Workouts")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(Theme.textSecondary)
            HStack(spacing: 10) {
                ForEach([2, 3, 4, 5, 6], id: \.self) { count in
                    Button {
                        selected = count
                        container.sharedDefaults?.set(count, forKey: AppIdentifiers.SharedStorageKeys.targetWeeklyWorkouts.rawValue)
                    } label: {
                        Text("\(count)")
                            .font(.system(size: 13, weight: .semibold, design: .monospaced))
                            .foregroundColor(selected == count ? .black : Theme.textSecondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 11)
                            .background(selected == count ? Theme.voltLime : Color.clear)
                    }
                }
            }
            .background(Theme.cardSecondary.clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous)))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Theme.borderHairline, lineWidth: 1)
            )
        }
    }
}

private extension OnboardingFlowView.OnboardingStep {
    func previousStep() -> OnboardingFlowView.OnboardingStep {
        let idx = OnboardingFlowView.OnboardingStep.allCases.firstIndex(of: self) ?? 0
        let clamped = max(0, idx - 1)
        return OnboardingFlowView.OnboardingStep.allCases[clamped]
    }
}
