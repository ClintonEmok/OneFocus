import SwiftUI

/// Mode for Focus/Reflection toggle
enum FocusMode: String, CaseIterable {
    case focus = "Focus"
    case reflection = "Reflection"
}

/// Text-based toggle with animated underline
struct HeaderToggle: View {
    let selection: FocusMode
    let isReflectionLocked: Bool
    let onSelect: (FocusMode) -> Void
    
    @Namespace private var underlineNamespace
    
    var body: some View {
        HStack(spacing: 12) {
            ForEach(FocusMode.allCases, id: \.self) { mode in
                Button {
                    handleTap(mode)
                } label: {
                    VStack(spacing: 4) {
                        Text(mode.rawValue)
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(textColor(for: mode))
                        
                        if selection == mode {
                            Rectangle()
                                .fill(underlineColor(for: mode))
                                .frame(height: 2)
                                .matchedGeometryEffect(id: "underline", in: underlineNamespace)
                        } else {
                            Rectangle()
                                .fill(Color.clear)
                                .frame(height: 2)
                        }
                    }
                }
                .buttonStyle(.plain)
                .disabled(mode == .reflection && isReflectionLocked)
                .accessibilityLabel(accessibilityLabel(for: mode))
                .accessibilityHint(accessibilityHint(for: mode))
                .accessibilityAddTraits(selection == mode ? [.isSelected] : [])
            }
        }
    }
    
    // MARK: - Helpers
    
    private func handleTap(_ mode: FocusMode) {
        guard !(mode == .reflection && isReflectionLocked) else {
            // Haptic feedback for locked state
            let impact = UIImpactFeedbackGenerator(style: .medium)
            impact.impactOccurred()
            return
        }
        
        withAnimation(Motion.easeOut) {
            onSelect(mode)
        }
    }
    
    private func textColor(for mode: FocusMode) -> Color {
        if mode == .reflection && isReflectionLocked {
            return Color.secondaryText.opacity(0.45)
        }
        return selection == mode ? Color.primaryText : Color.secondaryText
    }
    
    private func underlineColor(for mode: FocusMode) -> Color {
        if mode == .reflection && isReflectionLocked {
            return Color.secondaryText.opacity(0.45)
        }
        return Color.accentPurple
    }
    
    private func accessibilityLabel(for mode: FocusMode) -> String {
        let base = mode.rawValue
        if selection == mode {
            return "\(base), current view"
        }
        if mode == .reflection && isReflectionLocked {
            return "\(base), locked"
        }
        return base
    }
    
    private func accessibilityHint(for mode: FocusMode) -> String {
        if mode == .reflection && isReflectionLocked {
            return "Add a Focus to unlock"
        }
        return "Double tap to switch"
    }
}

// MARK: - Preview

#Preview("Unlocked") {
    ZStack {
        Color.background.ignoresSafeArea()
        
        VStack(spacing: 40) {
            HeaderToggle(
                selection: .focus,
                isReflectionLocked: false,
                onSelect: { _ in }
            )
            
            HeaderToggle(
                selection: .reflection,
                isReflectionLocked: false,
                onSelect: { _ in }
            )
        }
        .padding()
    }
}

#Preview("Locked Reflection") {
    ZStack {
        Color.background.ignoresSafeArea()
        
        HeaderToggle(
            selection: .focus,
            isReflectionLocked: true,
            onSelect: { _ in }
        )
        .padding()
    }
}
