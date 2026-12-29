import StoreKit
import SwiftUI

@MainActor
struct SubscriptionSettingsView: View {
    @EnvironmentObject var container: AppDependencyContainer
    @State private var showPaywall = false
    @State private var showOnboarding = false
    @State private var openedLegalDocument: LegalDocumentSheet?
    @State private var showTrainingPreferences = false
    @State private var purchaseMessage: String?
    @State private var isPurchasing = false
    @State private var isRestoring = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    headerSection
                    membershipPlansSection
                    profileSection
                    dataSection
                    legalSection
                    aboutSection
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .padding(.bottom, 24)
            }
            .background(Theme.canvasObsidian.ignoresSafeArea())
            .navigationTitle("Membership")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showPaywall = true
                    } label: {
                        Text(container.subscriptionTier().shortName)
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .foregroundColor(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(TierBadgeBackground(tier: container.subscriptionTier()))
                            .clipShape(Capsule())
                    }
                }
            }
            .task {
                await container.storeKitManager.loadStoreProducts()
            }
            .sheet(isPresented: $showPaywall) {
                SubscriptionPaywallView()
            }
            .sheet(isPresented: $showOnboarding) {
                OnboardingFlowView()
            }
            .sheet(item: $openedLegalDocument) { sheet in
                LegalDocumentView(kind: sheet.kind)
            }
            .sheet(isPresented: $showTrainingPreferences) {
                TrainingPreferencesView()
            }
        }
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Account")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)
            HStack(spacing: 12) {
                Image(systemName: "person.fill")
                    .font(.system(size: 36))
                    .foregroundColor(Theme.accentPrimary)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Profile")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                    Text("Health data stays on this device and in iCloud.")
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 8)
                Image(systemName: "chevron.right")
                    .foregroundColor(Theme.textSecondary)
            }
            .padding(16)
            .background(Theme.cardElevated.clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous)))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Theme.borderHairline, lineWidth: 1)
            )
        }
    }

    private var membershipPlansSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Membership")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)

            VStack(alignment: .leading, spacing: 10) {
                SubscriptionStatusRow(tier: container.subscriptionTier(), container: container)
                Divider().background(Theme.borderHairline)
                SubscriptionDetailsRow(tier: container.subscriptionTier(), container: container)
            }
            .padding(16)
            .background(Theme.cardElevated.clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous)))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Theme.borderHairline, lineWidth: 1)
            )

            planCard(
                productID: AppIdentifiers.StoreProductID.proMonthly.rawValue,
                title: "Pro Monthly",
                priceSuffix: "/ month"
            )

            planCard(
                productID: AppIdentifiers.StoreProductID.lifetimeFounder.rawValue,
                title: "Lifetime Founder",
                priceSuffix: "one-time"
            )

            Button {
                Task { await restorePurchases() }
            } label: {
                HStack(spacing: 8) {
                    if isRestoring {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: Theme.textSecondary))
                    } else {
                        Image(systemName: "arrow.triangle.2.circlepath")
                    }
                    Text("Restore Purchases")
                        .font(.system(size: 14, weight: .semibold))
                    Spacer()
                }
                .foregroundColor(Theme.textSecondary)
                .padding(16)
                .background(Theme.cardElevated.clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous)))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(Theme.borderHairline, lineWidth: 1)
                )
            }
            .disabled(isRestoring)

            if let purchaseMessage = purchaseMessage {
                Text(purchaseMessage)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Button {
                showPaywall = true
            } label: {
                HStack {
                    Image(systemName: "sparkles")
                    Text("See All Plans")
                        .font(.system(size: 14, weight: .semibold))
                        .lineLimit(1)
                    Spacer()
                    Image(systemName: "chevron.right")
                }
                .foregroundColor(Theme.voltLime)
                .padding(16)
                .background(Theme.voltLime.opacity(0.08).clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous)))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(Theme.voltLime.opacity(0.3), lineWidth: 1)
                )
            }
        }
    }

    private func planCard(productID: String, title: String, priceSuffix: String) -> some View {
        let product = container.storeKitManager.product(withID: productID)
        let isActive = container.storeKitManager.purchasedProductIDs.contains(productID)

        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text(product?.displayName ?? title)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                Spacer(minLength: 8)
                if let product = product {
                    Text("\(product.displayPrice) \(priceSuffix)")
                        .font(.system(size: 13, weight: .semibold, design: .monospaced))
                        .foregroundColor(Theme.textSecondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                } else {
                    Text("Loading price…")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Theme.textMuted)
                        .lineLimit(1)
                }
            }

            if let product = product, !product.description.isEmpty {
                Text(product.description)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Button {
                Task { await purchase(product) }
            } label: {
                HStack(spacing: 8) {
                    if isPurchasing {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .black))
                    } else {
                        Text(isActive ? "Active" : (productID == AppIdentifiers.StoreProductID.lifetimeFounder.rawValue ? "Buy Lifetime" : "Subscribe"))
                            .font(.system(size: 14, weight: .bold))
                    }
                }
                .foregroundColor(.black)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(isActive ? Theme.cardSecondary : Theme.voltLime)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .disabled(isPurchasing || product == nil || isActive)
        }
        .padding(16)
        .background(Theme.cardElevated.clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous)))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Theme.borderHairline, lineWidth: 1)
        )
    }

    private func purchase(_ product: Product?) async {
        guard let product = product else { return }
        isPurchasing = true
        purchaseMessage = nil
        let ok = await container.storeKitManager.purchase(product)
        isPurchasing = false
        if ok {
            purchaseMessage = "Purchase complete. Thank you."
        } else {
            purchaseMessage = container.storeKitManager.lastErrorMessage
        }
    }

    private func restorePurchases() async {
        isRestoring = true
        purchaseMessage = nil
        await container.storeKitManager.restorePurchases()
        isRestoring = false
        if let error = container.storeKitManager.lastErrorMessage {
            purchaseMessage = error
        } else if container.storeKitManager.activeTier == .free {
            purchaseMessage = "No active purchases were found for this Apple ID."
        } else {
            purchaseMessage = "Purchases restored: \(container.storeKitManager.activeTier.displayName)."
        }
    }

    private var profileSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Profile & Preferences")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)

            VStack(spacing: 0) {
                Button {
                    showTrainingPreferences = true
                } label: {
                    SettingsRow(icon: container.trainingGoal().systemImage, title: "Training Goal", value: container.trainingGoal().displayName, color: Theme.accentPrimary)
                }
                .buttonStyle(.plain)
                Divider().background(Theme.borderHairline)
                Button {
                    showTrainingPreferences = true
                } label: {
                    SettingsRow(icon: container.experienceLevel().systemImage, title: "Experience Level", value: container.experienceLevel().displayName, color: Theme.accentPrimary)
                }
                .buttonStyle(.plain)
                Divider().background(Theme.borderHairline)
                SettingsRow(icon: "scalemass.fill", title: "Weight Unit", value: container.preferredWeightUnit().rawValue.uppercased(), color: Theme.accentPrimary)
                Divider().background(Theme.borderHairline)
                SettingsRow(icon: "timer", title: "Default Rest Timer", value: FormattingExtensions.formattedDurationPlateau(seconds: Double(container.defaultRestTimerSeconds())), color: Theme.accentPrimary)
                Divider().background(Theme.borderHairline)
                SettingsRow(icon: "figure.run", title: "Target Weekly Workouts", value: "\(container.sharedDefaults?.integer(forKey: AppIdentifiers.SharedStorageKeys.targetWeeklyWorkouts.rawValue) ?? 4)", color: Theme.accentPrimary)
                Divider().background(Theme.borderHairline)
                SettingsRow(icon: "heart.fill", title: "Max Heart Rate", value: "\(Int(container.maxHeartRate())) BPM", color: Theme.accentPrimary)
            }
            .background(Theme.cardElevated.clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous)))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Theme.borderHairline, lineWidth: 1)
            )
        }
    }

    private var dataSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Data & Privacy")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)

            VStack(spacing: 0) {
                SettingsRow(icon: "applecloud.fill", title: "iCloud Sync", value: "Enabled", color: Theme.textSecondary)
                Divider().background(Theme.borderHairline)
                SettingsRow(icon: "heart.text.square.fill", title: "Apple Health Write-Back", value: container.healthKitService.isAuthorized ? "Connected" : "Not connected", color: container.healthKitService.isAuthorized ? Theme.success : Theme.amber)
                Divider().background(Theme.borderHairline)
                SettingsRow(icon: "watch.fill", title: "Apple Watch Sync", value: connectionStatusText, color: connectionStatusColor)
            }
            .background(Theme.cardElevated.clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous)))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Theme.borderHairline, lineWidth: 1)
            )
        }
    }

    private var legalSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Legal & Safety")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)

            VStack(spacing: 0) {
                ForEach(LegalDocuments.Kind.allCases) { kind in
                    Button {
                        openedLegalDocument = LegalDocumentSheet(kind: kind)
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: kind.systemImage)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Theme.accentPrimary)
                                .frame(width: 26)
                            Text(kind.title)
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(.white)
                                .lineLimit(1)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(Theme.textMuted)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    Divider().background(Theme.borderHairline)
                }
                SettingsRow(
                    icon: "checkmark.seal.fill",
                    title: "Accepted Version",
                    value: container.sharedDefaults?.string(forKey: AppIdentifiers.SharedStorageKeys.legalAcceptedVersion.rawValue) ?? "Not accepted",
                    color: Theme.success
                )
            }
            .background(Theme.cardElevated.clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous)))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Theme.borderHairline, lineWidth: 1)
            )
        }
    }

    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("About")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)

            VStack(spacing: 0) {
                SettingsRow(icon: "info.circle.fill", title: "Version", value: "1.0.0 (1)", color: Theme.textSecondary)
                Divider().background(Theme.borderHairline)
                SettingsRow(icon: "doc.text.fill", title: "Export All Data", value: "JSON + CSV", color: Theme.accentPrimary)
            }
            .background(Theme.cardElevated.clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous)))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Theme.borderHairline, lineWidth: 1)
            )
        }
    }

    private var connectionStatusText: String {
        guard container.phoneConnectivityManager.isWatchPaired else { return "No watch paired" }
        if container.phoneConnectivityManager.isWatchReachable { return "Connected" }
        if container.phoneConnectivityManager.isWatchAppInstalled { return "Watch paused" }
        return "App not installed"
    }

    private var connectionStatusColor: Color {
        if container.phoneConnectivityManager.isWatchReachable { return Theme.success }
        if container.phoneConnectivityManager.isWatchPaired { return Theme.amber }
        return Theme.textSecondary
    }
}

