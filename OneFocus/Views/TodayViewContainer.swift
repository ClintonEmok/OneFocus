import SwiftUI
import SwiftData
import Combine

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
    @State private var isReflectionPresented = false
    @State private var appLaunchDate = Date()

    // MARK: - Derived State

    private var todayEntry: DailyEntry? {
        todayEntries.first
    }

    private var isReflectionLocked: Bool {
        guard let entry = todayEntry else { return true }
        if entry.focus.isEmpty { return true }
        return TodayViewModel.isLocked(entry: entry)
    }

    private var isFocusEditable: Bool {
        guard let entry = todayEntry else { return false }
        return !TodayViewModel.isLocked(entry: entry)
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

            VStack {
                PrimaryCard(
                    entry: todayEntry,
                    mode: selection,
                    isReflectionLocked: isReflectionLocked,
                    isFocusEditable: isFocusEditable,
                    remainingSeconds: remainingSeconds,
                    onToggle: handleToggle
                )
                .padding(.horizontal)
                .padding(.top)

                Spacer()
            }

            FloatingSheet(
                isPresented: isReflectionPresented,
                maxHeight: nil,
                onDismiss: {
                    withAnimation(Motion.easeInOut) {
                        isReflectionPresented = false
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
                            isReflectionPresented = false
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
        .onReceive(
            Timer.publish(every: 1, on: .main, in: .common).autoconnect()
        ) { _ in
            handleTimerTick()
        }
    }

    // MARK: - Handlers

    private func handleToggle(_ mode: FocusMode) {
        guard mode == .reflection else {
            if isReflectionPresented {
                isReflectionPresented = false
            }
            selection = .focus
            return
        }

        guard !isReflectionLocked else { return }

        selection = .reflection
        isReflectionPresented = true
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

    // MARK: - Timer / Lock Handling

    private func handleTimerTick() {
        guard let entry = todayEntry else { return }

        let isLocked = TodayViewModel.isLocked(entry: entry)

        // Auto-finalize focus when lock hits
        if isLocked && entry.savedAt == nil && !entry.focus.isEmpty {
            entry.savedAt = Date()
            try? modelContext.save()

            // ⬇️ Auto-dismiss keyboard exactly when lock hits
            dismissKeyboard()
        }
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

#Preview("With Focus (Editable)") {
    let container = try! ModelContainer(
        for: DailyEntry.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )

    let entry = DailyEntry(
        date: Date(),
        focus: "Build a calm, minimal journaling experience"
    )
    entry.openedAt = Date()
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
    entry.openedAt = Date()
    entry.savedAt = Date()
    container.mainContext.insert(entry)

    return TodayViewContainer()
        .modelContainer(container)
}
