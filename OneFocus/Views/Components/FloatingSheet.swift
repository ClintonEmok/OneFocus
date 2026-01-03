import SwiftUI

/// Draggable bottom sheet used for Reflection
/// Safe-area aware, calm, and intentional
struct FloatingSheet<Content: View>: View {
    let isPresented: Bool
    let maxHeight: CGFloat?
    let onDismiss: () -> Void
    @ViewBuilder let content: Content

    // MARK: - Gesture State

    @State private var dragOffset: CGFloat = 0
    @GestureState private var isDragging = false

    // MARK: - Layout

    private let defaultMaxHeightRatio: CGFloat = 0.78

    var body: some View {
        GeometryReader { geo in
            let bottomInset = geo.safeAreaInsets.bottom
            let screenHeight = geo.size.height

            let effectiveMaxHeight =
                maxHeight ?? (screenHeight * defaultMaxHeightRatio)

            let sheetHeight = effectiveMaxHeight + bottomInset
            let sheetYOffset = isPresented ? dragOffset : sheetHeight

            ZStack {
                backdrop(maxHeight: effectiveMaxHeight)

                sheet(
                    height: effectiveMaxHeight,
                    bottomInset: bottomInset,
                    yOffset: sheetYOffset
                )
            }
            .ignoresSafeArea()
            .animation(Motion.easeInOut, value: isPresented)
            .animation(isDragging ? nil : Motion.elastic, value: dragOffset)
            .onChange(of: isPresented) { _, newValue in
                if newValue {
                    announceOpen()
                } else {
                    dragOffset = 0
                }
            }
        }
    }

    // MARK: - Backdrop

    private func backdrop(maxHeight: CGFloat) -> some View {
        Group {
            if isPresented {
                Color.black
                    .opacity(backdropOpacity(maxHeight: maxHeight))
                    .ignoresSafeArea()
                    .onTapGesture { dismiss() }
                    .transition(.opacity)
                    .accessibilityHidden(true)
            }
        }
    }

    // MARK: - Sheet

    private func sheet(
        height: CGFloat,
        bottomInset: CGFloat,
        yOffset: CGFloat
    ) -> some View {
        VStack {
            Spacer()

            VStack(spacing: 0) {
                dragHandle

                // 🔹 CONTENT FILLS AVAILABLE SPACE
                content
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.horizontal)
                    .padding(.top, 12)

                Divider()
                    .background(Color.cardBorder)

                saveAction(bottomInset: bottomInset)
            }
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .background(Color.cardSurfaceElevated)
            .cornerRadius(20, corners: [.topLeft, .topRight])
            .shadow(
                color: Color.background.opacity(0.16),
                radius: 10,
                x: 0,
                y: 6
            )
            .offset(y: yOffset)
            .gesture(dragGesture(maxHeight: height))
        }
    }

    // MARK: - Drag Handle

    private var dragHandle: some View {
        Capsule()
            .fill(Color.secondaryText.opacity(0.25))
            .frame(width: 36, height: 4)
            .padding(.top, 12)
            .padding(.bottom, 16)
            .accessibilityHidden(true)
    }

    // MARK: - Save Action

    private func saveAction(bottomInset: CGFloat) -> some View {
        Button {
            dismiss()
        } label: {
            Text("Save reflection")
                .font(.headline.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.accentPurple)
                .foregroundColor(.white)
                .cornerRadius(14)
        }
        .padding(.horizontal)
        .padding(.top, 12)
        .padding(.bottom, bottomInset > 0 ? bottomInset : 16)
        .accessibilityLabel("Save reflection")
    }

    // MARK: - Gesture

    private func dragGesture(maxHeight: CGFloat) -> some Gesture {
        DragGesture()
            .updating($isDragging) { _, state, _ in
                state = true
            }
            .onChanged { value in
                if value.translation.height > 0 {
                    dragOffset = value.translation.height
                }
            }
            .onEnded { value in
                handleDragEnd(value, maxHeight: maxHeight)
            }
    }

    // MARK: - Logic

    private func backdropOpacity(maxHeight: CGFloat) -> Double {
        let maxOpacity: Double = 0.36
        guard dragOffset > 0 else { return maxOpacity }

        let progress = 1 - (dragOffset / maxHeight)
        return maxOpacity * max(0, progress)
    }

    private func handleDragEnd(
        _ value: DragGesture.Value,
        maxHeight: CGFloat
    ) {
        let dismissalThreshold = maxHeight * 0.33
        let velocity = value.predictedEndLocation.y - value.location.y

        if dragOffset > dismissalThreshold || velocity > 600 {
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
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            UIAccessibility.post(
                notification: .announcement,
                argument: "Reflection editor opened"
            )
        }
    }
}

// MARK: - Rounded Corner Helper

extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat
    var corners: UIRectCorner

    func path(in rect: CGRect) -> Path {
        Path(
            UIBezierPath(
                roundedRect: rect,
                byRoundingCorners: corners,
                cornerRadii: CGSize(width: radius, height: radius)
            ).cgPath
        )
    }
}
