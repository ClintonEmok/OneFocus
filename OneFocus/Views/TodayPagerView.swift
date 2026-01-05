import SwiftUI
import UIKit

struct TodayPagerView: View {

    // MARK: - State

    @State private var displayedDate: Date =
        Calendar.current.startOfDay(for: Date())

    @State private var dragOffset: CGFloat = 0
    @State private var showingDatePicker = false

    // MARK: - Constants

    private let pageWidth = UIScreen.main.bounds.width
    private let backgroundParallaxFactor: CGFloat = 0.35

    // MARK: - Haptics

    private let boundaryHaptic = UIImpactFeedbackGenerator(style: .soft)

    // MARK: - Body

    var body: some View {
        ZStack {

            // MARK: - Parallax background
            Color.background
                .ignoresSafeArea()
                .offset(x: dragOffset * backgroundParallaxFactor)

            // MARK: - Foreground content
            HStack(spacing: 0) {
                todayView(for: displayedDate)
                    .frame(width: pageWidth)
                    .overlay(alignment: .top) {
                        tappableDateOverlay
                    }
            }
            .offset(x: dragOffset)
            .gesture(horizontalSwipeGesture)
            .animation(
                .interactiveSpring(
                    response: 0.32,
                    dampingFraction: 0.86
                ),
                value: displayedDate
            )
        }
        .onAppear {
            boundaryHaptic.prepare()
        }
        .sheet(isPresented: $showingDatePicker) {
            datePickerSheet
        }
    }

    // MARK: - Date Tap Overlay

    private var tappableDateOverlay: some View {
        Color.clear
            .frame(height: 80)
            .contentShape(Rectangle())
            .onTapGesture {
                showingDatePicker = true
            }
    }

    // MARK: - Date Picker Sheet

    private var datePickerSheet: some View {
        VStack(spacing: 16) {
            Text("Jump to date")
                .font(.headline)

            DatePicker(
                "",
                selection: Binding(
                    get: { displayedDate },
                    set: { newValue in
                        jump(to: newValue)
                        showingDatePicker = false
                    }
                ),
                in: ...Calendar.current.startOfDay(for: Date()),
                displayedComponents: [.date]
            )
            .datePickerStyle(.graphical)
        }
        .padding()
        .presentationDetents([.medium])
    }

    // MARK: - Gesture

    private var horizontalSwipeGesture: some Gesture {
        DragGesture(minimumDistance: 20)
            .onChanged { value in
                let translation = value.translation.width

                // ⬅️ Resistance when swiping LEFT on Today (future)
                if isToday && translation < 0 {
                    dragOffset = translation / 4
                } else {
                    dragOffset = translation
                }
            }
            .onEnded { value in
                let translation = value.translation.width

                if translation > pageWidth * 0.25 {
                    // ➡️ Swipe RIGHT → past
                    moveToPreviousDay()
                } else if translation < -pageWidth * 0.25 {
                    // ⬅️ Swipe LEFT → future
                    if !isToday {
                        moveToNextDay()
                    } else {
                        boundaryHaptic.impactOccurred()
                    }
                }

                dragOffset = 0
            }
    }

    // MARK: - Navigation

    private func moveToPreviousDay() {
        displayedDate = Calendar.current.date(
            byAdding: .day,
            value: -1,
            to: displayedDate
        )!
    }

    private func moveToNextDay() {
        let next = Calendar.current.date(
            byAdding: .day,
            value: 1,
            to: displayedDate
        )!

        if next <= Calendar.current.startOfDay(for: Date()) {
            displayedDate = next
        }
    }

    private func jump(to date: Date) {
        let target = Calendar.current.startOfDay(for: date)
        displayedDate = target
    }

    // MARK: - Helpers

    private var isToday: Bool {
        Calendar.current.isDateInToday(displayedDate)
    }

    // MARK: - Content

    private func todayView(for date: Date) -> some View {
        let key = Calendar.current.startOfDay(for: date)

        let entry = mockStore[key] ?? MockEntry(
            focus: "",
            reflection: "",
            openedAt: nil,
            isLocked: true
        )

        return TodayView(
            date: key,
            focusText: entry.focus,
            reflectionText: entry.reflection,
            openedAt: entry.openedAt,
            lockDuration: 30 * 60,
            isLocked: entry.isLocked
        )
    }
}

// MARK: - Mock Store

private struct MockEntry {
    let focus: String
    let reflection: String
    let openedAt: Date?
    let isLocked: Bool
}

private let mockStore: [Date: MockEntry] = {
    let calendar = Calendar.current
    let today = calendar.startOfDay(for: Date())

    func day(_ offset: Int) -> Date {
        calendar.date(byAdding: .day, value: offset, to: today)!
    }

    return [
        day(0): MockEntry(
            focus: "",
            reflection: "",
            openedAt: Date(),
            isLocked: false
        ),
        day(-1): MockEntry(
            focus: "Ship the Today UX polish",
            reflection: "The lock animation really tied everything together.",
            openedAt: calendar.date(byAdding: .hour, value: -8, to: day(-1)),
            isLocked: true
        ),
        day(-2): MockEntry(
            focus: "Work on History navigation",
            reflection: "Horizontal swipe felt natural.",
            openedAt: calendar.date(byAdding: .hour, value: -9, to: day(-2)),
            isLocked: true
        ),
        day(-3): MockEntry(
            focus: "Think through reflection semantics",
            reflection: "",
            openedAt: calendar.date(byAdding: .hour, value: -7, to: day(-3)),
            isLocked: true
        ),
        day(-4): MockEntry(
            focus: "",
            reflection: "",
            openedAt: nil,
            isLocked: true
        ),
        day(-5): MockEntry(
            focus: "Refactor TodayView",
            reflection: "Removing tabs simplified everything.",
            openedAt: calendar.date(byAdding: .hour, value: -10, to: day(-5)),
            isLocked: true
        )
    ]
}()

// MARK: - Preview

#Preview("Today Pager – Date Jump") {
    TodayPagerView()
        .preferredColorScheme(.dark)
}
