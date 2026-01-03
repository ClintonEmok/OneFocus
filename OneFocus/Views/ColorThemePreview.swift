import SwiftUI

/// Lightweight preview view to inspect the `Color+Theme.swift` tokens in context.
/// Drop this file into your project and open the canvas or run the SwiftUI preview.
struct ColorThemePreview: View {
    var body: some View {
        ZStack {
            Color.background
                .edgesIgnoringSafeArea(.all)

            ScrollView {
                VStack(spacing: 24) {
                    header
                    swatches
                    cardExamples
                    accentDemo
                }
                .padding(20)
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("OneFocus — Theme Preview")
                .font(.title2)
                .bold()
                .foregroundColor(.primaryText)

            Text("Soft, modern dark with atmospheric purple accents")
                .font(.subheadline)
                .foregroundColor(.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var swatches: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                swatch(color: .background, name: "background", hex: "#16141A")
                swatch(color: .cardSurface, name: "cardSurface", hex: "#1D1A22")
                swatch(color: .cardSurfaceElevated, name: "cardSurfaceElevated", hex: "#25232B")
            }

            HStack(spacing: 12) {
                swatch(color: .cardBorder, name: "cardBorder", hex: "#2A2630 @18%")
                swatch(color: .primaryText, name: "primaryText", hex: "#E8E6EA")
                swatch(color: .secondaryText, name: "secondaryText", hex: "#BDB4C4")
            }

            HStack(spacing: 12) {
                swatch(color: .accentPurple, name: "accentPurple", hex: "#7E6EA8")
                Spacer()
            }
        }
    }

    private func swatch(color: Color, name: String, hex: String) -> some View {
        VStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 8)
                .fill(color)
                .frame(width: 90, height: 60)
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.cardBorder, lineWidth: 1))

            Text(name)
                .font(.caption)
                .foregroundColor(.secondaryText)

            Text(hex)
                .font(.caption2)
                .foregroundColor(.secondaryText)
        }
    }

    private var cardExamples: some View {
        VStack(spacing: 12) {
            // Card surface example
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.cardSurface)
                .overlay(
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Card Title")
                            .font(.headline)
                            .foregroundColor(.primaryText)
                        Text("Subtitle, metadata, or short excerpt goes here")
                            .font(.subheadline)
                            .foregroundColor(.secondaryText)
                    }
                    .padding()
                    , alignment: .leading
                )
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.cardBorder, lineWidth: 1))
                .frame(height: 110)

            // Elevated button simulation
            Button(action: {}) {
                Text("Primary Action")
                    .foregroundColor(.primaryText)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.cardSurfaceElevated)
                    .cornerRadius(10)
            }
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.cardBorder, lineWidth: 1))
        }
    }

    private var accentDemo: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Accent Uses")
                    .font(.headline)
                    .foregroundColor(.primaryText)

                Text("Reserved for cursor, active toggle underline, and progress/time indicators")
                    .font(.caption)
                    .foregroundColor(.secondaryText)
            }

            // Cursor mock
            HStack(spacing: 12) {
                TextField("Type here...", text: .constant("Caret preview"))
                    .textFieldStyle(.plain)
                    .padding(10)
                    .background(Color.cardSurface)
                    .cornerRadius(8)
                    .foregroundColor(.primaryText)

                // Simple caret mock
                Rectangle()
                    .fill(Color.accentPurple)
                    .frame(width: 2, height: 22)
            }

            // Progress/time indicator
            VStack(alignment: .leading) {
                Text("Progress — 68%")
                    .font(.caption)
                    .foregroundColor(.secondaryText)

                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.cardSurfaceElevated)
                        .frame(height: 10)
                    Capsule()
                        .fill(Color.accentPurple)
                        .frame(width: 160, height: 10)
                        .accessibilityLabel("Progress 68 percent")
                }
                .frame(maxWidth: .infinity)
            }

            // Toggle active underline mock
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 20) {
                    Text("Overview")
                        .foregroundColor(.primaryText)
                    Text("Focus")
                        .foregroundColor(.secondaryText)
                }

                // Active underline under "Overview"
                HStack {
                    Rectangle()
                        .fill(Color.accentPurple)
                        .frame(width: 70, height: 3)
                        .cornerRadius(2)
                    Spacer()
                }
            }
        }
        .padding()
        .background(Color.cardSurface)
        .cornerRadius(12)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.cardBorder, lineWidth: 1))
    }
}

struct ColorThemePreview_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            ColorThemePreview()
                .previewDevice("iPhone 14")
                .previewDisplayName("Light Preview Canvas")
        }
    }
}
