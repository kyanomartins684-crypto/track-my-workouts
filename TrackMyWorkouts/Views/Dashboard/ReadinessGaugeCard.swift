import SwiftUI

struct ReadinessGaugeCard: View {
    let score: Int
    let state: ReadinessState

    @State private var animatedScore: Double = 0
    private let arcInset: CGFloat = 0.18

    var body: some View {
        VStack(spacing: 8) {
            GaugeArc(score: animatedScore, state: state)
                .frame(height: 90)
            HStack(spacing: 12) {
                Text("\(score)")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundColor(gaugeColor)
                Text("out of 100")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(Theme.textSecondary)
                Spacer()
                Text(state.displayName)
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .foregroundColor(stateColor.foregroundColor)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(stateColor.background.opacity(0.9).clipShape(Capsule()))
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.9)) {
                animatedScore = Double(score)
            }
        }
        .onChange(of: score) { newValue in
            withAnimation(.easeOut(duration: 0.5)) {
                animatedScore = Double(newValue)
            }
        }
    }

    private var gaugeColor: Color {
        switch state {
        case .peakPrime: return Theme.voltLime
        case .readyToTrain: return Theme.electricCyan
        case .moderateStrain: return Color(red: 0.96, green: 0.62, blue: 0.04)
        case .recoveryNeeded: return Theme.danger
        }
    }

    private var stateColor: (foregroundColor: Color, background: Color) {
        switch state {
        case .peakPrime: return (Theme.voltLime, Theme.voltLime.opacity(0.15))
        case .readyToTrain: return (Theme.electricCyan, Theme.electricCyan.opacity(0.15))
        case .moderateStrain: return (Color(red: 0.96, green: 0.62, blue: 0.04), Color(red: 0.96, green: 0.62, blue: 0.04).opacity(0.15))
        case .recoveryNeeded: return (Theme.danger, Theme.danger.opacity(0.15))
        }
    }
}

struct GaugeArc: View {
    let score: Double
    let state: ReadinessState
    private let width: CGFloat = 12
    private let fullRotation: Double = 240

    var body: some View {
        ZStack {
            Circle()
                .trim(from: 0, to: 1)
                .stroke(Color.white.opacity(0.08), lineWidth: width)
                .rotationEffect(.degrees(-150))
                .rotation3DEffect(.degrees(180), axis: (x: 1, y: 0, z: 0))

            Circle()
                .trim(from: 0, to: max(min(score / 100.0, 1), 0))
                .stroke(gaugeColor, style: StrokeStyle(lineWidth: width, lineCap: .round))
                .rotationEffect(.degrees(-150))
                .rotation3DEffect(.degrees(180), axis: (x: 1, y: 0, z: 0))
                .shadow(color: gaugeColor.opacity(0.6), radius: 8, x: 0, y: 4)

            VStack(spacing: 0) {
                Text("\(Int(score))")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text("/ 100")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Theme.textMuted)
            }
        }
    }

    private var gaugeColor: Color {
        switch state {
        case .peakPrime: return Theme.voltLime
        case .readyToTrain: return Theme.electricCyan
        case .moderateStrain: return Color(red: 0.96, green: 0.62, blue: 0.04)
        case .recoveryNeeded: return Theme.danger
        }
    }
}
