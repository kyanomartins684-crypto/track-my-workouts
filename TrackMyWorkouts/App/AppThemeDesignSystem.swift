import SwiftUI

public enum Theme {
    // Red & black palette. Constant names are kept for compatibility with existing views.
    public static let canvasObsidian = Color(red: 0.03, green: 0.025, blue: 0.03)
    public static let cardElevated = Color(red: 0.095, green: 0.08, blue: 0.085)
    public static let cardSecondary = Color(red: 0.16, green: 0.125, blue: 0.13)
    /// Primary accent (was lime). Now a strong signal red.
    public static let voltLime = Color(red: 0.96, green: 0.17, blue: 0.19)
    /// Secondary accent (was cyan). Now a warm coral that stays in the red family.
    public static let electricCyan = Color(red: 1.00, green: 0.44, blue: 0.38)
    public static let borderHairline = Color.white.opacity(0.12)
    public static let textPrimary = Color.white
    public static let textSecondary = Color.white.opacity(0.82)
    public static let textMuted = Color.white.opacity(0.60)
    public static let danger = Color(red: 1.00, green: 0.40, blue: 0.36)
    public static let success = Color(red: 0.20, green: 0.80, blue: 0.55)
    public static let amber = Color(red: 1.00, green: 0.68, blue: 0.18)

    public static let defaultRestTimerSeconds: Int = 90

    // MARK: - Design tokens (red & black system)

    /// Primary call-to-action colour. Red on black.
    public static let accentPrimary = Color(red: 0.96, green: 0.17, blue: 0.19)
    public static let buttonTextOnAccent = Color.black
    public static let cardCorner: CGFloat = 18
    public static let buttonCorner: CGFloat = 16

    public static func titleFont(_ size: CGFloat) -> Font {
        .system(size: size, weight: .bold, design: .default)
    }

    public static func cardTitleFont(_ size: CGFloat) -> Font {
        .system(size: size, weight: .semibold, design: .default)
    }

    public static func bodyFont(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .default)
    }

    public static func captionFont(_ size: CGFloat) -> Font {
        .system(size: size, weight: .medium, design: .default)
    }

    public static func buttonFont(_ size: CGFloat) -> Font {
        .system(size: size, weight: .semibold, design: .default)
    }
}

public struct TelemetryCardStyle: ViewModifier {
    public func body(content: Content) -> some View {
        content
            .padding(.vertical, 18)
            .padding(.horizontal, 18)
            .background(Theme.cardElevated)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Theme.borderHairline, lineWidth: 1)
            )
    }
}

public struct MonospacedMetricFont: ViewModifier {
    public let size: CGFloat
    public let weight: Font.Weight

    public func body(content: Content) -> some View {
        content
            .font(.system(size: size, weight: weight, design: .monospaced))
    }
}

public extension View {
    func telemetryCardStyle() -> some View {
        modifier(TelemetryCardStyle())
    }

    func monospacedMetricFont(size: CGFloat, weight: Font.Weight = .regular) -> some View {
        modifier(MonospacedMetricFont(size: size, weight: weight))
    }

    func telemetryCardShadow() -> some View {
        self.shadow(color: .black.opacity(0.35), radius: 14, x: 0, y: 8)
    }
}
