import SwiftUI

struct LiveWatchTelemetryHeader: View {
    @ObservedObject var viewModel: ActiveWorkoutViewModel

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(FormattingExtensions.formattedDuration(seconds: viewModel.elapsedSeconds))
                        .font(.system(size: 28, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                    Text("Elapsed")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(Theme.textSecondary)
                }
                Spacer()
                HStack(spacing: 12) {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("\(Int(viewModel.currentBPM))")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundColor(Theme.voltLime)
                            .minimumScaleFactor(0.7)
                            .lineLimit(1)
                        Text("BPM")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(Theme.textSecondary)
                    }
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(FormattingExtensions.formattedActiveCalories(viewModel.activeKcal))
                            .font(.system(size: 18, weight: .bold, design: .monospaced))
                            .foregroundColor(.white)
                    }
                }
            }

            VStack(spacing: 4) {
                HStack(spacing: 8) {
                    ForEach(1...5, id: \.self) { zone in
                        ZoneSegmentBar(
                            zone: zone,
                            activeZone: viewModel.currentZone.rawValue,
                            color: (HeartRateZone(rawValue: zone) ?? .zone1).color.swiftUI,
                            width: 28
                        )
                    }
                    Spacer()
                    Text(FormattingExtensions.formattedShortZoneLabel(viewModel.currentZone))
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        .foregroundColor(viewModel.currentZone.color.swiftUI)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(viewModel.currentZone.color.swiftUI.opacity(0.15).clipShape(Capsule()))
                }

                HStack(spacing: 12) {
                    WatchConnectionBadge(isConnected: viewModel.isWatchConnected)
                    if viewModel.isPaused {
                        Text("PAUSED")
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundColor(Theme.amber)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Theme.amber.opacity(0.12).clipShape(Capsule()))
                    }
                }
            }
            .padding(.horizontal, 4)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(Theme.cardElevated.clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous)))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Theme.borderHairline, lineWidth: 1)
        )
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }
}

struct ZoneSegmentBar: View {
    let zone: Int
    let activeZone: Int
    let color: Color
    let width: CGFloat

    var body: some View {
        RoundedRectangle(cornerRadius: 4)
            .fill(zone <= activeZone ? color : Color.white.opacity(0.12))
            .frame(width: width, height: 8)
    }
}

struct WatchConnectionBadge: View {
    let isConnected: Bool

    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(isConnected ? Theme.success : Theme.amber)
                .frame(width: 6, height: 6)
            Text(isConnected ? "WATCH" : "PHONE")
                .font(.system(size: 10, weight: .medium, design: .monospaced))
                .foregroundColor(isConnected ? Theme.success : Theme.amber)
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 3)
        .background((isConnected ? Theme.success : Theme.amber).opacity(0.12).clipShape(Capsule()))
    }
}

private extension HeartRateZone {
    static func fromRaw(_ raw: Int) -> HeartRateZone {
        HeartRateZone(rawValue: raw) ?? .zone1
    }
}
