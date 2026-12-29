import Foundation

public enum FormattingExtensions {
    public static func formattedDuration(seconds: TimeInterval) -> String {
        let totalSeconds = Int(seconds)
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let secs = totalSeconds % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, secs)
        }
        return String(format: "%02d:%02d", minutes, secs)
    }

    public static func formattedDurationPlateau(seconds: TimeInterval) -> String {
        let totalSeconds = Int(seconds)
        let minutes = totalSeconds / 60
        let secs = totalSeconds % 60
        return String(format: "%d:%02d", minutes, secs)
    }

    public static func formattedTimerInterval(from startDate: Date, to endDate: Date?) -> String {
        if let endDate = endDate {
            let remaining = endDate.timeIntervalSinceNow
            if remaining > 0 {
                return formattedDurationPlateau(seconds: remaining)
            }
            return "0:00"
        }
        return formattedDuration(seconds: Date().timeIntervalSince(startDate))
    }

    public static func formattedVolumeKg(_ kg: Double, unit: WeightUnit) -> String {
        unit.format(kg)
    }

    public static func formattedActiveCalories(_ kcal: Double) -> String {
        String(format: "%.0f kcal", kcal)
    }

    public static func formattedHeartRate(_ bpm: Double) -> String {
        String(format: "%.0f BPM", bpm)
    }

    public static func formattedZoneLabel(_ zone: HeartRateZone) -> String {
        zone.displayName
    }

    public static func formattedShortZoneLabel(_ zone: HeartRateZone) -> String {
        zone.shortName
    }

    public static func formattedReadinessScore(_ score: Int) -> String {
        String(format: "%d / 100", score)
    }

    public static func formattedSleepHours(_ hours: Double) -> String {
        let totalMinutes = Int(hours * 60.0)
        let h = totalMinutes / 60
        let m = totalMinutes % 60
        if h > 0 {
            return "\(h)h \(m)m"
        }
        return "\(m) min"
    }

    public static func formattedHRVDeltas(latest: Double, baseline: Double) -> String {
        guard baseline > 0 else { return "\(Int(latest)) ms" }
        let delta = ((latest - baseline) / baseline) * 100.0
        let sign = delta >= 0 ? "+" : ""
        return "\(Int(latest)) ms (\(sign)\(String(format: "%.0f", delta))%)"
    }

    public static func formattedTRIMP(_ value: Double) -> String {
        String(format: "%.0f", value)
    }

    public static func formattedACWR(_ value: Double) -> String {
        String(format: "%.2f", value)
    }

    public static func formattedPercentage(_ value: Double, decimals: Int = 0) -> String {
        String(format: "%.\(decimals)f%%", value)
    }

    public static func zonePercentageBounds(_ zone: HeartRateZone) -> (low: Int, high: Int) {
        let low = Int(zone.percentageBounds.lowerBound * 100)
        let high = Int(zone.percentageBounds.upperBound * 100)
        return (low, high)
    }
}
