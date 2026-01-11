//
//  DayRowView.swift
//  OneFocus
//
//  Created by Clinton Emok on 10/01/2026.
//
import SwiftUI

/// A single day row used in WeekView
/// Read-only, glanceable, calm
struct DayRowView: View {

    // MARK: - Input

    let date: Date
    let focusText: String
    let isToday: Bool
    let isEmpty: Bool
    let isLocked: Bool

    // MARK: - Typography

    private let dateFont = Font.caption.weight(.medium)
    private let focusFont = Font.system(size: 18, weight: .semibold)

    // MARK: - Body

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {

            // Date label
            Text(formattedDayLabel(date))
                .font(dateFont)
                .foregroundColor(
                    isToday
                    ? Color.secondaryText
                    : Color.secondaryText.opacity(0.7)
                )
                .textCase(.uppercase)
                .tracking(0.6)

            // Focus preview
            if isEmpty {
                Text("No entry")
                    .font(focusFont)
                    .foregroundColor(Color.secondaryText.opacity(0.45))
            } else {
                Text(focusText)
                    .font(focusFont)
                    .foregroundColor(
                        isLocked
                        ? Color.primaryText.opacity(0.95)
                        : Color.primaryText.opacity(0.8)
                    )
                    .lineLimit(2)
            }
        }
        // ⬇️ This is the key change
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 14)
        .padding(.horizontal, 16)
        .background(
            Group {
                if isToday {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.accentPurple.opacity(0.08))
                }
            }
        )
    }
}

// MARK: - Helpers

private func formattedDayLabel(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.locale = Locale.current
    formatter.dateFormat = "EEE d"
    return formatter.string(from: date)
}

// MARK: - Previews

#Preview("Today – With Focus") {
    DayRowView(
        date: Date(),
        focusText: "Refine history zoom styling",
        isToday: true,
        isEmpty: false,
        isLocked: true
    )
    .preferredColorScheme(.dark)
    .padding()
}

#Preview("Past Day – With Focus") {
    DayRowView(
        date: Calendar.current.date(byAdding: .day, value: -2, to: Date())!,
        focusText: "Implement WeekView layout",
        isToday: false,
        isEmpty: false,
        isLocked: true
    )
    .preferredColorScheme(.dark)
    .padding()
}

#Preview("Empty Day") {
    DayRowView(
        date: Calendar.current.date(byAdding: .day, value: -3, to: Date())!,
        focusText: "",
        isToday: false,
        isEmpty: true,
        isLocked: false
    )
    .preferredColorScheme(.dark)
    .padding()
}
