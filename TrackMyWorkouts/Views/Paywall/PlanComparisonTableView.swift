import SwiftUI

struct PlanRow: Identifiable {
    let label: String
    let free: Bool
    let pro: Bool
    let elite: Bool

    var id: String { label }

    func available(for tier: SubscriptionTier) -> Bool {
        switch tier {
        case .free: return free
        case .pro: return pro
        case .elite: return elite
        }
    }
}

struct PlanComparisonTableView: View {
    let container: AppDependencyContainer

    private var rows: [PlanRow] {
        [
            PlanRow(label: "Apple Watch real-time HR & calorie sync", free: true, pro: true, elite: true),
            PlanRow(label: "Custom workout routines (up to 3)", free: true, pro: true, elite: true),
            PlanRow(label: "Unlimited routine templates", free: false, pro: true, elite: true),
            PlanRow(label: "Full 36+ exercise library", free: false, pro: true, elite: true),
            PlanRow(label: "Dynamic Island Live Activity", free: false, pro: true, elite: true),
            PlanRow(label: "Daily Readiness Score", free: false, pro: true, elite: true),
            PlanRow(label: "Karvonen zones + haptic alerts", free: false, pro: true, elite: true),
            PlanRow(label: "CloudKit sync across devices", free: false, pro: true, elite: true),
            PlanRow(label: "Swift Charts analytics", free: false, pro: true, elite: true),
            PlanRow(label: "AI Progressive Overload & deloads", free: false, pro: false, elite: true),
            PlanRow(label: "Muscle recovery heatmap", free: false, pro: false, elite: true),
            PlanRow(label: "Periodized mesocycle programs", free: false, pro: false, elite: true),
            PlanRow(label: "CSV / JSON data export", free: false, pro: false, elite: true)
        ]
    }

    private let tierColumnWidth: CGFloat = 52

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                Text("Feature")
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundColor(Theme.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading, 12)
                ForEach([SubscriptionTier.free, .pro, .elite], id: \.self) { tier in
                    Text(tier.shortName)
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundColor(tierColor(for: tier))
                        .frame(width: tierColumnWidth)
                }
            }
            .padding(.vertical, 10)
            .background(Theme.cardSecondary)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Theme.borderHairline, lineWidth: 1)
            )

            ForEach(rows) { row in
                HStack(spacing: 0) {
                    Text(row.label)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.leading, 12)
                        .padding(.trailing, 6)
                        .fixedSize(horizontal: false, vertical: true)

                    ForEach([SubscriptionTier.free, .pro, .elite], id: \.self) { tier in
                        Group {
                            if row.available(for: tier) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(tierColor(for: tier))
                            } else {
                                Image(systemName: "minus")
                                    .foregroundColor(Theme.textMuted)
                            }
                        }
                        .frame(width: tierColumnWidth)
                    }
                }
                .padding(.vertical, 9)

                if row.id != rows.last?.id {
                    Divider().background(Theme.borderHairline).padding(.leading, 12)
                }
            }
        }
    }

    private func tierColor(for tier: SubscriptionTier) -> Color {
        switch tier {
        case .free: return Theme.textSecondary
        case .pro: return Theme.electricCyan
        case .elite: return Theme.voltLime
        }
    }
}
