import SwiftUI

/// Full-screen first-launch agreement screen. The agree box always starts unchecked.
struct LegalConsentGateView: View {
    var onAccepted: () -> Void = {}
    @EnvironmentObject var container: AppDependencyContainer
    @State private var hasAgreed = false
    @State private var openedDocument: LegalDocumentSheet?
    @State private var acceptedVersion: String?

    var body: some View {
        ZStack {
            Theme.canvasObsidian.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    documentsCard
                    agreeBox
                    continueButton
                }
                .padding(.horizontal, 20)
                .padding(.top, 28)
                .padding(.bottom, 32)
            }
        }
        .preferredColorScheme(.dark)
        .sheet(item: $openedDocument) { sheet in
            LegalDocumentView(kind: sheet.kind)
        }
        .onAppear {
            acceptedVersion = container.sharedDefaults?.string(forKey: AppIdentifiers.SharedStorageKeys.legalAcceptedVersion.rawValue)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: "checkmark.shield.fill")
                .font(.system(size: 44, weight: .semibold))
                .foregroundColor(Theme.accentPrimary)
            Text("Before You Train")
                .font(Theme.titleFont(30))
                .foregroundColor(Theme.textPrimary)
            Text("Please read and accept our Terms of Use, Privacy Policy and Health Disclaimer. They explain what the app does, how your health data is handled, and the risks of exercise.")
                .font(Theme.bodyFont(16))
                .foregroundColor(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var documentsCard: some View {
        VStack(spacing: 0) {
            ForEach(Array(LegalDocuments.Kind.allCases.enumerated()), id: \.element.id) { index, kind in
                Button {
                    openedDocument = LegalDocumentSheet(kind: kind)
                } label: {
                    HStack(spacing: 14) {
                        Image(systemName: kind.systemImage)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Theme.accentPrimary)
                            .frame(width: 32, height: 32)
                            .background(Theme.accentPrimary.opacity(0.14).clipShape(Circle()))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(kind.title)
                                .font(Theme.cardTitleFont(16))
                                .foregroundColor(Theme.textPrimary)
                            Text("Tap to read")
                                .font(Theme.captionFont(13))
                                .foregroundColor(Theme.textMuted)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Theme.textMuted)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                if index < LegalDocuments.Kind.allCases.count - 1 {
                    Divider().background(Theme.borderHairline).padding(.leading, 62)
                }
            }
        }
        .background(Theme.cardElevated)
        .clipShape(RoundedRectangle(cornerRadius: Theme.cardCorner, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: Theme.cardCorner, style: .continuous)
                .stroke(Theme.borderHairline, lineWidth: 1)
        )
    }

    private var agreeBox: some View {
        Button {
            hasAgreed.toggle()
        } label: {
            HStack(alignment: .top, spacing: 14) {
                Image(systemName: hasAgreed ? "checkmark.square.fill" : "square")
                    .font(.system(size: 26, weight: .medium))
                    .foregroundColor(hasAgreed ? Theme.accentPrimary : Theme.textSecondary)
                VStack(alignment: .leading, spacing: 4) {
                    Text("I agree to the Terms of Use, Privacy Policy and Health Disclaimer.")
                        .font(Theme.bodyFont(16, weight: .semibold))
                        .foregroundColor(Theme.textPrimary)
                        .multilineTextAlignment(.leading)
                    Text("I understand this app is not medical advice, and that I exercise at my own risk.")
                        .font(Theme.captionFont(13))
                        .foregroundColor(Theme.textSecondary)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
            }
            .padding(16)
            .background(Theme.cardSecondary)
            .clipShape(RoundedRectangle(cornerRadius: Theme.cardCorner, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: Theme.cardCorner, style: .continuous)
                    .stroke(hasAgreed ? Theme.accentPrimary.opacity(0.7) : Theme.borderHairline, lineWidth: 1.5)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(hasAgreed ? [.isButton, .isSelected] : .isButton)
        .accessibilityLabel("I agree to the Terms of Use, Privacy Policy and Health Disclaimer")
    }

    private var continueButton: some View {
        Button {
            container.sharedDefaults?.set(LegalDocuments.currentVersion, forKey: AppIdentifiers.SharedStorageKeys.legalAcceptedVersion.rawValue)
            container.sharedDefaults?.set(Date().timeIntervalSince1970, forKey: AppIdentifiers.SharedStorageKeys.legalAcceptedAt.rawValue)
            acceptedVersion = LegalDocuments.currentVersion
            onAccepted()
        } label: {
            Text("Continue")
                .font(Theme.buttonFont(18))
                .foregroundColor(hasAgreed ? Theme.buttonTextOnAccent : Theme.textMuted)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(hasAgreed ? Theme.accentPrimary : Theme.cardSecondary)
                .clipShape(RoundedRectangle(cornerRadius: Theme.buttonCorner, style: .continuous))
        }
        .disabled(!hasAgreed)
        .opacity(hasAgreed ? 1 : 0.55)
    }
}

struct LegalDocumentSheet: Identifiable {
    let kind: LegalDocuments.Kind
    var id: String { kind.rawValue }
}

/// Scrollable reader for one legal document. Reused from first launch and from Settings.
struct LegalDocumentView: View {
    let kind: LegalDocuments.Kind
    @Environment(\.dismiss) private var dismiss

    private var document: (title: String, body: String) {
        LegalDocuments.document(for: kind)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                Text(document.body)
                    .font(Theme.bodyFont(15))
                    .foregroundColor(Theme.textPrimary.opacity(0.92))
                    .lineSpacing(5)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
            }
            .background(Theme.canvasObsidian.ignoresSafeArea())
            .navigationTitle(document.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundColor(Theme.accentPrimary)
                        .font(Theme.bodyFont(16, weight: .semibold))
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
