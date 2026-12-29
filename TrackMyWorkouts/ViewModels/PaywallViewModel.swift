import StoreKit
import SwiftUI

@MainActor
public final class PaywallViewModel: ObservableObject {
    @Published public var selectedBillingCycle: BillingCycle = .monthly
    @Published public var selectedTierForCheckout: SelectedTier = .pro
    @Published public private(set) var productIdForCheckout: String?
    @Published public private(set) var purchaseResultMessage: String?
    @Published public private(set) var isPurchasing = false

    private let container: AppDependencyContainer

    public init(container: AppDependencyContainer? = nil) {
        self.container = container ?? .shared
    }

    public func productForSelectedPlan() -> Product? {
        let storeManager = container.storeKitManager
        switch selectedTierForCheckout {
        case .pro:
            return storeManager.currentProduct(for: .pro, annual: selectedBillingCycle == .annual)
        case .elite:
            return storeManager.currentProduct(for: .elite, annual: selectedBillingCycle == .annual)
        case .lifetime:
            return storeManager.products.first { $0.id == AppIdentifiers.StoreProductID.lifetimeFounder.rawValue }
        }
    }

    public func startPurchase() async {
        isPurchasing = true
        productIdForCheckout = nil
        purchaseResultMessage = nil

        guard let product = productForSelectedPlan() else {
            purchaseResultMessage = "This plan is currently unavailable."
            isPurchasing = false
            return
        }

        productIdForCheckout = product.id
        let success = await container.storeKitManager.purchase(product)
        isPurchasing = false

        if success {
            purchaseResultMessage = "You're all set — enjoy \(selectedTierForCheckout.displayName)!"
        } else {
            purchaseResultMessage = container.storeKitManager.lastErrorMessage ?? "Purchase did not complete."
        }
    }

    public func restorePurchases() async {
        isPurchasing = true
        purchaseResultMessage = nil
        await container.storeKitManager.restorePurchases()
        isPurchasing = false

        if let error = container.storeKitManager.lastErrorMessage {
            purchaseResultMessage = error
        } else if container.storeKitManager.activeTier == .free {
            purchaseResultMessage = "No active purchases were found for this Apple ID."
        } else {
            purchaseResultMessage = "Purchases restored: \(container.storeKitManager.activeTier.displayName)."
        }
    }

    public func billingCycle(for tier: SelectedTier) -> BillingCycle {
        billingCycle(for: tier, current: selectedBillingCycle)
    }

    private func billingCycle(for tier: SelectedTier, current: BillingCycle) -> BillingCycle {
        switch tier {
        case .pro:
            return current
        case .elite:
            return current
        case .lifetime:
            return .oneTime
        }
    }
}

public enum BillingCycle: String, CaseIterable, Identifiable {
    case monthly
    case annual
    case oneTime

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .monthly: return "Monthly"
        case .annual: return "Annual"
        case .oneTime: return "One-Time"
        }
    }

    public var savingsDescription: String {
        switch self {
        case .monthly: return "Pay as you go."
        case .annual: return "Save up to 44% vs. monthly."
        case .oneTime: return "One payment, forever."
        }
    }
}

public enum SelectedTier: String, CaseIterable, Identifiable {
    case pro
    case elite
    case lifetime

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .pro: return "Pro"
        case .elite: return "Elite + AI Coach"
        case .lifetime: return "Lifetime Founder"
        }
    }

    public var shortName: String {
        switch self {
        case .pro: return "PRO"
        case .elite: return "ELITE"
        case .lifetime: return "FOUNDER"
        }
    }

    public var subscriptionTier: SubscriptionTier {
        switch self {
        case .pro: return .pro
        case .elite: return .elite
        case .lifetime: return .elite
        }
    }
}