struct SubscriptionStatusRow: View {
    let tier: SubscriptionTier
    let container: AppDependencyContainer

    var body: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(tier.displayName)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.white)
                Text(tier.featureSummary)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 8)
            Text(tier.shortName)
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundColor(.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Theme.cardSecondary)
                .clipShape(Capsule())
                .lineLimit(1)
        }
    }
}

struct SubscriptionDetailsRow: View {
    let tier: SubscriptionTier
    let container: AppDependencyContainer

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if tier.isSubscription, let product = container.storeKitManager.currentProduct(for: tier, annual: true) {
                HStack {
                    Text("Current plan")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Theme.textSecondary)
                    Spacer()
                    Text(product.displayPrice)
                        .font(.system(size: 13, weight: .semibold, design: .monospaced))
                        .foregroundColor(Theme.textSecondary)
                }
                if let expiration = container.storeKitManager.expirationDate {
                    HStack {
                        Text("Expires")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Theme.textSecondary)
                        Spacer()
                        Text(expiration.formatted(date: .abbreviated, time: .omitted))
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Theme.textSecondary)
                    }
                }
            } else {
                HStack {
                    Text("Current plan")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Theme.textSecondary)
                    Spacer()
                    Text("Free")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Theme.textSecondary)
                }
            }
        }
    }
}

struct SettingsRow: View {
    let icon: String
    let title: String
    let value: String
    let color: Color

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(color)
                .frame(width: 26)
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
            Spacer(minLength: 8)
            Text(value)
                .font(.system(size: 13, weight: .semibold, design: .monospaced))
                .foregroundColor(Theme.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
    }
}
