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
    
    private var isApproachingLimit: Bool {
        guard let limit = charLimit else { return false }
        return localDraft.count >= Int(Double(limit) * 0.85)
    }
    
    private var charCountText: String? {
        guard let limit = charLimit, isApproachingLimit else { return nil }
        return "\(localDraft.count) / \(limit)"
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Editor area
            ZStack(alignment: .topLeading) {
                if localDraft.isEmpty {
                    Text(placeholder)
                        .font(.body)
                        .foregroundColor(Color.secondaryText.opacity(0.5))
                        .padding(.horizontal, 4)
                        .padding(.vertical, 8)
                        .allowsHitTesting(false)
                }
                
                TextEditor(text: $localDraft)
                    .font(.body)
                    .foregroundColor(Color.primaryText)
                    .scrollContentBackground(.hidden)
                    .background(Color.clear)
                    .focused($isFocused)
                    .onChange(of: localDraft) { _, newValue in
                        handleTextChange(newValue)
                    }
                    .accessibilityLabel("Reflection editor")
                    .accessibilityHint("Enter your daily reflection")
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .frame(maxHeight: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(Color.cardBorder, lineWidth: 1)
            )
            
            // Footer
            HStack {
                if let charCount = charCountText {
                    Text(charCount)
                        .font(.caption)
                        .foregroundColor(Color.secondaryText)
                        .accessibilityLabel("Character count: \(charCount)")
                }
                
                Spacer()
                
                Button("Done") {
                    commitAndSave()
                }
                .font(.subheadline.weight(.semibold))
                .foregroundColor(Color.accentPurple)
                .accessibilityLabel("Save and close")
            }
            .padding(.top, 16)
        }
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
        // Enforce char limit
        if let limit = charLimit, newValue.count > limit {
            localDraft = String(newValue.prefix(limit))
            return
        }
        
        // Cancel previous debounce task
        debounceTask?.cancel()
        
        // Schedule new autosave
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

// MARK: - Preview

#Preview("Empty") {
    struct PreviewWrapper: View {
        @State private var text = ""
        
        var body: some View {
            ZStack {
                Color.background.ignoresSafeArea()
                
                EditorSurface(
                    text: $text,
                    onSave: { print("Saved: \(text)") },
                    onCancel: { print("Cancelled") }
                )
                .padding()
            }
        }
    }
    
    return PreviewWrapper()
}

#Preview("With Content") {
    struct PreviewWrapper: View {
        @State private var text = "Today I focused on building a calm, intentional journaling experience. The dark theme with subtle purple accents feels just right."
        
        var body: some View {
            ZStack {
                Color.background.ignoresSafeArea()
                
                EditorSurface(
                    text: $text,
                    onSave: { print("Saved: \(text)") },
                    onCancel: { print("Cancelled") }
                )
                .padding()
            }
        }
    }
    
    return PreviewWrapper()
}

#Preview("Near Limit") {
    struct PreviewWrapper: View {
        @State private var text = String(repeating: "Test ", count: 350)
        
        var body: some View {
            ZStack {
                Color.background.ignoresSafeArea()
                
                EditorSurface(
                    text: $text,
                    charLimit: 2000,
                    onSave: { print("Saved: \(text.count) chars") },
                    onCancel: { print("Cancelled") }
                )
                .padding()
            }
        }
    }
    
    return PreviewWrapper()
}
