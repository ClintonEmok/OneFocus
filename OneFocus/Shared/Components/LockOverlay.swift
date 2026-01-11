import SwiftUI

/// Semi-transparent overlay with lock icon and microcopy for locked states
struct LockOverlay: View {
    let message: String
    let onInfoTap: (() -> Void)?
    
    init(message: String = "Reflection is locked — add today's Focus to unlock.", onInfoTap: (() -> Void)? = nil) {
        self.message = message
        self.onInfoTap = onInfoTap
    }
    
    var body: some View {
        ZStack {
            Color.cardSurfaceElevated.opacity(0.6)
                .background(.ultraThinMaterial)
            
            VStack(spacing: 12) {
                Image(systemName: "lock.fill")
                    .font(.system(size: 28))
                    .foregroundColor(Color.secondaryText.opacity(0.7))
                
                Text(message)
                    .font(.subheadline)
                    .foregroundColor(Color.secondaryText)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                
                if let onInfoTap {
                    Button("Learn More") {
                        onInfoTap()
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundColor(Color.accentPurple)
                    .padding(.top, 4)
                }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(message)
        .accessibilityAddTraits(.isStaticText)
    }
}

// MARK: - Preview

#Preview("Default") {
    ZStack {
        Color.background.ignoresSafeArea()
        
        RoundedRectangle(cornerRadius: 24)
            .fill(Color.cardSurface)
            .frame(height: 300)
            .overlay {
                LockOverlay()
            }
            .padding()
    }
}

#Preview("Custom Message") {
    ZStack {
        Color.background.ignoresSafeArea()
        
        RoundedRectangle(cornerRadius: 18)
            .fill(Color.cardSurfaceElevated)
            .frame(height: 400)
            .overlay {
                LockOverlay(
                    message: "Complete your daily Focus first",
                    onInfoTap: { print("Info tapped") }
                )
            }
            .padding()
    }
}
