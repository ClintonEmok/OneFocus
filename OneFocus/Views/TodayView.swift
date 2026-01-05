import SwiftUI

/// Full-screen Today view
/// Represents the present moment (editable or locked)
struct TodayView: View {

    // MARK: - Input (will later come from container)

    let date: Date
    let focusText: String
    let isLocked: Bool
    let remainingSeconds: Int?

    // MARK: - Local editing

    @State private var draftFocus: String = ""
    @FocusState private var isFocused: Bool

    // MARK: - Body

    var body: some View {
        ZStack {
            Color.background
                .ignoresSafeArea()

            VStack(spacing: 0) {

                // MARK: - Temporal context (date + timer)

                VStack(spacing: 6) {
                    Text(formattedDate(date))
                        .font(.caption.weight(.medium))
                        .foregroundColor(Color.secondaryText)
                        .textCase(.uppercase)
                        .tracking(0.6)

                    if let remainingSeconds {
                        Text(formattedTime(remainingSeconds))
                            .font(.caption)
                            .foregroundColor(Color.secondaryText.opacity(0.8))
                    }
                }
                .padding(.top, 24)

                Spacer()

                // MARK: - Focus (the heart)

                // MARK: - Focus (optically centered, caret-aligned)

                Group {
                    if isLocked {
                        Text(focusText)
                            .font(.system(size: 34, weight: .semibold))
                            .foregroundColor(Color.primaryText)
                            .multilineTextAlignment(.center)
                            .lineSpacing(6)
                            .padding(.horizontal, 32)
                    } else {
                        ZStack(alignment: .top) {

                            if draftFocus.isEmpty {
                                Text("What matters most today?")
                                    .font(.system(size: 34, weight: .semibold))
                                    .foregroundColor(Color.secondaryText.opacity(0.5))
                                    .multilineTextAlignment(.center)
                                    .lineSpacing(6)
                                    .padding(.top, 28)          // optical center
                                    .padding(.horizontal, 32)
                                    .allowsHitTesting(false)
                            }

                            TextEditor(text: $draftFocus)
                                .font(.system(size: 34, weight: .semibold)).accentColor(Color.accentPurple)
                                .foregroundColor(Color.primaryText)
                                .multilineTextAlignment(.center)
                                .lineSpacing(6)
                                .scrollDisabled(true)
                                .scrollContentBackground(.hidden)
                                .background(Color.clear)
                                .focused($isFocused)
                                .padding(.top, 28)              // SAME offset
                                .padding(.horizontal, 24)
                        }
                        .frame(height: 220)                    // 🔑 centered region
                    }
                }

                Spacer()
            }
        }
        .onAppear {
            draftFocus = focusText
            if !isLocked {
                isFocused = true
            }
        }
    }
}

// MARK: - Helpers

private func formattedDate(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.dateFormat = "EEEE · MMM d"
    return formatter.string(from: date)
}

private func formattedTime(_ seconds: Int) -> String {
    let minutes = seconds / 60
    let remaining = seconds % 60
    return String(format: "%d:%02d remaining", minutes, remaining)
}

// MARK: - Previews

#Preview("Editable") {
    TodayView(
        date: Date(),
        focusText: "",
        isLocked: false,
        remainingSeconds: 1430
    )
}

#Preview("Locked") {
    TodayView(
        date: Date(),
        focusText: "Build a calm, intentional journaling experience",
        isLocked: true,
        remainingSeconds: nil
    )
}
