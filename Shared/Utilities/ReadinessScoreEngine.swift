import Foundation

public struct ReadinessScoreEngine {
    private let severityCapSigma: Double = 5.0
    private let hrvZLow: Double = -2.0
    private let hrvZHigh: Double = 1.5
    private let rhrPenaltyPerBpmAboveBaseline: Double = 3.0
    private let rhrExcellentThreshold: Double = -2.0
    private let sleepDurationTargetHours: Double = 8.0
    private let sleepDurationScoreMax: Double = 14.0
    private let restorativeSleepBonusMax: Double = 6.0
    private let restorativeSleepMinutesThreshold: Double = 35.0
    private let acwrFavorableLow: Double = 0.80
    private let acwrFavorableHigh: Double = 1.30
    private let acwrRiskThreshold: Double = 1.80
    private let acwrUnderenergyPoints: Double = 9.0
    private let acuteWindowDays: Int = 7
    private let chronicWindowDays: Int = 28

    public init() {}

    public func generateDailyReport(
        date: Date,
        hrvSeries: [(date: Date, sdnnMs: Double)],
        rhrSeries: [(date: Date, bpm: Double)],
        sleepResult: (totalHours: Double, deepMinutes: Double, remMinutes: Double)?,
        recentSessionTRIMP: [Double],
        todayMaxHR: Double,
        todayRestingHR: Double?,
        preferredDisciplines: [WorkoutDiscipline]
    ) -> DailyReadinessReport {
        let hrvToday = mostRecent(hrvSeries, onOrBefore: date).map(\.sdnnMs) ?? 0.0
        let rhrToday = mostRecent(rhrSeries, onOrBefore: date).map(\.bpm) ?? todayRestingHR ?? 60.0

        let hrvWindow = WindowedSeries(hrvSeries, onOrBefore: date, days: 30)
        let rhrWindow = WindowedSeries(rhrSeries, onOrBefore: date, days: 30)

        let baselineHRV = hrvWindow.mean
        let sigmaHRV = hrvWindow.standardDeviation(minimumSigma: severityCapSigma)
        let zHRV = baselineHRV > 0 ? (hrvToday - baselineHRV) / sigmaHRV : 0.0
        let hrvScore = clampedHrvPoints(z: zHRV)

        let baselineRHR = rhrWindow.mean
        let rhrDelta = rhrToday - baselineRHR
        let rhrScore = rhrPoints(delta: rhrDelta)

        let sleepScore = sleepScore(
            totalHours: sleepResult?.totalHours ?? 0,
            deepMinutes: sleepResult?.deepMinutes ?? 0,
            remMinutes: sleepResult?.remMinutes ?? 0
        )
        let (totalSleepHours, deepMinutes, remMinutes) = sleepResult
            .map { ($0.totalHours, $0.deepMinutes, $0.remMinutes) }
            ?? (0.0, 0.0, 0.0)
        let restorativeSleepMinutes = deepMinutes + remMinutes

        let acuteTRIMP = recentSessionTRIMP.rollingAverage(days: acuteWindowDays)
        let chronicTRIMP = max(recentSessionTRIMP.rollingAverage(days: chronicWindowDays), 15.0)
        let acwrRatio = chronicTRIMP > 0 ? acuteTRIMP / chronicTRIMP : 1.0
        let acwrScore = acwrPoints(ratio: acwrRatio)

        let overallScore = min(max(Int(hrvScore + rhrScore + sleepScore + acwrScore), 0), 100)

        let readinessState = ReadinessState.state(for: overallScore)

        let recommended = recommendedDiscipline(
            state: readinessState,
            hrvRatio: baselineHRV > 0 ? hrvToday / baselineHRV : 1.0,
            rhrDelta: rhrDelta,
            sleepHours: totalSleepHours,
            acwrRatio: acwrRatio,
            preferredDisciplines: preferredDisciplines
        )

        let headline = coachingHeadline(
            state: readinessState,
            hrvRatio: baselineHRV > 0 ? hrvToday / baselineHRV : 1.0,
            rhrDelta: rhrDelta,
            acwrRatio: acwrRatio
        )

        let explanation = CoachingExplanation(
            hrvMs: hrvToday,
            baselineHrvMs: baselineHRV,
            rhrBPM: rhrToday,
            baselineRhrBPM: baselineRHR,
            sleepHours: totalSleepHours,
            acwr: acwrRatio,
            state: readinessState,
            recommended: recommended
        ).render()

        return DailyReadinessReport(
            id: UUID(),
            date: date,
            overallScore: overallScore,
            readinessState: readinessState,
            latestHRVMilliseconds: hrvToday,
            baselineHRVMilliseconds: baselineHRV,
            hrvPercentageDelta: baselineHRV > 0 ? ((hrvToday - baselineHRV) / baselineHRV) * 100.0 : 0.0,
            latestRestingHeartRateBPM: rhrToday,
            baselineRestingHeartRateBPM: baselineRHR,
            sleepDurationHours: totalSleepHours,
            restorativeSleepMinutes: restorativeSleepMinutes,
            acuteWorkloadTRIMP: acuteTRIMP,
            chronicWorkloadTRIMP: chronicTRIMP,
            acwrRatio: acwrRatio,
            recommendedDiscipline: recommended,
            coachingHeadline: headline,
            coachingExplanation: explanation
        )
    }

