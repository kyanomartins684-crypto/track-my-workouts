import SwiftUI

enum WatchTheme {
    static let canvasObsidian = Color(red: 0.03, green: 0.025, blue: 0.03)
    static let cardElevated = Color(red: 0.095, green: 0.08, blue: 0.085)
    static let voltLime = Color(red: 0.96, green: 0.17, blue: 0.19)
    static let electricCyan = Color(red: 1.00, green: 0.44, blue: 0.38)
    static let borderHairline = Color.white.opacity(0.12)
    static let danger = Color(red: 1.00, green: 0.40, blue: 0.36)
    static let success = Color(red: 0.20, green: 0.80, blue: 0.55)
    static let amber = Color(red: 1.00, green: 0.68, blue: 0.18)
}

enum HeartRateZoneShape {
    static func arcColor(for zone: HeartRateZone) -> Color {
        switch zone {
        case .zone1: return Color(red: 0.22, green: 0.74, blue: 0.97)
        case .zone2: return Color(red: 0.06, green: 0.73, blue: 0.51)
        case .zone3: return Color(red: 0.96, green: 0.62, blue: 0.04)
        case .zone4: return Color(red: 0.98, green: 0.45, blue: 0.09)
        case .zone5: return Color(red: 0.94, green: 0.27, blue: 0.27)
        }
    }
}
