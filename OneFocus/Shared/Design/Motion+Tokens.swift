import SwiftUI

/// Motion timing tokens for consistent animation across OneFocus
enum Motion {
    /// Fast micro-interactions (160ms) — underlines, highlights
    static let fast: Double = 0.16
    
    /// Medium transitions (300ms) — sheet slides, fades
    static let medium: Double = 0.30
    
    /// Elastic spring for interactive gestures
    static let elastic: Animation = .spring(response: 0.35, dampingFraction: 0.78, blendDuration: 0)
    
    /// Smooth easing for non-interactive transitions
    static let easeOut: Animation = .easeOut(duration: 0.22)
    
    /// Gentle ease-in for fades
    static let easeIn: Animation = .easeIn(duration: 0.20)
    
    /// Standard ease-in-out
    static let easeInOut: Animation = .easeInOut(duration: medium)
}
