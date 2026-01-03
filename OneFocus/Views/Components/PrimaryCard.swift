import SwiftUI
import SwiftData

/// Primary card showing daily entry summary with toggle header
struct PrimaryCard: View {
    let entry: DailyEntry?
    let mode: FocusMode
    let isReflectionLocked: Bool
    let isFocusEditable: Bool
    let remainingSeconds: Int?
    let onToggle: (FocusMode) -> Void

    @FocusState private var isFocusFieldFocused: Bool

    private var dateText: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d"
        return formatter.string(from: entry?.date ?? Date())
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            // Date header
            Text(dateText)
                .font(.caption.weight(.semibold))
                .foregroundColor(Color.secondaryText)
                .textCase(.uppercase)
                .tracking(0.5)

            // Toggle
            HeaderToggle(
                selection: mode,
                isReflectionLocked: isReflectionLocked,
                onSelect: onToggle
            )

            Divider()
                .background(Color.cardBorder)
                .padding(.vertical, 4)

            // Content area
            if mode == .focus {
                focusContent
            } else {
                reflectionContent
            }

            // Status line
            if let remaining = remainingSeconds, remaining > 0 {
                StatusLine(
                    remainingSeconds: remaining,
                    savedAt: entry?.savedAt
                )
                .padding(.top, 8)
            } else if let savedAt = entry?.savedAt {
                StatusLine(
                    remainingSeconds: nil,
                    savedAt: savedAt
                )
                .padding(.top, 8)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.cardSurface)
        .cornerRadius(24)
        .shadow(
            color: Color.background.opacity(0.12),
            radius: 6,
            x: 0,
            y: 4
        )
    }

    // MARK: - Focus Content

    @ViewBuilder
    private var focusContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Your focus for today")
                .font(.subheadline.weight(.medium))
                .foregroundColor(Color.secondaryText)

            if isFocusEditable {
                TextField(
                    "What matters most today?",
                    text: Binding(
                        get: { entry?.focus ?? "" },
                        set: { newValue in
                            entry?.focus = newValue
                        }
                    ),
                    axis: .vertical
                )
                .font(.title2.weight(.bold))
                .foregroundColor(Color.primaryText)
                .lineLimit(3...6)
                .textFieldStyle(.plain)
                .focused($isFocusFieldFocused)
                .onAppear {
                    if (entry?.focus ?? "").isEmpty {
                        DispatchQueue.main.async {
                            isFocusFieldFocused = true
                        }
                    }
                }
                .accessibilityLabel("Today's focus")
            } else {
                Text(entry?.focus ?? "")
                    .font(.title2.weight(.bold))
                    .foregroundColor(Color.primaryText)
                    .lineLimit(3)
                    .accessibilityLabel("Today's focus (locked)")
            }
        }
    }

    // MARK: - Reflection Content

    @ViewBuilder
    private var reflectionContent: some View {
        if let reflection = entry?.reflection, !reflection.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Text("Your reflection")
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(Color.secondaryText)

                Text(reflection)
                    .font(.body)
                    .foregroundColor(Color.primaryText)
                    .lineLimit(4)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Your reflection: \(reflection)")
        } else {
            Text("No reflection yet")
                .font(.subheadline)
                .foregroundColor(Color.secondaryText)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 20)
                .accessibilityLabel("No reflection yet")
        }
    }
}

// MARK: - Previews

#Preview("Focus – Editable / Empty") {
    ZStack {
        Color.background.ignoresSafeArea()

        PrimaryCard(
            entry: {
                let entry = DailyEntry(date: Date(), focus: "")
                entry.openedAt = Date()
                return entry
            }(),
            mode: .focus,
            isReflectionLocked: false,
            isFocusEditable: true,
            remainingSeconds: 1800,
            onToggle: { _ in }
        )
        .padding()
    }
    .modelContainer(for: DailyEntry.self, inMemory: true)
}

#Preview("Focus – Editable / Filled") {
    ZStack {
        Color.background.ignoresSafeArea()

        PrimaryCard(
            entry: {
                let entry = DailyEntry(
                    date: Date(),
                    focus: "Build a calm, minimal journaling experience with portfolio-grade design"
                )
                entry.openedAt = Date()
                return entry
            }(),
            mode: .focus,
            isReflectionLocked: false,
            isFocusEditable: true,
            remainingSeconds: 1200,
            onToggle: { _ in }
        )
        .padding()
    }
    .modelContainer(for: DailyEntry.self, inMemory: true)
}

#Preview("Focus – Locked / Filled") {
    ZStack {
        Color.background.ignoresSafeArea()

        PrimaryCard(
            entry: {
                let entry = DailyEntry(
                    date: Date(),
                    focus: "This focus is locked"
                )
                entry.savedAt = Date().addingTimeInterval(-3600)
                return entry
            }(),
            mode: .focus,
            isReflectionLocked: true,
            isFocusEditable: false,
            remainingSeconds: nil,
            onToggle: { _ in }
        )
        .padding()
    }
    .modelContainer(for: DailyEntry.self, inMemory: true)
}

#Preview("Focus – Locked / Empty") {
    ZStack {
        Color.background.ignoresSafeArea()

        PrimaryCard(
            entry: {
                let entry = DailyEntry(date: Date(), focus: "")
                entry.savedAt = Date().addingTimeInterval(-3600)
                return entry
            }(),
            mode: .focus,
            isReflectionLocked: true,
            isFocusEditable: false,
            remainingSeconds: nil,
            onToggle: { _ in }
        )
        .padding()
    }
    .modelContainer(for: DailyEntry.self, inMemory: true)
}

#Preview("Reflection – Filled") {
    ZStack {
        Color.background.ignoresSafeArea()

        PrimaryCard(
            entry: {
                let entry = DailyEntry(
                    date: Date(),
                    focus: "Daily focus"
                )
                entry.reflection = "Today went well. The flow feels calm and intentional."
                entry.savedAt = Date().addingTimeInterval(-300)
                return entry
            }(),
            mode: .reflection,
            isReflectionLocked: false,
            isFocusEditable: false,
            remainingSeconds: nil,
            onToggle: { _ in }
        )
        .padding()
    }
    .modelContainer(for: DailyEntry.self, inMemory: true)
}
