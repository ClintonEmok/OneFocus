//
//  StatsView.swift
//  OneFocus
//
//  Created by Clinton Emok on 10/01/2026.
//

import SwiftUI

/// Read-only stats surface shown when navigating into the future
/// Calm, reflective, and period-aware
struct StatsView: View {

    // MARK: - Input

    let summary: StatsSummary

    // MARK: - Body

    var body: some View {
        ZStack {
            background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                header

                Spacer().frame(height: 32)

                if summary.isEmpty {
                    emptyState
                } else {
                    metrics
                }

                Spacer()
            }
            .padding(.horizontal, 24)
        }
    }

    // MARK: - Background

    private var background: Color {
        Color.background.opacity(0.97)
    }

    // MARK: - Header

    private var header: some View {
        VStack(spacing: 8) {
            Text(summary.scope.title)
                .font(.title3.weight(.semibold))
                .foregroundColor(.primaryText)
                .multilineTextAlignment(.center)

            Text(summary.scope.subtitle)
                .font(.footnote)
                .foregroundColor(.secondaryText.opacity(0.6))
                .multilineTextAlignment(.center)
        }
    }

    // MARK: - Metrics

    private var metrics: some View {
        VStack(spacing: 32) {

            metric(
                number: summary.focusDays,
                label: "Days you set a focus"
            )

            metric(
                number: summary.reflectionDays,
                label: "Days you reflected"
            )

            metric(
                number: summary.completionPercentage,
                label: "Completion rate",
                suffix: "%"
            )

            if let recentFocus = summary.mostRecentFocus {
                recentFocusView(recentFocus)
            }
        }
    }

    private func metric(
        number: Int,
        label: String,
        suffix: String? = nil
    ) -> some View {
        VStack(spacing: 6) {
            Text("\(number)\(suffix ?? "")")
                .font(.system(size: 44, weight: .semibold))
                .foregroundColor(.primaryText)

            Text(label)
                .font(.footnote)
                .foregroundColor(Color.secondaryText.opacity(0.7))
                .multilineTextAlignment(.center)
        }
    }

    // MARK: - Recent Focus

    private func recentFocusView(_ text: String) -> some View {
        Text("“\(text)”")
            .font(.footnote)
            .foregroundColor(Color.secondaryText.opacity(0.7))
            .multilineTextAlignment(.center)
            .padding(.top, 12)
    }

    // MARK: - Empty State

    private var emptyState: some View {
        Text("You’ll see patterns here once you’ve captured a few days.")
            .font(.footnote)
            .foregroundColor(Color.secondaryText.opacity(0.6))
            .multilineTextAlignment(.center)
    }
}
#Preview("Stats – Weekly with Data") {
    StatsView(
        summary: StatsSummary(
            scope: .week(start: Calendar.current.startOfDay(for: Date())),
            focusDays: 5,
            reflectionDays: 3,
            completionRate: 0.6,
            mostRecentFocus: "Ship TimelineRootView",
            entriesCount: 7
        )
    )
    .preferredColorScheme(.dark)
}

#Preview("Stats – Weekly Empty") {
    StatsView(
        summary: StatsSummary(
            scope: .week(start: Calendar.current.startOfDay(for: Date())),
            focusDays: 0,
            reflectionDays: 0,
            completionRate: 0,
            mostRecentFocus: nil,
            entriesCount: 0
        )
    )
    .preferredColorScheme(.dark)
}

#Preview("Stats – Monthly (Future)") {
    StatsView(
        summary: StatsSummary(
            scope: .month(start: Calendar.current.startOfDay(for: Date())),
            focusDays: 18,
            reflectionDays: 12,
            completionRate: 0.66,
            mostRecentFocus: "Slow down decisions",
            entriesCount: 30
        )
    )
    .preferredColorScheme(.dark)
}
