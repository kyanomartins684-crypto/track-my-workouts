import SwiftUI

struct MetricStatTile: View {
    let icon: String
    let label: String
    let value: String
    let trend: MetricTrend

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Theme.electricCyan)
                    .frame(width: 22, height: 22)
                    .background(Theme.electricCyan.opacity(0.12).clipShape(Circle()))
                Text(label)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(Theme.textSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Spacer(minLength: 2)
                TrendBadge(trend: trend)
            }
            Text(value)
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 88, alignment: .leading)
        .background(Theme.cardSecondary.clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous)))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(Theme.borderHairline, lineWidth: 1)
        )
    }
}

struct TrendBadge: View {
    let trend: MetricTrend

    var body: some View {
        HStack(spacing: 2) {
            Image(systemName: trendIcon)
                .font(.system(size: 10, weight: .bold))
            Text(trendLabel)
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
        }
        .foregroundColor(trendColor)
        .padding(.horizontal, 4)
        .padding(.vertical, 2)
        .fixedSize()
        .background(trendColor.opacity(0.12).clipShape(Capsule()))
    }

    private var trendIcon: String {
        switch trend {
        case .up: return "arrow.up"
        case .down: return "arrow.down"
        case .stable: return "minus"
        }
    }

    private var trendLabel: String {
        switch trend {
        case .up: return "UP"
        case .down: return "DOWN"
        case .stable: return "STEADY"
        }
    }

    private var trendColor: Color {
        switch trend {
        case .up: return Theme.electricCyan
        case .down: return Theme.danger
        case .stable: return Theme.textSecondary
        }
    }
}

enum MetricTrend {
    case up
    case down
    case stable
}
