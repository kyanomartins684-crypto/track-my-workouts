import SwiftUI

struct MuscleRecoveryHeatmapView: View {
    @ObservedObject var viewModel: AnalyticsViewModel
    let container: AppDependencyContainer

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if !container.isFeatureUnlocked(.elite) {
                    premiumGateBanner
                }

                if let snapshot = viewModel.muscleRecoverySnapshot {
                    muscleSection(
                        title: "Front View",
                        muscles: snapshot.statuses.filter { $0.muscle.isAnterior }
                    )
                    muscleSection(
                        title: "Back View",
                        muscles: snapshot.statuses.filter { !$0.muscle.isAnterior }
                    )
                } else {
                    emptyState
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
    }

    private var premiumGateBanner: some View {
        HStack(spacing: 10) {
            Image(systemName: "brain.head.profile")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Theme.voltLime)
            Text("Muscle Recovery Heatmap is available on Elite + AI Coach.")
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.white)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(12)
        .background(Theme.voltLime.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(Theme.voltLime.opacity(0.3), lineWidth: 1)
        )
    }

    private func muscleSection(title: String, muscles: [MuscleRecoveryStatus]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 10)], spacing: 10) {
                ForEach(muscles) { status in
                    MuscleRecoveryCard(status: status)
                }
            }
        }
        .telemetryCardStyle()
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "figure.strengthtraining.traditional")
                .font(.system(size: 40))
                .foregroundColor(Theme.textMuted)
            Text("No recent workout data")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white)
            Text("Start a workout to see your recovery heatmap.")
                .font(.system(size: 13, weight: .regular))
                .foregroundColor(Theme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, minHeight: 200)
        .padding(.top, 20)
    }
}

struct MuscleRecoveryCard: View {
    let status: MuscleRecoveryStatus

    private var recoveryColor: Color {
        switch status.recoveryTier {
        case .prime: return Theme.success
        case .recharging: return Theme.amber
        case .fatigued: return Theme.danger
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(status.muscle.anatomicalDisplayName)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white)
                Spacer(minLength: 4)
                Text("\(status.recoveryPercentage)%")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(recoveryColor.opacity(0.15))
                    Capsule()
                        .fill(recoveryColor)
                        .frame(width: geometry.size.width * CGFloat(status.recoveryPercentage) / 100.0)
                }
            }
            .frame(height: 6)

            HStack(spacing: 6) {
                Text(status.recoveryTier.displayName)
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .foregroundColor(recoveryColor)
                Spacer(minLength: 0)
                Text(status.hoursUntilFullRecovery == 0 ? "Ready" : "\(status.hoursUntilFullRecovery)h")
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundColor(Theme.textSecondary)
            }
        }
        .padding(12)
        .background(recoveryColor.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(recoveryColor.opacity(0.3), lineWidth: 1)
        )
    }
}
