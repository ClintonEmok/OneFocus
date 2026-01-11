import SwiftUI

/// Contained multi-line text editor with autosave debounce
struct EditorSurface: View {
    @Binding var text: String
    let placeholder: String
    let charLimit: Int?
    let onSave: () -> Void
    let onCancel: () -> Void

    @State private var localDraft: String
    @State private var debounceTask: Task<Void, Never>?
    @FocusState private var isFocused: Bool

    init(
        text: Binding<String>,
        placeholder: String = "Write your reflection…",
        charLimit: Int? = 2000,
        onSave: @escaping () -> Void,
        onCancel: @escaping () -> Void
    ) {
        self._text = text
        self.placeholder = placeholder
        self.charLimit = charLimit
        self.onSave = onSave
        self.onCancel = onCancel
        self._localDraft = State(initialValue: text.wrappedValue)
    }

    // MARK: - Derived

    private var isApproachingLimit: Bool {
        guard let limit = charLimit else { return false }
        return localDraft.count >= Int(Double(limit) * 0.85)
    }

    private var charCountText: String? {
        guard let limit = charLimit, isApproachingLimit else { return nil }
        return "\(localDraft.count) / \(limit)"
    }

    // MARK: - Body

    var body: some View {
        VStack(spacing: 16) {

            // Editor container fills available space
            ZStack(alignment: .topLeading) {
                if localDraft.isEmpty {
                    Text(placeholder)
                        .font(.body)
                        .foregroundColor(Color.secondaryText.opacity(0.5))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .allowsHitTesting(false)
                }

                TextEditor(text: $localDraft)
                    .font(.body)
                    .foregroundColor(Color.primaryText)
                    .scrollContentBackground(.hidden)
                    .focused($isFocused)
                    .padding(10)
                    .onChange(of: localDraft) { _, newValue in
                        handleTextChange(newValue)
                    }
                    .accessibilityLabel("Reflection editor")
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity) // 🔹 key line
            .background(Color.cardSurface)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(
                        isFocused ? Color.accentPurple : Color.cardBorder,
                        lineWidth: 1
                    )
            )
            .cornerRadius(14)

            // Footer (non-expanding)
            HStack {
                if let charCount = charCountText {
                    Text(charCount)
                        .font(.caption)
                        .foregroundColor(Color.secondaryText)
                        .accessibilityLabel("Character count: \(charCount)")
                }

                Spacer()
            }
        }
        .frame(maxHeight: .infinity) // 🔹 allow whole surface to stretch
        .padding(.horizontal, 18)
        .padding(.bottom, 18)
        .onAppear {
            isFocused = true
        }
        .onDisappear {
            commitAndSave()
        }
    }

    // MARK: - Helpers

    private func handleTextChange(_ newValue: String) {
        if let limit = charLimit, newValue.count > limit {
            localDraft = String(newValue.prefix(limit))
            return
        }

        debounceTask?.cancel()

        debounceTask = Task {
            try? await Task.sleep(for: .milliseconds(800))
            guard !Task.isCancelled else { return }

            await MainActor.run {
                text = localDraft
                onSave()
            }
        }
    }

    private func commitAndSave() {
        debounceTask?.cancel()
        text = localDraft
        onSave()
    }
}
