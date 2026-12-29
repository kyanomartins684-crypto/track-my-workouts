import SwiftUI

struct WatchStrengthSetLoggerView: View {
    @EnvironmentObject var sessionManager: WatchWorkoutSessionManager
    @State private var crownReps: Double = 8
    @State private var crownWeight: Double = 60
    @State private var crownRPE: Double = 8.0

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 12) {
                Text(sessionManager.activeExerciseName.isEmpty ? "Select Exercise" : sessionManager.activeExerciseName)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .lineLimit(1)

                if sessionManager.activeSetLabel.isEmpty {
                    Text("No set active")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.white.opacity(0.6))
                } else {
                    Text(sessionManager.activeSetLabel)
                        .font(.system(size: 12, weight: .medium, design: .monospaced))
                        .foregroundColor(WatchTheme.voltLime)
                }

                Spacer()

                RepAdjustRow(value: $crownReps, label: "Reps", unit: "", range: 1...25)
                WeightAdjustRow(value: $crownWeight, label: "Weight", unit: "kg", range: 0...300, step: 2.5)
                RPEStepper(value: $crownRPE)

                Spacer()

                Button {
                    logSet()
                } label: {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                        Text("Log Set")
                            .font(.system(size: 15, weight: .semibold))
                    }
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(WatchTheme.voltLime)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
            }
            .padding(.horizontal, 8)
            .padding(.top, 8)
        }
        .onAppear {
            crownReps = 8
            crownWeight = 60
            crownRPE = 8.0
        }
    }

    private func logSet() {
        guard sessionManager.isWorkoutActive else { return }
        sessionManager.logSet(
            completedReps: Int(crownReps),
            weightKg: crownWeight,
            rpe: crownRPE
        )
        WKInterfaceDevice.current().play(.click)
    }
}

struct RepAdjustRow: View {
    @Binding var value: Double
    let label: String
    let unit: String
    let range: ClosedRange<Double>
    @State private var deltaDirection: DeltaDirection = .none

    var body: some View {
        VStack(spacing: 4) {
            HStack {
                Button {
                    if value > range.lowerBound {
                        value -= 1
                        WKInterfaceDevice.current().play(.click)
                    }
                } label: {
                    Image(systemName: "minus.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(WatchTheme.danger)
                }

                Spacer()

                VStack(spacing: 0) {
                    Text("\(Int(value))")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    Text(label)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(.white.opacity(0.6))
                }

                Spacer()

                Button {
                    if value < range.upperBound {
                        value += 1
                        WKInterfaceDevice.current().play(.click)
                    }
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(WatchTheme.success)
                }
            }
        }
    }
}

struct WeightAdjustRow: View {
    @Binding var value: Double
    let label: String
    let unit: String
    let range: ClosedRange<Double>
    let step: Double

    var body: some View {
        VStack(spacing: 4) {
            HStack {
                Button {
                    if value > range.lowerBound {
                        value = max(range.lowerBound, value - step)
                        WKInterfaceDevice.current().play(.click)
                    }
                } label: {
                    Image(systemName: "minus.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(WatchTheme.danger)
                }

                Spacer()

                VStack(spacing: 0) {
                    Text(String(format: "%.1f", value))
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    Text("\(label) \(unit)")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(.white.opacity(0.6))
                }

                Spacer()

                Button {
                    if value < range.upperBound {
                        value = min(range.upperBound, value + step)
                        WKInterfaceDevice.current().play(.click)
                    }
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(WatchTheme.success)
                }
            }
        }
    }
}

struct RPEStepper: View {
    @Binding var value: Double
    private let values: [Double] = [6.0, 6.5, 7.0, 7.5, 8.0, 8.5, 9.0, 9.5, 10.0]

    var body: some View {
        HStack(spacing: 6) {
            ForEach(values, id: \.self) { v in
                Button {
                    value = v
                    WKInterfaceDevice.current().play(.click)
                } label: {
                    Text(v == floor(v) ? "\(Int(v))" : "\(v, specifier: "%.1f")")
                        .font(.system(size: 11, weight: v == value ? .bold : .medium, design: .monospaced))
                        .foregroundColor(v == value ? .black : .white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 4)
                        .background(v == value ? WatchTheme.voltLime : Color.clear)
                }
            }
        }
        .background(WatchTheme.cardElevated.clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous)))
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(WatchTheme.borderHairline, lineWidth: 1)
        )
    }
}

enum DeltaDirection {
    case none
    case up
    case down
}
