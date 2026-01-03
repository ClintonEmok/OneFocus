import SwiftUI
import SwiftData

/// Thin container composing Variant C (Mode-Switched Floating Sheet)
/// Manages selection state and delegates persistence to TodayViewModel
struct TodayViewContainer: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = TodayViewModel()

    // MARK: - Query

    @Query(sort: \DailyEntry.date, order: .reverse)
    private var todayEntries: [DailyEntry]

    // MARK: - UI State

    @State private var selection: FocusMode = .focus
    @State private var isReflectionSheetPresented = false
    @State private var appLaunchDate = Date()

    // MARK: - Derived State

    private var todayEntry: DailyEntry? {
        todayEntries.first
    }

    /// Focus can be edited only before lock
    private var isFocusEditable: Bool {
        guard let entry = todayEntry else { return false }
        return !TodayViewModel.isLocked(entry: entry)
    }

    /// Reflection is unlocked only when focus is filled AND locked
    private var canOpenReflection: Bool {
        guard let entry = todayEntry else { return false }
        return !entry.focus.isEmpty && TodayViewModel.isLocked(entry: entry)
    }

    /// Used by PrimaryCard to visually lock the Reflection toggle
    private var isReflectionLocked: Bool {
        !canOpenReflection
    }

    private var remainingSeconds: Int? {
        guard let entry = todayEntry else { return nil }
        let remaining = TodayViewModel.remainingSeconds(entry: entry)
        return remaining > 0 ? remaining : nil
    }

    // MARK: - Body

    var body: some View {
        ZStack {
            Color.background.ignoresSafeArea()

            TimelineView(.periodic(from: .now, by: 1)) { _ in
                VStack(spacing: 12) {

                    // 🔹 Focus countdown (urgency)
                    if let remaining = remainingSeconds,
                       isFocusEditable {
                        TimerCard(remainingSeconds: remaining)
                            .padding(.horizontal)
                    }

                    // 🔹 Primary focus / reflection anchor
                    PrimaryCard(
                        entry: todayEntry,
                        mode: selection,
                        isReflectionLocked: isReflectionLocked,
                        isFocusEditable: isFocusEditable,
                        remainingSeconds: remainingSeconds,
                        onToggle: handleToggle
                    )
                    .padding(.horizontal)

                    Spacer()
                }
                .padding(.top)
                .onChange(of: isFocusEditable) { _, editable in
                    // Focus just locked → dismiss keyboard
                    if !editable {
                        dismissKeyboard()
                    }
                }
            }

            // 🔹 Reflection bottom sheet (intentional mode)
            FloatingSheet(
                isPresented: isReflectionSheetPresented,
                maxHeight: nil,
                onDismiss: {
                    withAnimation(Motion.easeInOut) {
                        isReflectionSheetPresented = false
                        selection = .focus
                    }
                }
            ) {
                if let entry = todayEntry {
                    EditorSurface(
                        text: Binding(
                            get: { entry.reflection ?? "" },
                            set: { entry.reflection = $0 }
                        ),
                        placeholder: "Write your reflection…",
                        charLimit: 2000,
                        onSave: handleReflectionSave,
                        onCancel: {
                            isReflectionSheetPresented = false
                            selection = .focus
                        }
                    )
                }
            }
        }
        .onAppear {
            ensureTodayEntryExists()
            ensureOpenedAt()
        }
    }

    // MARK: - Handlers

    private func handleToggle(_ mode: FocusMode) {
        guard mode == .reflection else {
            if isReflectionSheetPresented {
                isReflectionSheetPresented = false
            }
            selection = .focus
            return
        }

        // Reflection only allowed after focus is filled AND locked
        guard canOpenReflection else { return }

        selection = .reflection
        isReflectionSheetPresented = true
    }

    private func handleReflectionSave() {
        guard let entry = todayEntry else { return }

        entry.savedAt = Date()
        try? modelContext.save()

        UIAccessibility.post(
            notification: .announcement,
            argument: "Reflection saved"
        )
    }

    // MARK: - Entry Lifecycle

    /// Ensure a DailyEntry exists so the focus TextField can bind safely
    private func ensureTodayEntryExists() {
        guard todayEntry == nil else { return }

        let entry = DailyEntry(date: Date(), focus: "")
        entry.openedAt = appLaunchDate
        modelContext.insert(entry)
        try? modelContext.save()
    }

    private func ensureOpenedAt() {
        guard let entry = todayEntry, entry.openedAt == nil else { return }
        entry.openedAt = appLaunchDate
        try? modelContext.save()
    }

    // MARK: - Keyboard

    private func dismissKeyboard() {
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil,
            from: nil,
            for: nil
        )
    }
}

// MARK: - Previews

#Preview("Empty State") {
    TodayViewContainer()
        .modelContainer(for: DailyEntry.self, inMemory: true)
}

#Preview("With Focus (Locked)") {
    let container = try! ModelContainer(
        for: DailyEntry.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )

    let entry = DailyEntry(
        date: Date(),
        focus: "Build a calm, minimal journaling experience"
    )
    entry.openedAt = Date().addingTimeInterval(-3600)
    entry.savedAt = Date()
    container.mainContext.insert(entry)

    return TodayViewContainer()
        .modelContainer(container)
}

#Preview("With Reflection") {
    let container = try! ModelContainer(
        for: DailyEntry.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )

    let entry = DailyEntry(
        date: Date(),
        focus: "Build a calm, minimal journaling experience"
    )
    entry.reflection = "Today went really well. The animations feel smooth."
    entry.openedAt = Date().addingTimeInterval(-3600)
    entry.savedAt = Date()
    container.mainContext.insert(entry)

    return TodayViewContainer()
        .modelContainer(container)
}