    private func mostRecent(_ series: [(date: Date, sdnnMs: Double)], onOrBefore date: Date) -> (date: Date, sdnnMs: Double)? {
        series.filter { $0.date <= date }.max(by: { $0.date < $1.date })
    }

    private func mostRecent(_ series: [(date: Date, bpm: Double)], onOrBefore date: Date) -> (date: Date, bpm: Double)? {
        series.filter { $0.date <= date }.max(by: { $0.date < $1.date })
    }

    private func clampedHrvPoints(z: Double) -> Double {
        let clamped = min(max(z, hrvZLow), hrvZHigh)
        let span = hrvZHigh - hrvZLow
        guard span > 0 else { return 20.0 }
        let fraction = (clamped - hrvZLow) / span
        return 0 + (40.0 - 0) * fraction
    }

    private func rhrPoints(delta: Double) -> Double {
        if delta <= -rhrExcellentThreshold {
            return 25.0
        }
        let overBaseline = delta
        let penalty = max(overBaseline, 0.0) * rhrPenaltyPerBpmAboveBaseline
        return max(25.0 - penalty, 0.0)
    }

    private func sleepScore(totalHours: Double, deepMinutes: Double, remMinutes: Double) -> Double {
        let durationScore = min(max(totalHours / sleepDurationTargetHours, 0.0), 1.0) * sleepDurationScoreMax
        let restorativeFraction = (deepMinutes + remMinutes) / max((totalHours * 60.0), 1.0)
        let restorativeBonus = restorativeFraction >= (restorativeSleepMinutesThreshold / 100.0)
            ? restorativeSleepBonusMax
            : restorativeSleepBonusMax * (restorativeFraction / (restorativeSleepMinutesThreshold / 100.0))
        return durationScore + min(restorativeBonus, restorativeSleepBonusMax)
    }

    private func acwrPoints(ratio: Double) -> Double {
        if ratio >= acwrFavorableLow && ratio <= acwrFavorableHigh {
            return 15.0
        }
        if ratio < acwrFavorableLow {
            let shortfall = acwrFavorableLow - ratio
            let underScaled = max(1.0 - shortfall / acwrFavorableLow, 0.0)
            return acwrUnderenergyPoints * underScaled
        }
        if ratio >= acwrRiskThreshold {
            return 0.0
        }
        let overage = ratio - acwrFavorableHigh
        let span = acwrRiskThreshold - acwrFavorableHigh
        let scaled = max(1.0 - (overage / span), 0.0)
        return 15.0 * scaled
    }

    private func recommendedDiscipline(
        state: ReadinessState,
        hrvRatio: Double,
        rhrDelta: Double,
        sleepHours: Double,
        acwrRatio: Double,
        preferredDisciplines: [WorkoutDiscipline]
    ) -> WorkoutDiscipline {
        func preferredOrFallback(_ candidates: [WorkoutDiscipline]) -> WorkoutDiscipline {
            for candidate in candidates {
                if preferredDisciplines.contains(candidate) {
                    return candidate
                }
            }
            return candidates.first ?? .strengthHypertrophy
        }

        switch state {
        case .peakPrime:
            if acwrRatio > 1.0 {
                return preferredOrFallback([.strengthHypertrophy, .powerStrength])
            } else {
                return preferredOrFallback([.zone2Endurance, .strengthHypertrophy])
            }
        case .readyToTrain:
            if hrvRatio >= 1.0 && rhrDelta <= 0 {
                return preferredOrFallback([.strengthHypertrophy, .zone2Endurance])
            } else {
                return preferredOrFallback([.zone2Endurance, .mobilityRecovery])
            }
        case .moderateStrain:
            if sleepHours < 6.0 {
                return preferredOrFallback([.mobilityRecovery, .zone2Endurance])
            }
            return preferredOrFallback([.zone2Endurance, .mobilityRecovery])
        case .recoveryNeeded:
            return preferredOrFallback([.mobilityRecovery, .zone2Endurance])
        }
    }

