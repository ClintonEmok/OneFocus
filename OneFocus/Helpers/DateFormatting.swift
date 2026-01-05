//
//  DateFormatting.swift
//  OneFocus
//
//  Created by Clinton Emok on 05/01/2026.
//
import Foundation

// MARK: - Date Formatting Helpers

func formattedDate(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.dateFormat = "EEEE · MMM d"
    return formatter.string(from: date)
}

func formattedTime(_ seconds: Int) -> String {
    let minutes = seconds / 60
    let remaining = seconds % 60
    return String(format: "%d:%02d remaining", minutes, remaining)
}
