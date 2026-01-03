import SwiftUI

/// Draggable floating sheet with backdrop and interactive dismiss
struct FloatingSheet<Content: View>: View {
    let isPresented: Bool
    let maxHeight: CGFloat?
    let onDismiss: () -> Void
    @ViewBuilder let content: Content
    
    @State private var dragOffset: CGFloat = 0
    @GestureState private var isDragging = false
    
    private var effectiveMaxHeight: CGFloat {
        maxHeight ?? UIScreen.main.bounds.height * 0.78
    }
    
    private var sheetOffset: CGFloat {
        if isPresented {
            return dragOffset
        }
        return effectiveMaxHeight
    }
    
    var body: some View {
        ZStack {
            // Backdrop
            if isPresented {
                Color.black
                    .opacity(backdropOpacity)
                    .ignoresSafeArea()
                    .onTapGesture {
                        dismiss()
                    }
                    .accessibilityHidden(true)
                    .transition(.opacity)
            }
            
            // Sheet
            VStack(spacing: 0) {
                Spacer()
                
                VStack(spacing: 0) {
                    // Drag handle
                    Capsule()
                        .fill(Color.secondaryText.opacity(0.3))
                        .frame(width: 36, height: 4)
                        .padding(.top, 10)
                        .padding(.bottom, 14)
                    
                    // Content
                    content
                }
                .frame(maxWidth: .infinity)
                .frame(height: effectiveMaxHeight)
                .background(Color.cardSurfaceElevated)
                .cornerRadius(18, corners: [.topLeft, .topRight])
                .shadow(
                    color: Color.background.opacity(0.18),
                    radius: 12,
                    x: 0,
                    y: 8
                )
                .offset(y: sheetOffset)
                .gesture(
                    DragGesture()
                        .updating($isDragging) { _, state, _ in
                            state = true
                        }
                        .onChanged { value in
                            // Only allow downward drag
                            if value.translation.height > 0 {
                                dragOffset = value.translation.height
                            }
                        }
                        .onEnded { value in
                            handleDragEnd(value)
                        }
                )
            }
            .ignoresSafeArea()
        }
        .animation(Motion.easeInOut, value: isPresented)
        .animation(isDragging ? nil : Motion.elastic, value: dragOffset)
        .onChange(of: isPresented) { _, newValue in
            if newValue {
                announceOpen()
            }
            if !newValue {
                dragOffset = 0
            }
        }
    }
    
    // MARK: - Helpers
    
    private var backdropOpacity: Double {
        let maxOpacity = 0.36
        if dragOffset > 0 {
            let progress = 1 - (dragOffset / effectiveMaxHeight)
            return maxOpacity * max(0, progress)
        }
        return maxOpacity
    }
    
    private func handleDragEnd(_ value: DragGesture.Value) {
        let threshold = effectiveMaxHeight * 0.35
        let velocity = value.predictedEndLocation.y - value.location.y
        
        if dragOffset > threshold || velocity > 500 {
            dismiss()
        } else {
            withAnimation(Motion.elastic) {
                dragOffset = 0
            }
        }
    }
    
    private func dismiss() {
        withAnimation(Motion.easeInOut) {
            onDismiss()
        }
    }
    
    private func announceOpen() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            UIAccessibility.post(
                notification: .announcement,
                argument: "Reflection editor opened"
            )
        }
    }
}

// MARK: - Corner Radius Helper

extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners
    
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

// MARK: - Preview

#Preview("Sheet States") {
    struct PreviewWrapper: View {
        @State private var isPresented = false
        
        var body: some View {
            ZStack {
                Color.background.ignoresSafeArea()
                
                VStack {
                    Button("Open Sheet") {
                        isPresented = true
                    }
                    .buttonStyle(.borderedProminent)
                }
                
                FloatingSheet(
                    isPresented: isPresented,
                    maxHeight: nil,
                    onDismiss: { isPresented = false }
                ) {
                    VStack(spacing: 20) {
                        Text("Reflection Editor")
                            .font(.title2.weight(.bold))
                            .foregroundColor(Color.primaryText)
                        
                        Text("This is where your reflection content goes. Drag down to dismiss.")
                            .font(.body)
                            .foregroundColor(Color.secondaryText)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        
                        Spacer()
                    }
                    .padding()
                }
            }
        }
    }
    
    return PreviewWrapper()
}
