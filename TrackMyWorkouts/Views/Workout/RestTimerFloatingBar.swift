import SwiftUI

struct RestTimerFloatingBar: View {
    @ObservedObject var viewModel: ActiveWorkoutViewModel
    let container: AppDependencyContainer

    var body: some View {
        VStack(spacing: 8) {
            if viewModel.restTimerEndDate != nil {
                restTimerContent
            } else if viewModel.phase == .resting {
                idleRestPrompt
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 100)
    }

    private var restTimerContent: some View {
        VStack(spacing: 8) {
            HStack(spacing: 14) {
                Button {
                    viewModel.adjustRestTimer(by: -15)
                } label: {
                    Image(systemName: "minus.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(Theme.textSecondary)
                }

                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.12), lineWidth: 4)
                    Circle()
                        .trim(from: 0, to: restProgress)
                        .stroke(Theme.voltLime, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    Text(restTimeLabel)
                        .font(.system(size: 20, weight: .bold, design: .monospaced))
                        .foregroundColor(Theme.voltLime)
                }
                .frame(width: 64, height: 64)

                Button {
                    viewModel.adjustRestTimer(by: 15)
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(Theme.textSecondary)
                }
            }

            HStack(spacing: 16) {
                Text("REST")
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .foregroundColor(Theme.voltLime)
                Text("\(viewModel.restTimerTotalSeconds)s")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Theme.textSecondary)
                Spacer()
                Button {
                    viewModel.skipRest()
                } label: {
                    Text("Skip Rest")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Theme.textSecondary)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(Theme.cardElevated.opacity(0.96).clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous)))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Theme.voltLime.opacity(0.3), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.4), radius: 20, x: 0, y: 10)
    }

    private var idleRestPrompt: some View {
        Text("Rest between sets to keep performance high")
            .font(.system(size: 12, weight: .medium))
            .foregroundColor(Theme.textMuted)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity)
            .background(Theme.cardElevated.opacity(0.8).clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous)))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Theme.borderHairline, lineWidth: 1)
            )
    }

    private var restProgress: Double {
        guard let endDate = viewModel.restTimerEndDate else { return 0 }
        let remaining = endDate.timeIntervalSinceNow
        let total = TimeInterval(max(1, viewModel.restTimerTotalSeconds))
        return max(min(remaining / total, 1), 0)
    }

    private var restTimeLabel: String {
        guard let endDate = viewModel.restTimerEndDate else { return "0:00" }
        let remaining = endDate.timeIntervalSinceNow
        if remaining <= 0 { return "0:00" }
        return FormattingExtensions.formattedDurationPlateau(seconds: remaining)
    }
}
