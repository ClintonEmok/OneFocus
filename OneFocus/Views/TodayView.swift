import SwiftUI

/// Represents the two depths of Today
enum TodayMode {
    case focus
    case reflection
}

/// Full-screen Today view
/// Focus and Reflection share the same spatial layout
struct TodayView: View {

    // MARK: - Input (from container later)

    let date: Date
    let focusText: String
    let reflectionText: String
    let isLocked: Bool
    let remainingSeconds: Int?

    // MARK: - Mode

    @State private var mode: TodayMode = .focus

    // MARK: - Local editing state

    @State private var draftFocus: String = ""
    @State private var draftReflection: String = ""

    @State private var showFocusPlaceholder = true
    @State private var showReflectionPlaceholder = true

    @FocusState private var isFocused: Bool

    // MARK: - Body

    var body: some View {
        ZStack {

            // MARK: - Background (depth crossfade)

            backgroundColor
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.32), value: mode)

            VStack(spacing: 0) {

                // MARK: - Temporal context

                VStack(spacing: 6) {
                    Text(formattedDate(date))
                        .font(.caption.weight(.medium))
                        .foregroundColor(.secondaryText)
                        .textCase(.uppercase)
                        .tracking(0.6)

                    if mode == .focus, let remainingSeconds {
                        Text(formattedTime(remainingSeconds))
                            .font(.caption)
                            .foregroundColor(.secondaryText.opacity(0.8))
                            .transition(.opacity)
                    }
                }
                .padding(.top, 24)

                Spacer()

                // MARK: - Centered content (Focus / Reflection)

                ZStack {

                    // FOCUS MODE
                    if mode == .focus {
                        focusContent
                            .transition(.opacity)
                    }

                    // REFLECTION MODE
                    if mode == .reflection {
                        reflectionContent
                            .transition(.opacity)
                    }
                }
                .animation(.easeInOut(duration: 0.32), value: mode)

                Spacer()
            }
        }
        .contentShape(Rectangle())
        .onTapGesture(count: 2) {
            handleDoubleTap()
        }
        .onAppear {
            draftFocus = focusText
            draftReflection = reflectionText
            showFocusPlaceholder = focusText.isEmpty
            showReflectionPlaceholder = reflectionText.isEmpty

            if !isLocked {
                isFocused = true
            }
        }
    }

    // MARK: - Focus content

    private var focusContent: some View {
        ZStack {

            // Locked focus
            if isLocked {
                Text(draftFocus)
                    .font(.system(size: 34, weight: .semibold))
                    .foregroundColor(.primaryText)
                    .multilineTextAlignment(.center)
                    .lineSpacing(6)
                    .padding(.horizontal, 32)
            }

            // Editable focus
            if !isLocked {
                ZStack(alignment: .top) {

                    if showFocusPlaceholder {
                        Text("What matters most today?")
                            .font(.system(size: 34, weight: .semibold))
                            .foregroundColor(.secondaryText.opacity(0.5))
                            .multilineTextAlignment(.center)
                            .lineSpacing(6)
                            .padding(.top, 28)
                            .padding(.horizontal, 32)
                            .allowsHitTesting(false)
                            .transition(
                                .opacity.combined(with: .move(edge: .top))
                            )
                    }

                    TextEditor(text: $draftFocus)
                        .font(.system(size: 34, weight: .semibold))
                        .foregroundColor(.primaryText)
                        .multilineTextAlignment(.center)
                        .lineSpacing(6)
                        .scrollDisabled(true)
                        .scrollContentBackground(.hidden)
                        .background(Color.clear)
                        .focused($isFocused)
                        .accentColor(.accentPurple)
                        .padding(.top, 28)
                        .padding(.horizontal, 24)
                }
                .frame(height: 220)
                .onChange(of: draftFocus) { _, newValue in
                    withAnimation(.easeOut(duration: 0.18)) {
                        showFocusPlaceholder = newValue.isEmpty
                    }
                }
            }
        }
    }

    // MARK: - Reflection content

    private var reflectionContent: some View {
        ZStack(alignment: .top) {

            if showReflectionPlaceholder {
                Text("Take a moment to reflect…")
                    .font(.system(size: 28, weight: .regular))
                    .foregroundColor(.secondaryText.opacity(0.45))
                    .multilineTextAlignment(.center)
                    .lineSpacing(6)
                    .padding(.top, 28)
                    .padding(.horizontal, 32)
                    .allowsHitTesting(false)
                    .transition(
                        .opacity.combined(with: .move(edge: .top))
                    )
            }

            TextEditor(text: $draftReflection)
                .font(.system(size: 28, weight: .regular))
                .foregroundColor(.primaryText.opacity(0.9))
                .multilineTextAlignment(.center)
                .lineSpacing(6)
                .scrollContentBackground(.hidden)
                .background(Color.clear)
                .focused($isFocused)
                .accentColor(Color.accentPurple.opacity(0.7))
                .padding(.top, 28)
                .padding(.horizontal, 24)
        }
        .frame(height: 260)
        .onChange(of: draftReflection) { _, newValue in
            withAnimation(.easeOut(duration: 0.24)) {
                showReflectionPlaceholder = newValue.isEmpty
            }
        }
    }

    // MARK: - Helpers

    private var backgroundColor: Color {
        switch mode {
        case .focus:
            return Color.background
        case .reflection:
            return Color.background.opacity(0.96) // softer tone
        }
    }

    private func handleDoubleTap() {
        guard isLocked else { return }

        withAnimation(.easeInOut(duration: 0.32)) {
            mode = (mode == .focus) ? .reflection : .focus
        }
    }
}

#Preview("Focus – Editable") {
    TodayView(
        date: Date(),
        focusText: "",
        reflectionText: "",
        isLocked: false,
        remainingSeconds: 1200
    )
}

#Preview("Focus – Locked") {
    TodayView(
        date: Date(),
        focusText: "Build a calm, intentional journaling experience",
        reflectionText: "",
        isLocked: true,
        remainingSeconds: nil
    )
}

#Preview("Reflection") {
    TodayView(
        date: Date(),
        focusText: "Build a calm, intentional journaling experience",
        reflectionText: "",
        isLocked: true,
        remainingSeconds: nil
    )
    .onAppear {
        // Force reflection for preview
    }
}
