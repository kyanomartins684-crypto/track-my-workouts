import Foundation

public enum AppIdentifiers {
    public static let bundleIdentifier = "com.trackmyworkouts.app"
    public static let watchBundleIdentifier = "com.trackmyworkouts.app.watchkitapp"
    public static let widgetBundleIdentifier = "com.trackmyworkouts.app.widgets"
    public static let appGroupID = "group.com.trackmyworkouts.shared"
    public static let cloudKitContainerID = "iCloud.com.trackmyworkouts.data"
    public static let subscriptionGroupID = "21509482"

    public enum StoreProductID: String, CaseIterable, Sendable {
        case proMonthly = "com.trackmyworkouts.pro.monthly"
        case proAnnual = "com.trackmyworkouts.pro.annual"
        case eliteMonthly = "com.trackmyworkouts.elite.monthly"
        case eliteAnnual = "com.trackmyworkouts.elite.annual"
        case lifetimeFounder = "com.trackmyworkouts.lifetime.founder"

        public static let allProductIDs: [String] = StoreProductID.allCases.map(\.rawValue)

        public static var sortedLogicalOrder: [StoreProductID] {
            [
                .proMonthly,
                .proAnnual,
                .eliteMonthly,
                .eliteAnnual,
                .lifetimeFounder
            ]
        }
    }

    public enum SharedStorageKeys: String, Sendable {
        case activeSubscriptionTier = "tmw_active_subscription_tier"
        case userMaxHeartRate = "tmw_user_max_heart_rate"
        case userRestingHeartRate = "tmw_user_resting_heart_rate"
        case preferredWeightUnit = "tmw_preferred_weight_unit"
        case defaultRestTimerSeconds = "tmw_default_rest_timer_seconds"
        case autoSyncAppleWatch = "tmw_auto_sync_apple_watch"
        case hapticZoneAlertsEnabled = "tmw_haptic_zone_alerts_enabled"
        case onboardingCompleted = "tmw_onboarding_completed"
        case userDateOfBirthDay = "tmw_user_date_of_birth_day"
        case userDateOfBirthMonth = "tmw_user_date_of_birth_month"
        case userDateOfBirthYear = "tmw_user_date_of_birth_year"
        case targetWeeklyWorkouts = "tmw_target_weekly_workouts"
        case basketProductID = "tmw_basket_product_id"
        case lastRefreshedReceiptDate = "tmw_last_refreshed_receipt_date"
        // Legal agreement (versioned so updated documents can be re-accepted)
        case legalAcceptedVersion = "tmw_legal_accepted_version"
        case legalAcceptedAt = "tmw_legal_accepted_at"
        // Training personalisation
        case trainingGoal = "tmw_training_goal"
        case experienceLevel = "tmw_experience_level"
    }
}
