import StoreKit
import SwiftUI

@MainActor
struct SubscriptionPaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var container: AppDependencyContainer
    @StateObject private var viewModel = PaywallViewModel(container: AppDependencyContainer.shared)
    @State private var showCodeRedemption = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    heroSection
                    planComparisonSection
                    tierCardsSection
                    billingCycleSection
                    checkoutSection
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 120)
            }
            .background(Theme.canvasObsidian.ignoresSafeArea())
            .navigationTitle("Membership")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                    .foregroundColor(Theme.textSecondary)
                }
            }
            .task {
                await container.storeKitManager.loadStoreProducts()
            }
            .sheet(isPresented: $showCodeRedemption) {
                if let product = viewModel.productForSelectedPlan() {
                    codeRedemptionSheet(for: product)
                }
            }
        }
    }

    private var heroSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Train Smarter.")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.white)
            Text("Your Apple Watch already tracks the effort — Track My Workouts tells you what to do next.")
                .font(.system(size: 15, weight: .regular))
                .foregroundColor(Theme.textSecondary)
                .multilineTextAlignment(.leading)

            VStack(alignment: .leading, spacing: 12) {
                HeroFeatureRow(icon: "watchbadge.fill", title: "Dynamic Island BPM", subtitle: "Live Activity on your iPhone")
                HeroFeatureRow(icon: "bolt.fill", title: "AI Set Targets", subtitle: "Exact weight & reps every set")
                HeroFeatureRow(icon: "heart.text.square.fill", title: "Readiness Score", subtitle: "HRV, RHR, sleep, ACWR")
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.cardElevated.clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous)))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Theme.borderHairline, lineWidth: 1)
        )
    }

    private var planComparisonSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("What you get")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)

            PlanComparisonTableView(container: AppDependencyContainer.shared)
        }
    }

    private var tierCardsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Choose your plan")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)

            HStack(alignment: .top, spacing: 12) {
                TierCard(
                    tier: .pro,
                    viewModel: viewModel,
                    container: container,
                    isSelected: viewModel.selectedTierForCheckout == .pro
                ) {
                    viewModel.selectedTierForCheckout = .pro
                }

                TierCard(
                    tier: .elite,
                    viewModel: viewModel,
                    container: container,
                    isSelected: viewModel.selectedTierForCheckout == .elite,
                    isRecommended: true
                ) {
                    viewModel.selectedTierForCheckout = .elite
                }
            }

            if container.isFeatureUnlocked(.elite) == false {
                Button {
                    viewModel.selectedTierForCheckout = .lifetime
                } label: {
                    HStack {
                        Image(systemName: "crown.fill")
                            .foregroundColor(Theme.voltLime)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Lifetime Founder")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.white)
                            Text(container.storeKitManager.lifetimeProduct.map { "\($0.displayPrice) one-time" } ?? "Price loading…")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(Theme.textSecondary)
                                .lineLimit(1)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundColor(Theme.textSecondary)
                    }
                    .padding(14)
                    .background(Theme.cardSecondary.clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous)))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(Theme.borderHairline, lineWidth: 1)
                    )
                }
            }
        }
    }

    private var billingCycleSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Billing cycle")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)

            BillingCycleSelector(viewModel: viewModel)
        }
    }

    private var checkoutSection: some View {
        VStack(spacing: 12) {
            if let message = viewModel.purchaseResultMessage {
                HStack {
                    Image(systemName: message.contains("all set") ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                        .foregroundColor(message.contains("all set") ? Theme.success : Theme.danger)
                    Text(message)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(message.contains("all set") ? Theme.success : Theme.textSecondary)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background((message.contains("all set") ? Theme.success : Theme.danger).opacity(0.1).clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous)))
            }

            HStack(spacing: 12) {
                Button {
                    Task {
                        await viewModel.restorePurchases()
                    }
                } label: {
                    HStack {
                        Text("Restore Purchases")
                            .font(.system(size: 14, weight: .semibold))
                        Image(systemName: "arrow.triangle.2.circlepath")
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .foregroundColor(Theme.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Theme.cardElevated.clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous)))
                }

                Button {
                    Task {
                        await viewModel.startPurchase()
                    }
                } label: {
                    HStack {
                        if viewModel.isPurchasing {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .black))
                        } else {
                            Image(systemName: "sparkles")
                            Text(viewModel.selectedTierForCheckout == .lifetime ? "Buy Lifetime" : "Subscribe")
                        }
                    }
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(viewModel.selectedTierForCheckout == .lifetime ? Theme.voltLime : Theme.voltLime)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .disabled(viewModel.isPurchasing)
            }

            VStack(spacing: 4) {
                Text("Payment will be charged to your Apple ID account.")
                    .font(.system(size: 11, weight: .regular))
                    .foregroundColor(Theme.textMuted)
                Text("Subscriptions auto-renew unless cancelled 24 hours before the period ends.")
                    .font(.system(size: 11, weight: .regular))
                    .foregroundColor(Theme.textMuted)
                Text("You can manage subscriptions in Settings.")
                    .font(.system(size: 11, weight: .regular))
                    .foregroundColor(Theme.textMuted)
            }
            .multilineTextAlignment(.center)

            Button {
                showCodeRedemption = true
            } label: {
                HStack {
                    Text("Redeem Offer Code")
                        .font(.system(size: 12, weight: .medium))
                    Image(systemName: "gift.fill")
                        .font(.system(size: 12, weight: .medium))
                }
                .foregroundColor(Theme.textSecondary)
            }
            .disabled(viewModel.productForSelectedPlan() == nil)
        }
        .padding(16)
        .background(Theme.cardElevated.clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous)))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Theme.borderHairline, lineWidth: 1)
        )
        .padding(.horizontal, 16)
    }

    private func codeRedemptionSheet(for product: Product) -> some View {
        Text("Code Redemption")
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(.white)
            .padding()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Theme.canvasObsidian)
            .onAppear {
                SKPaymentQueue.default().presentCodeRedemptionSheet()
            }
    }
}

