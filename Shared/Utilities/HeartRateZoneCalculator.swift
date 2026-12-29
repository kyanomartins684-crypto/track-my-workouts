import Foundation

public enum HeartRateZoneCalculator {
    public static let defaultEstimateMaxHeartRate = 190.0

    public static func estimatedMaxHeartRate(age: Int?) -> Double {
        guard let age = age, age > 0 else { return defaultEstimateMaxHeartRate }
        return 208.0 - (0.7 * Double(age))
    }

    public static func zoneBounds(
        for zone: HeartRateZone,
        maxHR: Double,
        restingHR: Double?
    ) -> ClosedRange<Double> {
        let pLow = zone.percentageBounds.lowerBound
        let pHigh = zone.percentageBounds.upperBound

        if let restingHR = restingHR, restingHR < maxHR {
            let hrReserve = maxHR - restingHR
            let lower = hrReserve * pLow + restingHR
            let upper = hrReserve * pHigh + restingHR
            return lower...upper
        } else {
            let lower = maxHR * pLow
            let upper = maxHR * pHigh
            return lower...upper
        }
    }

    public static func classify(
        bpm: Double,
        maxHR: Double,
        restingHR: Double?
    ) -> HeartRateZone {
        let zones = HeartRateZone.allCases.reversed()
        for zone in zones {
            let bounds = zoneBounds(for: zone, maxHR: maxHR, restingHR: restingHR)
            if bpm >= bounds.lowerBound {
                return zone
            }
        }
        return .zone1
    }

    public static func normalizedZoneProgress(
        bpm: Double,
        maxHR: Double,
        restingHR: Double?
    ) -> Double {
        let zone = classify(bpm: bpm, maxHR: maxHR, restingHR: restingHR)
        let bounds = zoneBounds(for: zone, maxHR: maxHR, restingHR: restingHR)
        let range = bounds.upperBound - bounds.lowerBound
        guard range > 0 else { return 0.0 }
        let raw = (bpm - bounds.lowerBound) / range
        return min(max(raw, 0.0), 1.0)
    }

    public static func calculateSessionTRIMP(
        durationMinutes: Double,
        averageHR: Double,
        maxHR: Double,
        restingHR: Double
    ) -> Double {
        guard maxHR > restingHR else { return 0.0 }
        let deltaHRRatio = (averageHR - restingHR) / (maxHR - restingHR)
        let clampedDelta = min(max(deltaHRRatio, 0.0), 1.0)
        let coefficient = 0.64 * exp(1.92 * clampedDelta)
        return durationMinutes * clampedDelta * coefficient
    }
}

public extension HeartRateZone {
    static func zone(for bpm: Double, maxHR: Double, restingHR: Double?) -> HeartRateZone {
        HeartRateZoneCalculator.classify(bpm: bpm, maxHR: maxHR, restingHR: restingHR)
    }
}

