import SwiftUI

/// Compact status line showing remaining edit time and savedAt timestamp
struct StatusLine: View {
    let remainingSeconds: Int?
    let savedAt: Date?
    
    private var statusText: String {
        if let remaining = remainingSeconds, remaining > 0 {
            return "Time left: \(formatTime(remaining))"
        }
        if let saved = savedAt {
            return "Saved: \(formatRelative(saved))"
        }
        return ""
    }
    
    var body: some View {
        if !statusText.isEmpty {
            HStack(spacing: 6) {
                Image(systemName: remainingSeconds != nil ? "clock" : "checkmark.circle.fill")
                    .font(.caption)
                    .foregroundColor(Color.secondaryText)
                
                Text(statusText)
                    .font(.caption)
                    .foregroundColor(Color.secondaryText)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel(statusText)
        }
    }
    
    // MARK: - Formatters
    
    private func formatTime(_ seconds: Int) -> String {
        let minutes = seconds / 60
        let secs = seconds % 60
        if minutes > 0 {
            return "\(minutes)m"
        }
        return "\(secs)s"
    }
    
    private func formatRelative(_ date: Date) -> String {
        let interval = Date().timeIntervalSince(date)
        
        if interval < 60 {
            return "just now"
        } else if interval < 3600 {
            let minutes = Int(interval / 60)
            return "\(minutes)m ago"
        } else if interval < 86400 {
            let hours = Int(interval / 3600)
            return "\(hours)h ago"
        } else {
            let formatter = DateFormatter()
            formatter.dateStyle = .short
            formatter.timeStyle = .short
            return formatter.string(from: date)
        }
    }
}

// MARK: - Preview

#Preview("Remaining Time") {
    ZStack {
        Color.background.ignoresSafeArea()
        
        VStack(spacing: 20) {
            StatusLine(remainingSeconds: 1200, savedAt: nil)
            StatusLine(remainingSeconds: 45, savedAt: nil)
            StatusLine(remainingSeconds: 0, savedAt: Date().addingTimeInterval(-300))
        }
        .padding()
    }
}

#Preview("Saved States") {
    ZStack {
        Color.background.ignoresSafeArea()
        
        VStack(spacing: 20) {
            StatusLine(remainingSeconds: nil, savedAt: Date().addingTimeInterval(-30))
            StatusLine(remainingSeconds: nil, savedAt: Date().addingTimeInterval(-300))
            StatusLine(remainingSeconds: nil, savedAt: Date().addingTimeInterval(-3600))
            StatusLine(remainingSeconds: nil, savedAt: Date().addingTimeInterval(-86400))
        }
        .padding()
    }
}
