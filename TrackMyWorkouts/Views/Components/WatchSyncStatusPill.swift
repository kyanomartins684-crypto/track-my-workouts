import SwiftUI

struct WatchSyncStatusPill: View {
    let connection: WatchConnectionSnapshot?

    var body: some View {
        HStack(spacing: 6) {
            statusIcon
            if let connection = connection {
                Text(connectionText(connection))
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
            } else {
                Text("No Watch")
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
            }
            if let battery = connection?.batteryPercentage, connection?.quality == .reachable {
                Text("• \(battery)%")
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundColor(Theme.textSecondary)
            }
        }
        .foregroundColor(connectionColor)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(connectionColor.opacity(0.12).clipShape(Capsule()))
        .overlay(
            Capsule()
                .stroke(connectionColor.opacity(0.3), lineWidth: 1)
        )
    }

    @ViewBuilder
    private var statusIcon: some View {
        switch connection?.quality {
        case .reachable:
            Image(systemName: "watch.connection.fill")
                .font(.system(size: 12, weight: .semibold))
        case .pairedButNotReachable:
            Image(systemName: "watch")
                .font(.system(size: 12, weight: .semibold))
        case .appNotInstalled:
            Image(systemName: "app.badge.questionmark")
                .font(.system(size: 12, weight: .semibold))
        case .some(.unknown), .none:
            Image(systemName: "questionmark.circle")
                .font(.system(size: 12, weight: .semibold))
        @unknown default:
            Image(systemName: "questionmark.circle")
                .font(.system(size: 12, weight: .semibold))
        }
    }

    private func connectionText(_ connection: WatchConnectionSnapshot) -> String {
        switch connection.quality {
        case .reachable:
            return "Apple Watch Live"
        case .pairedButNotReachable:
            return "Watch Paused"
        case .appNotInstalled:
            return "Watch Not Setup"
        case .unknown:
            return "Checking..."
        }
    }

    private var connectionColor: Color {
        switch connection?.quality {
        case .reachable:
            return Theme.success
        case .pairedButNotReachable:
            return Theme.amber
        case .appNotInstalled:
            return Theme.danger
        default:
            return Theme.textSecondary
        }
    }
}
