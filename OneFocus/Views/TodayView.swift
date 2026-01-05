import SwiftUI

// MARK: - Mode

enum TodayMode {
    case focus
    case reflection
}

// MARK: - Today View

struct TodayView: View {

    // MARK: - Input

    let date: Date
    let focusText: String
    let reflectionText: String
    let openedAt: Date?
    let lockDuration: TimeInterval
    let isLocked: Bool

    // MARK: - Derived

    private var isEmptyDay: Bool {
        focusText.isEmpty &&
        reflectionText.isEmpty &&
        openedAt == nil
    }

    // MARK: - State

    @State private var mode: TodayMode = .focus
    @State private var draftFocus = ""
    @State private var draftReflection = ""

    @State private var showFocusPlaceholder = true
    @State private var showReflectionPlaceholder = true

    @FocusState private var isFocused: Bool

    // MARK: - Typography

    private let focusFont = Font.system(size: 34, weight: .semibold)
    private let reflectionFont = Font.system(size: 28, weight: .regular)
    private let lineSpacing: CGFloat = 6
    private let editorHeight: CGFloat = 220

    // MARK: - Gesture

    private let swipeLockThreshold: CGFloat = 90

    // MARK: - Body (Timeline driven)

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            content(now: context.date)
        }
    }

    // MARK: - Main content

    private func content(now: Date) -> some View {
        ZStack {

            backgroundColor
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.32), value: mode)

            VStack(spacing: 0) {

                // MARK: - Date + timer

                VStack(spacing: 6) {
                    Text(formattedDate(date))
                        .font(.caption.weight(.medium))
                        .foregroundColor(.secondaryText)
                        .textCase(.uppercase)
                        .tracking(0.6)

                    if mode == .focus,
                       let remaining = remainingSeconds(now: now) {
                        Text(formattedTime(remaining))
                            .font(.caption)
                            .foregroundColor(.secondaryText.opacity(0.8))
                    }
                }
                .padding(.top, 24)

                Spacer()

                // MARK: - Centered content

                ZStack {

                    if isEmptyDay {
                        emptyDayContent
                            .transition(.opacity)
                    }

                    if !isEmptyDay {

                        if mode == .focus {
                            focusContent
                                .contentShape(Rectangle())
                                .highPriorityGesture(
                                    isLocked ? nil : swipeDownToLockGesture
                                )
                        }

                        if mode == .reflection {
                            reflectionContent
                        }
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

            if !isLocked && !isEmptyDay {
                isFocused = true
            }
        }
    }

    // MARK: - Countdown

    private func remainingSeconds(now: Date) -> Int? {
        guard let openedAt else { return nil }
        let elapsed = now.timeIntervalSince(openedAt)
        let remaining = lockDuration - elapsed
        return remaining > 0 ? Int(remaining) : nil
    }

    // MARK: - Empty Day

    private var emptyDayContent: some View {
        Text("No entry for this day.")
            .font(.footnote)
            .foregroundColor(Color.secondaryText.opacity(0.6))
            .multilineTextAlignment(.center)
            .padding(.horizontal, 32)
    }

    // MARK: - Focus content

    private var focusContent: some View {
        ZStack {

            if isLocked {
                Text(draftFocus)
                    .font(focusFont)
                    .foregroundColor(.primaryText)
                    .multilineTextAlignment(.center)
                    .lineSpacing(lineSpacing)
                    .padding(.horizontal, 32)
            }

            if !isLocked {
                editor(
                    text: $draftFocus,
                    showPlaceholder: showFocusPlaceholder,
                    placeholder: "What matters most today?",
                    font: focusFont,
                    accent: .accentPurple,
                    onChange: { showFocusPlaceholder = $0.isEmpty }
                )
            }
        }
        .frame(height: editorHeight)
    }

    // MARK: - Reflection content

    private var reflectionContent: some View {
        editor(
            text: $draftReflection,
            showPlaceholder: showReflectionPlaceholder,
            placeholder: "Take a moment to reflect…",
            font: reflectionFont,
            accent: Color.accentPurple.opacity(0.7),
            onChange: { showReflectionPlaceholder = $0.isEmpty }
        )
        .frame(height: editorHeight)
    }

    // MARK: - Shared editor

    private func editor(
        text: Binding<String>,
        showPlaceholder: Bool,
        placeholder: String,
        font: Font,
        accent: Color,
        onChange: @escaping (String) -> Void
    ) -> some View {

        ZStack(alignment: .top) {

            if showPlaceholder {
                Text(placeholder)
                    .font(font)
                    .foregroundColor(.secondaryText.opacity(0.5))
                    .multilineTextAlignment(.center)
                    .lineSpacing(lineSpacing)
                    .padding(.top, 28)
                    .padding(.horizontal, 32)
                    .allowsHitTesting(false)
                    .transition(.opacity)
            }

            TextEditor(text: text)
                .font(font)
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .lineSpacing(lineSpacing)
                .scrollDisabled(true)
                .scrollContentBackground(.hidden)
                .focused($isFocused)
                .accentColor(accent)
                .padding(.top, 28)
                .padding(.horizontal, 24)
        }
        .onChange(of: text.wrappedValue) { _, newValue in
            withAnimation(.easeOut(duration: 0.18)) {
                onChange(newValue)
            }
        }
    }

    // MARK: - Swipe down to lock (focus only)

    private var swipeDownToLockGesture: some Gesture {
        DragGesture(minimumDistance: 20)
            .onEnded { value in
                guard
                    mode == .focus,
                    !isLocked,
                    value.translation.height > swipeLockThreshold
                else { return }

                lockNow()
            }
    }

    private func lockNow() {
        isFocused = false
        // Actual lock persistence happens in container later
    }

    // MARK: - Helpers

    private var backgroundColor: Color {
        mode == .focus
        ? Color.background
        : Color.background.opacity(0.96)
    }

    private func handleDoubleTap() {
        guard isLocked, !isEmptyDay else { return }

        withAnimation(.easeInOut(duration: 0.32)) {
            mode = (mode == .focus) ? .reflection : .focus
        }
    }
}
