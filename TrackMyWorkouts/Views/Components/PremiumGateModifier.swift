import SwiftUI

struct PremiumGateModifier: ViewModifier {
    @EnvironmentObject var storeKitManager: StoreKitManager
    let requiredTier: SubscriptionTier

    func body(content: Content) -> some View {
        content
            .opacity(storeKitManager.activeTier >= requiredTier ? 1.0 : 0.55)
            .overlay(alignment: .topTrailing) {
                if storeKitManager.activeTier < requiredTier {
                    PremiumGatePill(requiredTier: requiredTier)
                        .offset(x: 8, y: -8)
                }
            }
    }
}

struct PremiumGatePill: View {
    let requiredTier: SubscriptionTier

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "lock.fill")
                .font(.system(size: 9, weight: .bold))
            Text("\(requiredTier.shortName) Required")
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
            Spacer()
        }
        .foregroundColor(.white)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Theme.danger.opacity(0.9).clipShape(Capsule()))
        .shadow(color: .black.opacity(0.4), radius: 6, x: 0, y: 3)
    }
}

extension View {
    func premiumGated(requiredTier: SubscriptionTier) -> some View {
        modifier(PremiumGateModifier(requiredTier: requiredTier))
    }
}
