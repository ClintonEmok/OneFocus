import SwiftUI

/// Semantic color tokens for a soft, modern dark theme with a subtle purple hue.
/// - Design goals:
///   • Calm, premium, portfolio-grade
///   • Dark charcoal base with a purple undertone
///   • Cards float via surface contrast (no heavy shadows)
///   • Purple is an accent used sparingly
///   • No pure black (#000000) or pure white (#FFFFFF)
extension Color {
    // App-level background: dark charcoal with a subtle purple undertone.
    // Hex: #16141A — deep, not pure black; forms the ambient canvas.
    public static let background = Color(red: 0.086, green: 0.078, blue: 0.102)

    // Primary card surface: slightly lighter than background so cards read as "floating".
    // Hex: #1D1A22 — provides gentle surface contrast without harsh separation.
    public static let cardSurface = Color(red: 0.114, green: 0.102, blue: 0.133)

    // Elevated surface for buttons / emphasis: subtle elevation via tone, not shadow.
    // Hex: #25232B — used for active buttons, selected cells, or raised surfaces.
    public static let cardSurfaceElevated = Color(red: 0.145, green: 0.137, blue: 0.169)

    // Ultra-subtle border for cards to give gentle separation without hard lines.
    // Hex: #2A2630 at low opacity — small visual cue to define card edges.
    public static let cardBorder = Color(red: 0.165, green: 0.149, blue: 0.188).opacity(0.18)

    // Primary text: off-white for high readability on dark surfaces, but not pure white.
    // Hex: #E8E6EA — warm-cool neutral that reads softly in low-light contexts.
    public static let primaryText = Color(red: 0.910, green: 0.902, blue: 0.918)

    // Secondary text: muted lavender-gray for hints, dates, metadata — subtle but legible.
    // Hex: #BDB4C4 — keeps the purple atmosphere while remaining de-emphasized.
    public static let secondaryText = Color(red: 0.741, green: 0.706, blue: 0.769)

    // Accent purple: desaturated, atmospheric purple used only for cursor,
    // active toggle underline, and progress/time indicators.
    // Hex: #7E6EA8 — intentionally desaturated (not neon) to feel premium and calm.
    public static let accentPurple = Color(red: 0.494, green: 0.431, blue: 0.659)
}

// Usage examples (in your views):
// - Background: use Color.background as the app canvas.
// - Card: use Color.cardSurface with overlay(RoundedRectangle...stroke(Color.cardBorder)).
// - Elevated controls: Color.cardSurfaceElevated for pressed/active surfaces.
// - Text: foregroundColor(.primaryText) and foregroundColor(.secondaryText).
// - Accent: use Color.accentPurple only for cursor, active toggle underline, progress bars.
