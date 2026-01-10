//
//  StatsView.swift
//  OneFocus
//
//  Created by Clinton Emok on 05/01/2026.
//

import SwiftUI

/// Read-only stats surface shown as the "future" of Today
/// Calm, centered, non-judgmental
struct StatsOldView: View {

    // MARK: - Input

    let focusDays: Int
    let reflectionDays: Int
    let recentFocus: String?

    // MARK: - Body

    var body: some View {
        ZStack {
            background
                .ignoresSafeArea()

            VStack {
                Spacer()

                title

          Spacer().frame(height: 24)

                if isEmpty {
                    emptyState
                } else {
                    metrics
                }

                Spacer()
            }
        }
    }

    // MARK: - Background

    private var background: Color {
        Color.background.opacity(0.97)
    }

    // MARK: - Title

    private var title: some View {
        Text("Your focus, so far")
            .font(.title3.weight(.semibold))
            .foregroundColor(.primaryText)
            .multilineTextAlignment(.center)
    }

    // MARK: - Metrics

    private var metrics: some View {
        VStack(spacing: 32) {
            metric(
                number: focusDays,
                label: "Days you set a focus"
            )

            metric(
                number: reflectionDays,
                label: "Days you reflected"
            )

            if let recentFocus, !recentFocus.isEmpty {
                recentFocusView(recentFocus)
            }
        }
        .padding(.horizontal, 32)
    }

    private func metric(number: Int, label: String) -> some View {
        VStack(spacing: 6) {
            Text("\(number)")
                .font(.system(size: 40, weight: .semibold))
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
            .padding(.horizontal, 32)
    }

    // MARK: - Helpers

    private var isEmpty: Bool {
        focusDays == 0 && reflectionDays == 0
    }
}

// MARK: - Preview

#Preview("Stats – With Data") {
    StatsOldView(
        focusDays: 12,
        reflectionDays: 7,
        recentFocus: "Build a calm, intentional journaling experience"
    )
    .preferredColorScheme(.dark)
}

#Preview("Stats – Empty") {
    StatsOldView(
        focusDays: 0,
        reflectionDays: 0,
        recentFocus: nil
    )
    .preferredColorScheme(.dark)
}
