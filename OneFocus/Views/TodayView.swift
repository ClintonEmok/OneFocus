import SwiftUI
import SwiftData
import Combine

struct TodayView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: [SortDescriptor(\DailyEntry.date, order: .reverse)])
        private var entries: [DailyEntry]
    @State private var now: Date = Date()
    @State private var lockedState: Bool = true
    @FocusState private var isCardFocus: Bool

    private var todayStart: Date { Calendar.current.startOfDay(for: Date()) }
    private var appLaunchDate: Date {
        let ti = UserDefaults.standard.double(forKey: "appLaunchTimeInterval")
        return ti == 0 ? Date() : Date(timeIntervalSince1970: ti)
    }

    private var todaysEntry: DailyEntry? {
        entries.first { Calendar.current.isDate($0.date, inSameDayAs: Date()) }
    }

    var body: some View {
        NavigationStack {
            Group {
                if let entry = todaysEntry {
                    content(for: entry)
                } else {
                    VStack(spacing: 16) {
                        Text("No entry for today yet")
                            .foregroundColor(.secondaryText)
                        Button(action: { createTodayEntry() }) {
                            Text("Create today's entry")
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
            }
            .padding(.horizontal)
        }
        .onAppear {
            now = Date()
            if let entry = todaysEntry {
                if entry.openedAt == nil {
                    entry.openedAt = appLaunchDate
                }
                lockedState = TodayViewModel.isLocked(entry: entry)
            } else {
                createTodayEntry()
            }
        }
        .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { _ in
            now = Date()
            guard let entry = todaysEntry else { return }
            let isNowLocked = TodayViewModel.isLocked(entry: entry)
            if isNowLocked && !lockedState {
                // Just transitioned to locked — auto-save if needed
                if entry.savedAt == nil {
                    entry.savedAt = Date()
                }
            }
            lockedState = isNowLocked
        }
    }

    @ViewBuilder
    private func content(for entry: DailyEntry) -> some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 20) {
                // Header
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Hello, Vanessa")
                            .font(.largeTitle.weight(.semibold))
                        Text("Welcome to Daily Focus")
                            .font(.subheadline)
                            .foregroundColor(.secondaryText)
                    }
                    Spacer()
                    // Profile avatar placeholder
                    Circle()
                        .fill(LinearGradient(colors: [Color.cardSurfaceElevated, Color.cardSurface], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 44, height: 44)
                        .overlay(Image(systemName: "person.fill").foregroundColor(.primaryText))
                }

                // Search removed

                // chips removed per design

                // Large card showing today's focus
                if let entry = entryOptional(entry: entry) {
                    ZStack(alignment: .bottomLeading) {
                        RoundedRectangle(cornerRadius: 24)
                            .fill(Color.cardSurface)
                            .frame(height: 260)
                            .shadow(color: Color.background.opacity(0.12), radius: 6, x: 0, y: 4)

                        // Image placeholder
                        Image(systemName: "photo")
                            .resizable()
                            .scaledToFill()
                            .frame(height: 260)
                            .clipped()
                            .cornerRadius(24)

                        VStack(alignment: .leading, spacing: 8) {
                            // Show focus as read-only text for now
                            Text(entry.focus.isEmpty ? "Your focus for today" : entry.focus)
                                .font(.title2.weight(.bold))
                                .foregroundColor(.primaryText)

                            HStack {
                                Button(action: {}) {
                                    Text("See more")
                                        .font(.subheadline.weight(.semibold))
                                        .padding(.vertical, 8)
                                        .padding(.horizontal, 16)
                                        .background(Color.primaryText.opacity(0.12))
                                        .foregroundColor(.primaryText)
                                        .clipShape(Capsule())
                                }
                                Spacer()
                            }
                        }
                        .padding(20)
                    }
                    .padding(.top, 8)
                }

                // Status area (read-only while editing disabled)
                VStack(alignment: .leading, spacing: 10) {
                    if TodayViewModel.isLocked(entry: entry) {
                        Text("Locked")
                            .font(.subheadline)
                            .foregroundColor(.secondaryText)
                    } else {
                        let secs = TodayViewModel.remainingSeconds(entry: entry)
                        Text("Time left: \(formatRemaining(secs))")
                            .font(.subheadline)
                            .foregroundColor(.secondaryText)
                    }

                    if let saved = entry.savedAt {
                        Text("Saved: \(saved, style: .time)")
                            .font(.caption)
                            .foregroundColor(.secondaryText)
                    }
                }
                .padding(.top)

                Spacer(minLength: 20)

                // bottom pill removed — moved to app level
            }
            .padding(.horizontal)
            .padding(.top)
        }
    }

    // helper to avoid optional chaining confusion in the larger card
    private func entryOptional(entry: DailyEntry) -> DailyEntry? { entry }

    private func createTodayEntry() {
        let start = todayStart
        let entry = DailyEntry(date: start, focus: "", reflection: nil, openedAt: appLaunchDate)
        modelContext.insert(entry)
    }

    private func save(entry: DailyEntry) {
        guard !TodayViewModel.isLocked(entry: entry) else { return }
        entry.savedAt = Date()
    }

    private func formatRemaining(_ seconds: Int) -> String {
        let mins = seconds / 60
        let secs = seconds % 60
        return String(format: "%02d:%02d", mins, secs)
    }
}
