import Foundation
import StoreKit
import UIKit

@MainActor
public final class StoreKitManager: ObservableObject {
    public static let shared = StoreKitManager()

    @Published public private(set) var products: [Product] = []
    @Published public private(set) var activeTier: SubscriptionTier = .free
    @Published public private(set) var purchasedProductIDs: Set<String> = []
    @Published public private(set) var expirationDate: Date?
    @Published public private(set) var willAutoRenew: Bool = false
    @Published public private(set) var isEligibleForProIntroOffer: Bool = false
    @Published public private(set) var isEligibleForEliteIntroOffer: Bool = false
    @Published public private(set) var isPurchasing: Bool = false
    @Published public var lastErrorMessage: String?

    private var updatesTask: Task<Void, Never>?
    private let tierStorageKey = AppIdentifiers.SharedStorageKeys.activeSubscriptionTier.rawValue

    private init() {
        loadCachedTier()
    }

    deinit {
        updatesTask?.cancel()
    }

    // MARK: - Observing transactions

    public func startTransactionObserver() {
        guard updatesTask == nil else { return }
        updatesTask = Task { [weak self] in
            for await update in Transaction.updates {
                guard let self = self else { return }
                do {
                    let transaction = try self.checkVerified(update)
                    await transaction.finish()
                    await self.refreshEntitlements()
                } catch {
                    await MainActor.run {
                        self.lastErrorMessage = "Transaction verification failed: \(error.localizedDescription)"
                    }
                }
            }
        }
    }

    // MARK: - Loading products

    public func loadStoreProducts() async {
        do {
            let fetched = try await Product.products(for: AppIdentifiers.StoreProductID.allProductIDs)
            let order = AppIdentifiers.StoreProductID.sortedLogicalOrder.map(\.rawValue)
            products = fetched.sorted { lhs, rhs in
                let left = order.firstIndex(of: lhs.id) ?? Int.max
                let right = order.firstIndex(of: rhs.id) ?? Int.max
                return left < right
            }

            for product in products {
                guard let subscription = product.subscription else { continue }
                let eligible = await subscription.isEligibleForIntroOffer
                if product.id == AppIdentifiers.StoreProductID.proAnnual.rawValue {
                    isEligibleForProIntroOffer = eligible
                }
                if product.id == AppIdentifiers.StoreProductID.eliteAnnual.rawValue {
                    isEligibleForEliteIntroOffer = eligible
                }
            }
        } catch {
            lastErrorMessage = "Failed to load products: \(error.localizedDescription)"
        }
    }

    public func product(withID id: String) -> Product? {
        products.first { $0.id == id }
    }

    public func currentProduct(for tier: SubscriptionTier, annual: Bool) -> Product? {
        guard let identifier = annual ? tier.annualProductID : tier.monthlyProductID else { return nil }
        return products.first { $0.id == identifier }
    }

    public var lifetimeProduct: Product? {
        products.first { $0.id == AppIdentifiers.StoreProductID.lifetimeFounder.rawValue }
    }

    // MARK: - Refreshing entitlements

    public func refreshEntitlements() async {
        var highestTier: SubscriptionTier = .free
        var identifiers: Set<String> = []
        var latestExpiration: Date?
        var autoRenew = false

        for await result in Transaction.currentEntitlements {
            guard let transaction = try? checkVerified(result) else { continue }
            guard transaction.revocationDate == nil else { continue }

            if let expiry = transaction.expirationDate, expiry < Date() {
                continue
            }

            identifiers.insert(transaction.productID)
            let tier = Self.tier(forProductID: transaction.productID)
            if tier > highestTier {
                highestTier = tier
            }
            if let expiry = transaction.expirationDate {
                if latestExpiration == nil || expiry > latestExpiration! {
                    latestExpiration = expiry
                }
            }
        }

        if highestTier.isSubscription, let renewal = await autoRenewStatus() {
            autoRenew = renewal
        } else if highestTier == .elite && identifiers.contains(AppIdentifiers.StoreProductID.lifetimeFounder.rawValue) {
            autoRenew = false
        }

        activeTier = highestTier
        purchasedProductIDs = identifiers
        expirationDate = latestExpiration
        willAutoRenew = autoRenew

        persist(tier: highestTier)
        broadcastEntitlement(tier: highestTier)
    }

    private func autoRenewStatus() async -> Bool? {
        for await result in Transaction.currentEntitlements {
            guard let transaction = try? checkVerified(result) else { continue }
            guard transaction.subscriptionGroupID != nil else { continue }
            guard let expiration = transaction.expirationDate else {
                return true
            }
            return expiration > Date()
        }
        return nil
    }

    // MARK: - Purchasing

    public func purchase(_ product: Product) async -> Bool {
        guard !isPurchasing else { return false }
        isPurchasing = true
        lastErrorMessage = nil
        defer { isPurchasing = false }

        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                let transaction = try checkVerified(verification)
                await transaction.finish()
                await refreshEntitlements()
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                return true
            case .userCancelled:
                lastErrorMessage = "Purchase cancelled. You were not charged."
                return false
            case .pending:
                lastErrorMessage = "Purchase is pending approval."
                return false
            @unknown default:
                lastErrorMessage = "Purchase returned an unknown result."
                return false
            }
        } catch {
            lastErrorMessage = error.localizedDescription
            return false
        }
    }

    public func restorePurchases() async {
        lastErrorMessage = nil
        do {
            try await AppStore.sync()
        } catch {
            lastErrorMessage = "Restore failed: \(error.localizedDescription)"
        }
        await refreshEntitlements()
    }

    // MARK: - Entitlement helpers

    public func isFeatureUnlocked(_ requiredTier: SubscriptionTier) -> Bool {
        activeTier >= requiredTier
    }

    public static func tier(forProductID productID: String) -> SubscriptionTier {
        switch productID {
        case AppIdentifiers.StoreProductID.proMonthly.rawValue,
             AppIdentifiers.StoreProductID.proAnnual.rawValue:
            return .pro
        case AppIdentifiers.StoreProductID.eliteMonthly.rawValue,
             AppIdentifiers.StoreProductID.eliteAnnual.rawValue,
             AppIdentifiers.StoreProductID.lifetimeFounder.rawValue:
            return .elite
        default:
            return .free
        }
    }

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified(_, let error):
            throw error
        case .verified(let safe):
            return safe
        }
    }

    // MARK: - Persistence and cross-device sync

    private func persist(tier: SubscriptionTier) {
        UserDefaults(suiteName: AppIdentifiers.appGroupID)?.set(tier.rawValue, forKey: tierStorageKey)
    }

    private func loadCachedTier() {
        let stored = UserDefaults(suiteName: AppIdentifiers.appGroupID)?.integer(forKey: tierStorageKey) ?? 0
        activeTier = SubscriptionTier(rawValue: stored) ?? .free
    }

    private func broadcastEntitlement(tier: SubscriptionTier) {
        let maxHR = HealthKitService.shared.fetchBiologicalMaxHeartRate()
        let restingHR = HealthKitService.shared.fetchLatestRestingHeartRate()

        let defaults = UserDefaults(suiteName: AppIdentifiers.appGroupID)
        let rawUnit = defaults?.string(forKey: AppIdentifiers.SharedStorageKeys.preferredWeightUnit.rawValue)
        let unit = rawUnit.flatMap(WeightUnit.init(rawValue:)) ?? .kilograms

        let action = WatchWireAction.entitlementAndProfileSync(
            tier: tier,
            maxHeartRate: maxHR,
            restingHeartRate: restingHR,
            weightUnit: unit
        )
        PhoneConnectivityManager.shared.sendGuaranteedAction(action)
    }
}
