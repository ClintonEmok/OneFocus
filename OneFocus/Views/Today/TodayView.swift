import SwiftUI
import UIKit

enum TodayMode {
    case focus
    case reflection
}

struct TodayView: View {

    // MARK: - Input (Bindings)

    let date: Date
    @Binding var focusText: String
    @Binding var reflectionText: String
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
    @State private var showFocusPlaceholder = true
    @State private var showReflectionPlaceholder = true

    @State private var focusOpacity: CGFloat = 1.0
    @State private var hasHandledLock = false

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
        .onChange(of: isLocked) { _, locked in
            handleLockChange(locked)
        }
    }

    // MARK: - Main content

    private func content(now: Date) -> some View {
        ZStack {

            backgroundColor
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.32), value: mode)

            VStack(spacing: 0) {

                // Date + timer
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

                // Centered content
                ZStack {

                    if isEmptyDay {
                        emptyDayContent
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
        .onTapGesture(count: 2) { handleDoubleTap() }
        .onAppear {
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
                Text(focusText)
                    .font(focusFont)
                    .foregroundColor(.primaryText)
                    .opacity(focusOpacity)
                    .multilineTextAlignment(.center)
                    .lineSpacing(lineSpacing)
//                    .padding(.top, -30)
                    .padding(.bottom, 48)
                    .padding(.horizontal, 24)
            }

            if !isLocked {
                editor(
                    text: $focusText,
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
            text: $reflectionText,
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

    // MARK: - Swipe down to lock

    private var swipeDownToLockGesture: some Gesture {
        DragGesture(minimumDistance: 20)
            .onEnded { value in
                guard value.translation.height > swipeLockThreshold else { return }
                isFocused = false
            }
    }

    // MARK: - Lock handling (NEW)

    private func handleLockChange(_ locked: Bool) {
        guard locked, !hasHandledLock else { return }
        hasHandledLock = true

        // Haptic
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()

        // UI settle
        withAnimation(.easeOut(duration: 0.25)) {
            focusOpacity = 0.85
        }

        // End editing
        isFocused = false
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

#Preview("Focus – Editable") {
    TodayViewEditablePreview()
        .preferredColorScheme(.dark)
}

private struct TodayViewEditablePreview: View {
    @State private var focus = ""
    @State private var reflection = ""

    var body: some View {
        TodayView(
            date: Date(),
            focusText: $focus,
            reflectionText: $reflection,
            openedAt: Date(),
            lockDuration: 30 * 60,
            isLocked: false
        )
    }
}

#Preview("Lock Aftermath") {
    TodayViewLockAftermathPreview()
        .preferredColorScheme(.dark)
}

private struct TodayViewLockAftermathPreview: View {
    @State private var focus = "Finish the TodayView lock aftermath UX"
    @State private var reflection = ""
    @State private var locked = false

    var body: some View {
        TodayView(
            date: Date(),
            focusText: $focus,
            reflectionText: $reflection,
            openedAt: Date().addingTimeInterval(-25 * 60),
            lockDuration: 30 * 60,
            isLocked: locked
        )
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                withAnimation {
                    locked = true
                }
            }
        }
    }
}
#Preview("Focus – Locked") {
    TodayViewLockedPreview()
        .preferredColorScheme(.dark)
}

private struct TodayViewLockedPreview: View {
    @State private var focus = "Build a calm, intentional journaling experience"
    @State private var reflection = ""

    var body: some View {
        TodayView(
            date: Date(),
            focusText: $focus,
            reflectionText: $reflection,
            openedAt: Date().addingTimeInterval(-2 * 60 * 60),
            lockDuration: 30 * 60,
            isLocked: true
        )
    }
}
#Preview("Reflection") {
    TodayViewReflectionPreview()
        .preferredColorScheme(.dark)
}

private struct TodayViewReflectionPreview: View {
    @State private var focus = "Ship the lock aftermath redesign"
    @State private var reflection = "The haptic + UI settle feels much more natural."

    var body: some View {
        TodayView(
            date: Date(),
            focusText: $focus,
            reflectionText: $reflection,
            openedAt: Date().addingTimeInterval(-3 * 60 * 60),
            lockDuration: 30 * 60,
            isLocked: true
        )
    }
}

#Preview("Empty Day") {
    TodayViewEmptyDayPreview()
        .preferredColorScheme(.dark)
}

private struct TodayViewEmptyDayPreview: View {
    @State private var focus = ""
    @State private var reflection = ""

    var body: some View {
        TodayView(
            date: Calendar.current.date(byAdding: .day, value: -4, to: Date())!,
            focusText: $focus,
            reflectionText: $reflection,
            openedAt: nil,
            lockDuration: 30 * 60,
            isLocked: false
        )
    }
}
