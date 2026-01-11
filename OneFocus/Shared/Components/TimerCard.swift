import SwiftUI

/// Minimal countdown card to emphasize focus urgency
struct TimerCard: View {
    let remainingSeconds: Int

    @State private var pulse = false
    @State private var didEndAnimate = false

    private var timeText: String {
        let minutes = remainingSeconds / 60
        let seconds = remainingSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    private var textColor: Color {
        switch remainingSeconds {
        case 0..<60:
            return .red
        case 60..<300:
            return .orange
        default:
            return .primaryText
        }
    }

    private var shouldPulse: Bool {
        remainingSeconds > 0 && remainingSeconds < 60
    }

    private var isEnded: Bool {
        remainingSeconds == 0
    }

    var body: some View {
        HStack {
            Spacer()

            Text(timeText)
                .font(.system(size: 36, weight: .semibold, design: .monospaced))
                .foregroundColor(textColor)
                // 🔹 Micro pulse (<60s)
                .scaleEffect(pulse ? 1.03 : 1.0)
                .opacity(pulse ? 0.85 : 1.0)
                // 🔹 End animation (00:00)
                .scaleEffect(didEndAnimate ? 0.96 : 1.0)
                .opacity(didEndAnimate ? 0.0 : 1.0)
                .animation(
                    shouldPulse
                        ? .easeInOut(duration: 1.2).repeatForever(autoreverses: true)
                        : .default,
                    value: pulse
                )
                .animation(
                    .easeInOut(duration: 0.35),
                    value: didEndAnimate
                )

            Spacer()
        }
        .padding(.vertical, 18)
        .padding(.horizontal, 24)
        .background(Color.cardSurfaceElevated)
        .cornerRadius(16)
        .shadow(
            color: Color.background.opacity(0.08),
            radius: 4,
            x: 0,
            y: 2
        )
        .accessibilityLabel("Time remaining to set focus: \(timeText)")
        .onAppear {
            pulse = shouldPulse
        }
        .onChange(of: shouldPulse) { _, newValue in
            pulse = newValue
        }
        .onChange(of: remainingSeconds) { oldValue, newValue in
            // 🔹 Trigger end animation exactly once
            if oldValue == 1 && newValue == 0 {
                didEndAnimate = true
            }
        }
    }
}

// MARK: - Previews

#Preview("Normal") {
    ZStack {
        Color.background.ignoresSafeArea()
        TimerCard(remainingSeconds: 120)
            .padding()
    }
}

#Preview("Pulsing (<60s)") {
    ZStack {
        Color.background.ignoresSafeArea()
        TimerCard(remainingSeconds: 30)
            .padding()
    }
}

#Preview("Ended (00:00)") {
    ZStack {
        Color.background.ignoresSafeArea()
        TimerCard(remainingSeconds: 0)
            .padding()
    }
}
