import Foundation

public enum SubscriptionTier: Int, Comparable, Codable, CaseIterable, Sendable, Identifiable {
    case free = 0
    case pro = 1
    case elite = 2

    public var id: String { "\(rawValue)" }

    public var displayName: String {
        switch self {
        case .free: return "Free"
        case .pro: return "Pro"
        case .elite: return "Elite + AI Coach"
        }
    }

    public var shortName: String {
        switch self {
        case .free: return "FREE"
        case .pro: return "PRO"
        case .elite: return "ELITE"
        }
    }

    public var annualProductID: String? {
        switch self {
        case .free: return nil
        case .pro: return AppIdentifiers.StoreProductID.proAnnual.rawValue
        case .elite: return AppIdentifiers.StoreProductID.eliteAnnual.rawValue
        }
    }

    public var monthlyProductID: String? {
        switch self {
        case .free: return nil
        case .pro: return AppIdentifiers.StoreProductID.proMonthly.rawValue
        case .elite: return AppIdentifiers.StoreProductID.eliteMonthly.rawValue
        }
    }

    public var isSubscription: Bool {
        switch self {
        case .free: return false
        case .pro, .elite: return true
        }
    }

    public var monthlyPriceString: String {
        switch self {
        case .free: return "Free"
        case .pro: return "$11.99/month"
        case .elite: return "$22.99/month"
        }
    }

    public var annualPriceString: String {
        switch self {
        case .free: return "Free"
        case .pro: return "$79.99/year"
        case .elite: return "$159.99/year"
        }
    }

    public var savingsString: String {
        switch self {
        case .free: return ""
        case .pro: return "Save 44%"
        case .elite: return "Save 42%"
        }
    }

    public var freeTrialDays: Int? {
        switch self {
        case .free, .pro: return nil
        case .elite: return 14
        }
    }

    public var freeTrialBadgeText: String? {
        switch self {
        case .free, .pro: return nil
        case .elite: return "14-Day Free Trial"
        }
    }

    public static func < (lhs: SubscriptionTier, rhs: SubscriptionTier) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    public func supports(progressively tier: SubscriptionTier) -> Bool {
        self.rawValue >= tier.rawValue
    }

    public var featureSummary: String {
        switch self {
        case .free:
            return "Apple Watch workout sync, 3 routines, 12 exercises, 7-day history."
        case .pro:
            return "Unlimited routines, full exercise library, Dynamic Island Live Activities, readiness score, Karvonen zones, haptics, CloudKit sync, charts."
        case .elite:
            return "Everything in Pro plus AI progressive overload, muscle recovery heatmap, periodized mesocycles, and full data export."
        }
    }
}
