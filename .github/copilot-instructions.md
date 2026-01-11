# OneFocus – AI Working Notes

> **Documentation:** Feature docs and changelogs are maintained in [docs/](../docs/) with version-specific folders.  
> **Architecture:** Feature-based structure - see [docs/v1.0/ARCHITECTURE.md](../docs/v1.0/ARCHITECTURE.md)  
> **Current Version:** v1.0 (January 11, 2026) - See [docs/v1.0/FEATURES.md](../docs/v1.0/FEATURES.md)

## Quick File Locations

```
OneFocus/
├── App/                           # Entry point, root config, design tokens
├── Features/                      # Feature modules (self-contained: views, viewmodels, policies)
│   ├── Today/                     # Daily focus & reflection
│   ├── Timeline/                  # Timeline navigation & zoom
│   ├── Week/                      # Week view
│   ├── Month/                     # Month view
│   ├── Stats/                     # Statistics & analytics
│   ├── Onboarding/                # Multi-step onboarding
│   ├── History/                   # Historical entries
│   └── Settings/                  # Settings & preferences
├── Shared/                        # Reusable: components, design, models, helpers
└── WeekPolicy.swift               # Global week-start policy
```

## Core Principles

- **Purpose:** minimal daily ritual—type today's focus, then come back later to reflect. Everything else (week/month/stats) is secondary to the focus→reflection loop.
- **Data model:** single SwiftData `DailyEntry` (id, date, focus, reflection?, openedAt?, savedAt?) in [OneFocus/Shared/Models/DailyEntry.swift](OneFocus/Shared/Models/DailyEntry.swift); schema lives in [OneFocus/App/OneFocusApp.swift](OneFocus/App/OneFocusApp.swift). `savedAt != nil` marks the day read-only; reflections are trimmed to `nil` when empty.
- **Edit window:** 30-minute timer from `openedAt` (shared in [OneFocus/Features/Today/Policies/TodayLockPolicy.swift](OneFocus/Features/Today/Policies/TodayLockPolicy.swift) and [OneFocus/Features/Today/ViewModels/TodayViewModel.swift](OneFocus/Features/Today/ViewModels/TodayViewModel.swift)). Past days are always locked; `remainingSeconds`/`isLocked` helpers live in those files.
- **Today flow:** [OneFocus/Features/Today/Views/TodayPagerView.swift](OneFocus/Features/Today/Views/TodayPagerView.swift) binds the current day's entry into [OneFocus/Features/Today/Views/TodayView.swift](OneFocus/Features/Today/Views/TodayView.swift). Focus edits save immediately and auto-lock when the timer expires; reflections save on change after trimming; only today is editable, past days are read-only. Call `modelContext.save()` after mutations (see `handleFocusMutation` and `handleReflectionMutation`). Double-tap in `TodayView` toggles focus/reflection when locked; swipe left from today shows stats.
- **Rollover safety:** [OneFocus/Features/Timeline/Policies/DayRolloverPolicy.swift](OneFocus/Features/Timeline/Policies/DayRolloverPolicy.swift) on app open/foreground locks yesterday if it had focus and no `savedAt`, and seeds today with `openedAt`. [OneFocus/Features/Timeline/Views/TimelineRootView.swift](OneFocus/Features/Timeline/Views/TimelineRootView.swift) does the same at midnight and re-seeds today if missing.
- **Navigation shell:** `ContentView` hosts `TimelineRootView`, which swaps zoom states `day|week|month|stats` (see [OneFocus/Features/Timeline/Views/TimelineZoom.swift](OneFocus/Features/Timeline/Views/TimelineZoom.swift)). Gestures: horizontal to page days/weeks/months or enter stats; vertical to zoom day ↔ week ↔ month; thresholds in `TimelineRootView`. TodayPager adds its own horizontal pager, parallax, and date-picker sheet.
- **Grouping & calendar:** entries are queried sorted desc and grouped by `Calendar.startOfDay`; week start helper prefers Monday in [OneFocus/WeekPolicy.swift](OneFocus/WeekPolicy.swift) though `TimelineRootView` currently uses Calendar defaults.
- **Stats:** weekly summary via `StatsBuilder` → `StatsSummary` feeding [OneFocus/Features/Stats/Views/StatsView.swift](OneFocus/Features/Stats/Views/StatsView.swift); completion rate = reflections / focus days. The Today pager has a legacy stats page (`StatsOldView`).
- **Visual tokens:** dark palette in [OneFocus/App/Color+Theme.swift](OneFocus/App/Color+Theme.swift); motion timings in [OneFocus/Shared/Design/Motion+Tokens.swift](OneFocus/Shared/Design/Motion+Tokens.swift). Use `accentPurple` sparingly for highlights; keep backgrounds/card surfaces consistent.
- **Secondary views:** week rows are read-only summaries ([OneFocus/Features/Week/Views/WeekView.swift](OneFocus/Features/Week/Views/WeekView.swift), [OneFocus/Features/Week/Views/DayRowView.swift](OneFocus/Features/Week/Views/DayRowView.swift)); month view has grid + week list with double-tap toggle ([OneFocus/Features/Month/Views/MonthView.swift](OneFocus/Features/Month/Views/MonthView.swift)).
- **Build/run:** open [OneFocus.xcodeproj](OneFocus.xcodeproj) in Xcode; run on simulator. Use in-memory `modelContainer` for previews as shown in files. No external services; storage is local via SwiftData.
- **Conventions to keep:** normalize dates with `startOfDay`; treat `savedAt` as lock indicator; do not mutate past entries from Today UI; prefer `modelContext.save()` per user action. If adding model fields, update the schema in `App/OneFocusApp.swift` and previews; if changing lock duration or week start, edit policies (`Features/Today/Policies/TodayLockPolicy.swift`, `WeekPolicy.swift`).

## Feature-Based Architecture

As of v1.0, the project uses **feature-based organization**:
- Each feature in `Features/` is self-contained with its Views, ViewModels (if needed), and Policies (if needed)
- Shared code lives in `Shared/` (Components, Design, Models, Helpers)
- App-level code (entry point, root navigation) lives in `App/`
- Global policies (currently `WeekPolicy.swift`) live at project root
- See [docs/v1.0/ARCHITECTURE.md](../docs/v1.0/ARCHITECTURE.md) for detailed structure

When adding new features:
1. Create `Features/{FeatureName}/Views` folder
2. Add ViewModels and/or Policies as subdirectories if needed
3. If code is reused by 2+ features, move to `Shared/`
4. Update imports and add to documentation
