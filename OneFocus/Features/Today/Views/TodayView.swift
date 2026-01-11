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

    @Binding var focusText: String
    @Binding var reflectionText: String

    /// Presence of an entry is derived from this
    let openedAt: Date?

    /// Data-driven (savedAt != nil)
    let isLocked: Bool

    /// Semantic (today only)
    let isEditable: Bool

    // MARK: - State

    @State private var mode: TodayMode = .focus
    @State private var showFocusPlaceholder = false
    @State private var showReflectionPlaceholder = false

    @FocusState private var isFocused: Bool

    // MARK: - Typography

    private let focusFont = Font.system(size: 34, weight: .semibold)
    private let reflectionFont = Font.system(size: 28, weight: .regular)
    private let lineSpacing: CGFloat = 6
    private let editorHeight: CGFloat = 220

    // MARK: - Edit Guards (THE FIX)

    private var hasEntry: Bool {
        openedAt != nil
    }

    private var canEditFocus: Bool {
        isEditable && !isLocked && hasEntry
    }

    private var canEditReflection: Bool {
        isEditable && isLocked && hasEntry
    }

    // MARK: - Body

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            content(now: context.date)
        }
    }

    // MARK: - Main Content

    private func content(now: Date) -> some View {
        ZStack {

            backgroundColor
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.25), value: mode)

            VStack(spacing: 0) {

                // Date + timer
                VStack(spacing: 6) {
                    Text(formattedDate(date))
                        .font(.caption.weight(.medium))
                        .foregroundColor(.secondary)
                        .textCase(.uppercase)
                        .tracking(0.6)

                    if mode == .focus,
                       let openedAt,
                       canEditFocus,
                       let remaining = TodayLockPolicy.remainingSeconds(openedAt: openedAt) {

                        Text(formattedTime(remaining))
                            .font(.caption)
                            .foregroundColor(.secondary.opacity(0.7))
                    }
                }
                .padding(.top, 24)

                Spacer()

                // Center content
                ZStack {
                    if mode == .focus {
                        focusContent
                    }

                    if mode == .reflection {
                        reflectionContent
                    }
                }
                .animation(.easeInOut(duration: 0.25), value: mode)

                Spacer()
            }
        }
        .contentShape(Rectangle())
        .onTapGesture(count: 2) {
            handleDoubleTap()
        }
        .onAppear {
            showFocusPlaceholder = focusText.isEmpty
            showReflectionPlaceholder = reflectionText.isEmpty

            if canEditFocus {
                isFocused = true
            }
        }
    }

    // MARK: - Focus Content

    private var focusContent: some View {
        ZStack {

            // Read-only
            if !canEditFocus {
                Text(focusText)
                    .font(focusFont)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(lineSpacing)
                    .padding(.horizontal, 24)
            }

            // Editable
            if canEditFocus {
                editor(
                    text: $focusText,
                    placeholder: "What matters most today?",
                    showPlaceholder: showFocusPlaceholder,
                    font: focusFont,
                    accent: .purple,
                    onChange: { showFocusPlaceholder = $0.isEmpty }
                )
            }
        }
        .frame(height: editorHeight)
    }

    // MARK: - Reflection Content

    private var reflectionContent: some View {
        ZStack {

            // Read-only
            if !canEditReflection {
                Text(reflectionText)
                    .font(reflectionFont)
                    .foregroundColor(.primary.opacity(0.85))
                    .multilineTextAlignment(.center)
                    .lineSpacing(lineSpacing)
                    .padding(.horizontal, 24)
            }

            // Editable
            if canEditReflection {
                editor(
                    text: $reflectionText,
                    placeholder: "Take a moment to reflect…",
                    showPlaceholder: showReflectionPlaceholder,
                    font: reflectionFont,
                    accent: .purple.opacity(0.7),
                    onChange: { showReflectionPlaceholder = $0.isEmpty }
                )
            }
        }
        .frame(height: editorHeight)
    }

    // MARK: - Shared Editor

    private func editor(
        text: Binding<String>,
        placeholder: String,
        showPlaceholder: Bool,
        font: Font,
        accent: Color,
        onChange: @escaping (String) -> Void
    ) -> some View {

        ZStack(alignment: .top) {

            if showPlaceholder {
                Text(placeholder)
                    .font(font)
                    .foregroundColor(.secondary.opacity(0.5))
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

    // MARK: - Helpers

    private var backgroundColor: Color {
        mode == .focus
        ? Color.background
        : Color.background.opacity(0.95)
    }

    private func handleDoubleTap() {
        guard isLocked else { return }

        withAnimation(.easeInOut(duration: 0.25)) {
            mode = (mode == .focus) ? .reflection : .focus
        }
    }
}

// MARK: - Previews

#Preview("Today – Focus Editable") {
    TodayView(
        date: Date(),
        focusText: .constant(""),
        reflectionText: .constant(""),
        openedAt: Date(),
        isLocked: false,
        isEditable: true
    )
    .preferredColorScheme(.dark)
}

#Preview("Today – Focus Locked → Reflection") {
    TodayView(
        date: Date(),
        focusText: .constant("Design TimelineRootView"),
        reflectionText: .constant(""),
        openedAt: Date(),
        isLocked: true,
        isEditable: true
    )
    .preferredColorScheme(.dark)
}

#Preview("Past Day – Read Only") {
    TodayView(
        date: Calendar.current.date(byAdding: .day, value: -2, to: Date())!,
        focusText: .constant("Ship month view"),
        reflectionText: .constant("The vertical zoom felt right."),
        openedAt: nil,
        isLocked: true,
        isEditable: false
    )
    .preferredColorScheme(.dark)
}