    private func coachingHeadline(
        state: ReadinessState,
        hrvRatio: Double,
        rhrDelta: Double,
        acwrRatio: Double
    ) -> String {
        switch state {
        case .peakPrime:
            if acwrRatio > 1.0 {
                return "Fresh and loaded — a strong day to push hard."
            }
            return "Your system is primed for a high-quality session."
        case .readyToTrain:
            if rhrDelta <= 0 {
                return "Resting heart rate is settled — train normally today."
            }
            return "All clear for a normal session with steady pacing."
        case .moderateStrain:
            return "Fatigue is creeping in — choose a controlled session."
        case .recoveryNeeded:
            return "Recovery first — keep today light and restorative."
        }
    }

    private struct WindowedSeries {
        let values: [Double]
        let mean: Double
        let standardDeviation: Double

        init(_ series: [(date: Date, sdnnMs: Double)], onOrBefore date: Date, days: Int) {
            let cutoff = Calendar.current.date(byAdding: .day, value: -days, to: date) ?? date
            let values = series
                .filter { $0.date >= cutoff && $0.date <= date }
                .map(\.sdnnMs)
            self.values = values
            self.mean = values.isEmpty ? 0 : values.reduce(0, +) / Double(values.count)
            self.standardDeviation = Self.stdev(values, mean: self.mean)
        }

        init(_ series: [(date: Date, bpm: Double)], onOrBefore date: Date, days: Int) {
            let cutoff = Calendar.current.date(byAdding: .day, value: -days, to: date) ?? date
            let values = series
                .filter { $0.date >= cutoff && $0.date <= date }
                .map(\.bpm)
            self.values = values
            self.mean = values.isEmpty ? 0 : values.reduce(0, +) / Double(values.count)
            self.standardDeviation = Self.stdev(values, mean: self.mean)
        }

        private static func stdev(_ values: [Double], mean: Double) -> Double {
            guard values.count > 1 else { return 0 }
            let variance = values.map { pow($0 - mean, 2) }.reduce(0, +) / Double(values.count - 1)
            return max(sqrt(variance), 0)
        }

        func standardDeviation(minimumSigma: Double) -> Double {
            max(standardDeviation, minimumSigma)
        }
    }

    private struct CoachingExplanation {
        let hrvMs: Double
        let baselineHrvMs: Double
        let rhrBPM: Double
        let baselineRhrBPM: Double
        let sleepHours: Double
        let acwr: Double
        let state: ReadinessState
        let recommended: WorkoutDiscipline

        func render() -> String {
            let hrvDeltaWord = hrvMs >= baselineHrvMs ? "elevated" : "suppressed"
            let rhrDeltaWord = rhrBPM <= baselineRhrBPM ? "at or below" : "above"
            let acwrWord: String
            switch acwr {
            case ..<0.8: acwrWord = "below the ideal training window"
            case 0.8..<1.3: acwrWord = "in a healthy training range"
            case 1.3..<1.8: acwrWord = "above the ideal window and trending toward overreaching risk"
            default: acwrWord = "above the safe chronic-loading range"
            }

            return """
            HRV is \(hrvDeltaWord) at \(Int(hrvMs)) ms compared with your \(Int(baselineHrvMs)) ms baseline, \
            and resting heart rate sits at \(Int(rhrBPM)) bpm, \(rhrDeltaWord) your \(Int(baselineRhrBPM)) bpm baseline. \
            Last night you slept \(String(format: "%.1f", sleepHours)) hours. \
            Your acute-to-chronic workload ratio is \(String(format: "%.2f", acwr)), which is \(acwrWord). \
            Today the best use of your training time is \(recommended.displayName.lowercased()), \
            which matches your current readiness and helps you progress without digging a fatigue hole.
            """
        }
    }
}

public extension Array where Element == Double {
    func rollingAverage(days: Int) -> Double {
        guard !isEmpty else { return 0 }
        let window = Swift.min(days, count)
        return suffix(window).reduce(0, +) / Double(window)
    }
}
