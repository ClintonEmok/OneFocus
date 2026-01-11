//
//  MonthSummaryView.swift
//  OneFocus
//
//  Created by Clinton Emok on 10/01/2026.
//

import SwiftUI

struct MonthSummaryView: View {

    let focusDays: Int
    let reflectionDays: Int

    var body: some View {
        HStack(spacing: 32) {
            summaryItem(String(focusDays), "focus days")
            summaryItem(String(reflectionDays), "reflections")
        }
    }

    private func summaryItem(_ value: String, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value)
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(.primaryText)

            Text(label)
                .font(.caption)
                .foregroundColor(Color.secondaryText.opacity(0.6))
        }
    }
}

#Preview("Month Summary") {
    VStack(spacing: 24) {
        MonthSummaryView(focusDays: 18, reflectionDays: 11)
        MonthSummaryView(focusDays: 0, reflectionDays: 0)
    }
    .padding()
    .background(Color.background)
    .preferredColorScheme(.dark)
}
