//
//  StatsView.swift
//  OneFocus
//

import SwiftUI

/// Calm, non-navigable weekly stats surface
struct StatsView: View {

    let summary: StatsSummary

    var body: some View {
        ZStack {

            Color.background
                .ignoresSafeArea()

            VStack(spacing: 0) {

                Spacer()

                header

                Spacer().frame(height: 32)

                metrics

                Spacer().frame(height: 32)

                if let focus = summary.mostRecentFocus {
                    recentFocus(focus)
                }

                Spacer()
            }
            .padding(.horizontal, 32)
        }
    }

    // MARK: - Header

    private var header: some View {
        VStack(spacing: 6) {
            Text(summary.scope.title)
                .font(.title3.weight(.semibold))
                .foregroundColor(.primary)

            Text(summary.scope.subtitle)
                .font(.footnote)
                .foregroundColor(.secondary.opacity(0.7))
        }
        .multilineTextAlignment(.center)
    }

    // MARK: - Metrics

    private var metrics: some View {
        VStack(spacing: 28) {

            metric(
                value: summary.focusDays,
                label: "Days you set a focus"
            )

            metric(
                value: summary.reflectionDays,
                label: "Days you reflected"
            )

            if summary.focusDays > 0 {
                metric(
                    value: Int(summary.completionRate * 100),
                    label: "Completion rate",
                    suffix: "%"
                )
            }
        }
    }

    private func metric(
        value: Int,
        label: String,
        suffix: String = ""
    ) -> some View {

        VStack(spacing: 6) {
            Text("\(value)\(suffix)")
                .font(.system(size: 42, weight: .semibold))
                .foregroundColor(.primary)

            Text(label)
                .font(.footnote)
                .foregroundColor(.secondary.opacity(0.7))
                .multilineTextAlignment(.center)
        }
    }

    // MARK: - Recent Focus

    private func recentFocus(_ text: String) -> some View {
        Text("“\(text)”")
            .font(.footnote)
            .foregroundColor(.secondary.opacity(0.7))
            .multilineTextAlignment(.center)
            .padding(.horizontal, 12)
    }
}
#Preview("Stats – Weekly with Data") {
    StatsView(
        summary: StatsSummary(
            scope: .week(start: Calendar.current.startOfDay(for: Date())),
            focusDays: 5,
            reflectionDays: 3,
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
            mostRecentFocus: "Slow down decisions",
            entriesCount: 30
        )
    )
    .preferredColorScheme(.dark)
}
