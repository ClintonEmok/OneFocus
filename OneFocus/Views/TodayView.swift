import SwiftUI

enum TodayMode {
    case focus
    case reflection
}

struct TodayView: View {

    // MARK: - Input

    let date: Date
    let focusText: String
    let reflectionText: String
    let openedAt: Date?
    let lockDuration: TimeInterval
    let isLocked: Bool

    // MARK: - State

    @State private var mode: TodayMode = .focus
    @State private var draftFocus = ""
    @State private var draftReflection = ""
    @State private var showFocusPlaceholder = true
    @State private var showReflectionPlaceholder = true

    // Tier states
    @GestureState private var isPressing = false      // Tier 1
    @State private var isDraggingDown = false         // Tier 2

    @FocusState private var isFocused: Bool

    // MARK: - Typography

    private let textFont = Font.system(size: 34, weight: .semibold)
    private let lineSpacing: CGFloat = 6
    private let editorHeight: CGFloat = 220

    // MARK: - Gesture

    private let swipeLockThreshold: CGFloat = 90

    // MARK: - Body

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
                .overlay(
                    // Tier 1: touch down (very subtle)
                    Color.accentPurple
                        .opacity(isPressing ? 0.06 : 0)
                        .ignoresSafeArea()
                )
                .overlay(
                    // Tier 2: dragging down (stronger)
                    Color.accentPurple
                        .opacity(isDraggingDown ? 0.22 : 0)
                        .ignoresSafeArea()
                )
                .animation(.easeOut(duration: 0.25), value: isDraggingDown)
                .animation(.easeOut(duration: 0.15), value: isPressing)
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

                // Focus / Reflection
                ZStack {
                    if mode == .focus {
                        focusContent
                            .contentShape(Rectangle())
                            .highPriorityGesture(swipeGesture)
                    }

                    if mode == .reflection {
                        reflectionContent
                    }
                }
                .animation(.easeInOut(duration: 0.32), value: mode)

                Spacer()
            }
        }
        .contentShape(Rectangle())
        .onTapGesture(count: 2) { handleDoubleTap() }
        .onAppear {
            draftFocus = focusText
            draftReflection = reflectionText
            showFocusPlaceholder = focusText.isEmpty
            showReflectionPlaceholder = reflectionText.isEmpty
            if !isLocked { isFocused = true }
        }
    }

    // MARK: - Countdown

    private func remainingSeconds(now: Date) -> Int? {
        guard let openedAt else { return nil }
        let elapsed = now.timeIntervalSince(openedAt)
        let remaining = lockDuration - elapsed
        return remaining > 0 ? Int(remaining) : nil
    }

    // MARK: - Focus content

    private var focusContent: some View {
        ZStack {

            if isLocked {
                Text(draftFocus)
                    .font(textFont)
                    .multilineTextAlignment(.center)
                    .lineSpacing(lineSpacing)
            }

            if !isLocked {
                editor(
                    text: $draftFocus,
                    showPlaceholder: showFocusPlaceholder,
                    placeholder: "What matters most today?",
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
            accent: Color.accentPurple.opacity(0.7),
            onChange: { showReflectionPlaceholder = $0.isEmpty }
        )
        .frame(height: editorHeight)
    }

    // MARK: - Editor

    private func editor(
        text: Binding<String>,
        showPlaceholder: Bool,
        placeholder: String,
        accent: Color,
        onChange: @escaping (String) -> Void
    ) -> some View {
        ZStack(alignment: .top) {

            if showPlaceholder {
                Text(placeholder)
                    .font(textFont)
                    .foregroundColor(.secondaryText.opacity(0.5))
                    .multilineTextAlignment(.center)
                    .lineSpacing(lineSpacing)
                    .padding(.top, 28)
            }

            TextEditor(text: text)
                .font(textFont)
                .multilineTextAlignment(.center)
                .lineSpacing(lineSpacing)
                .scrollDisabled(true)
                .foregroundColor(.white)
                .scrollContentBackground(.hidden)
                .focused($isFocused)
                .accentColor(accent)
                .padding(.top, 28)
        }
        .onChange(of: text.wrappedValue) { _, newValue in
            withAnimation(.easeOut(duration: 0.18)) {
                onChange(newValue)
            }
        }
    }

    // MARK: - Gesture (two-tier)

    private var swipeGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .updating($isPressing) { _, state, _ in
                guard mode == .focus, !isLocked else { return }
                state = true
            }
            .onChanged { value in
                guard mode == .focus, !isLocked else { return }
                isDraggingDown = value.translation.height > 12
            }
            .onEnded { value in
                withAnimation(.easeOut(duration: 0.6)) {
                    isDraggingDown = false
                }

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
        // Actual lock handled later in container
    }

    // MARK: - Helpers

    private var backgroundColor: Color {
        mode == .focus
        ? Color.background
        : Color.background.opacity(0.96)
    }

    private func handleDoubleTap() {
        guard isLocked else { return }
        withAnimation(.easeInOut(duration: 0.32)) {
            mode = (mode == .focus) ? .reflection : .focus
        }
    }
}