struct HeroFeatureRow: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Theme.voltLime)
                .frame(width: 28, height: 28)
                .background(Theme.voltLime.opacity(0.12).clipShape(Circle()))
            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white)
                Text(subtitle)
                    .font(.system(size: 11, weight: .regular))
                    .foregroundColor(Theme.textSecondary)
            }
            Spacer()
        }
    }
}

struct TierCard: View {
    let tier: SubscriptionTier
    @ObservedObject var viewModel: PaywallViewModel
    let container: AppDependencyContainer
    let isSelected: Bool
    var isRecommended: Bool = false
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    if isRecommended {
                        Text("BEST")
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .foregroundColor(.black)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(Theme.voltLime)
                            .clipShape(Capsule())
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        Text(tier.displayName)
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.white)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                        Text(tier.monthlyPriceString)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Theme.textSecondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    Spacer()
                }

                if tier == .elite && container.isFeatureUnlocked(.elite) == false {
                    if let badge = tier.freeTrialBadgeText {
                        Text(badge)
                            .font(.system(size: 11, weight: .semibold, design: .monospaced))
                            .foregroundColor(Theme.voltLime)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Theme.voltLime.opacity(0.12).clipShape(Capsule()))
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    ForEach(Array(tier.featureRows(container: AppDependencyContainer.shared).enumerated()), id: \.offset) { _, row in
                        HStack(spacing: 8) {
                            Image(systemName: row.icon)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(isSelected ? Theme.voltLime : Theme.textMuted)
                            Text(row.label)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.white)
                                .lineLimit(2)
                                .minimumScaleFactor(0.85)
                            Spacer()
                        }
                    }
                }

                if tier.isSubscription, let annualProduct = container.storeKitManager.currentProduct(for: tier, annual: true) {
                    Text(annualProduct.displayPrice)
                        .font(.system(size: 13, weight: .bold, design: .monospaced))
                        .foregroundColor(Theme.voltLime)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(isSelected ? Theme.voltLime.opacity(0.08).clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous)) : Theme.cardElevated.clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous)))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(isSelected ? Theme.voltLime : Theme.borderHairline, lineWidth: isSelected ? 1.5 : 1)
            )
        }
    }
}

extension SubscriptionTier {
    func featureRows(container: AppDependencyContainer) -> [(icon: String, label: String)] {
        switch self {
        case .free:
            return [
                (icon: "watchbadge.fill", label: "Apple Watch sync"),
                (icon: "figure.strengthtraining.traditional", label: "Manual set logging"),
                (icon: "clock.arrow.circlepath", label: "7-day history"),
                (icon: "waveform.path.ecg", label: "Tanaka heart rate zones"),
                (icon: "heart", label: "Basic readiness stats")
            ]
        case .pro:
            return [
                (icon: "figure.dress.line.vertical.figure", label: "Unlimited routines"),
                (icon: "list.bullet.rectangle", label: "Full 36+ exercise library"),
                (icon: "display", label: "Dynamic Island Live Activities"),
                (icon: "brain.head.profile", label: "Daily Readiness Score"),
                (icon: "heart.text.square.fill", label: "Karvonen HR zones"),
                (icon: "heart.fill", label: "Haptic zone alerts"),
                (icon: "arrow.triangle.2.circlepath", label: "CloudKit sync"),
                (icon: "chart.bar.fill", label: "Swift Charts analytics")
            ]
        case .elite:
            return [
                (icon: "brain.head.profile", label: "AI Progressive Overload"),
                (icon: "figure.strengthtraining.traditional", label: "Autoregulated deloads"),
                (icon: "figure.stand", label: "Muscle recovery heatmap"),
                (icon: "calendar", label: "Periodized mesocycles"),
                (icon: "doc.text", label: "CSV/JSON data export")
            ]
        }
    }
}

struct BillingCycleSelector: View {
    @ObservedObject var viewModel: PaywallViewModel

    var body: some View {
        HStack(spacing: 0) {
            ForEach(BillingCycle.allCases) { cycle in
                Button {
                    viewModel.selectedBillingCycle = cycle
                } label: {
                    Text(cycle.displayName)
                        .font(.system(size: 13, weight: .semibold, design: .monospaced))
                        .foregroundColor(viewModel.selectedBillingCycle == cycle ? .black : Theme.textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(viewModel.selectedBillingCycle == cycle ? Theme.voltLime : Color.clear)
                }
                if cycle != .oneTime {
                    Divider().background(Theme.borderHairline).frame(height: 24)
                }
            }
        }
        .background(Theme.cardSecondary.clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous)))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(Theme.borderHairline, lineWidth: 1)
        )
    }
}
