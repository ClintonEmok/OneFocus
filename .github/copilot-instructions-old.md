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
- Data model: single SwiftData `DailyEntry` (id, date, focus, reflection?, openedAt?, savedAt?) in [OneFocus/Models/DailyEntry.swift](OneFocus/Models/DailyEntry.swift); schema lives in [OneFocus/OneFocusApp.swift](OneFocus/OneFocusApp.swift). `savedAt != nil` marks the day read-only; reflections are trimmed to `nil` when empty.
- Edit window: 30-minute timer from `openedAt` (shared in [OneFocus/Policies/TodayLockPolicy.swift](OneFocus/Policies/TodayLockPolicy.swift) and [OneFocus/ViewModels/TodayViewModel.swift](OneFocus/ViewModels/TodayViewModel.swift)). Past days are always locked; `remainingSeconds`/`isLocked` helpers live in those files.
- Today flow: [OneFocus/Views/Today/TodayPagerView.swift](OneFocus/Views/Today/TodayPagerView.swift) binds the current day’s entry into [OneFocus/Views/Today/TodayView.swift](OneFocus/Views/Today/TodayView.swift). Focus edits save immediately and auto-lock when the timer expires; reflections save on change after trimming; only today is editable, past days are read-only. Call `modelContext.save()` after mutations (see `handleFocusMutation` and `handleReflectionMutation`). Double-tap in `TodayView` toggles focus/reflection when locked; swipe left from today shows stats.
- Rollover safety: [OneFocus/Policies/DayRolloverPolicy.swift](OneFocus/Policies/DayRolloverPolicy.swift) on app open/foreground locks yesterday if it had focus and no `savedAt`, and seeds today with `openedAt`. [OneFocus/Views/TImeline/TimelineRootView.swift](OneFocus/Views/TImeline/TimelineRootView.swift) does the same at midnight and re-seeds today if missing.
- Navigation shell: `ContentView` hosts `TimelineRootView`, which swaps zoom states `day|week|month|stats` (see [OneFocus/Views/TImeline/TimelineZoom.swift](OneFocus/Views/TImeline/TimelineZoom.swift)). Gestures: horizontal to page days/weeks/months or enter stats; vertical to zoom day ↔ week ↔ month; thresholds in `TimelineRootView`. TodayPager adds its own horizontal pager, parallax, and date-picker sheet.
- Grouping & calendar: entries are queried sorted desc and grouped by `Calendar.startOfDay`; week start helper prefers Monday in [OneFocus/Policies/WeekPolicy.swift](OneFocus/Policies/WeekPolicy.swift) though `TimelineRootView` currently uses Calendar defaults.
- Stats: weekly summary via `StatsBuilder` → `StatsSummary` feeding [OneFocus/Views/Stats/Views/StatsView.swift](OneFocus/Views/Stats/Views/StatsView.swift); completion rate = reflections / focus days. The Today pager has a legacy stats page (`StatsOldView`).
- Visual tokens: dark palette in [OneFocus/Color+Theme.swift](OneFocus/Color+Theme.swift); motion timings in [OneFocus/Views/Design/Motion+Tokens.swift](OneFocus/Views/Design/Motion+Tokens.swift). Use `accentPurple` sparingly for highlights; keep backgrounds/card surfaces consistent.
- Secondary views: week rows are read-only summaries ([OneFocus/Views/Week/WeekView.swift](OneFocus/Views/Week/WeekView.swift), [OneFocus/Views/Week/DayRowView.swift](OneFocus/Views/Week/DayRowView.swift)); month view has grid + week list with double-tap toggle ([OneFocus/Views/Month/MonthView.swift](OneFocus/Views/Month/MonthView.swift)).
- Alternate Today (optional): [OneFocus/Views/README_VARIANT_C.md](OneFocus/Views/README_VARIANT_C.md) describes a componentized “Mode-Switched Floating Sheet” flow; if used, keep persistence centralized (no SwiftData in child components).
- Build/run: open [OneFocus.xcodeproj](OneFocus.xcodeproj) in Xcode; run on simulator. Use in-memory `modelContainer` for previews as shown in files. No external services; storage is local via SwiftData.
- Conventions to keep: normalize dates with `startOfDay`; treat `savedAt` as lock indicator; do not mutate past entries from Today UI; prefer `modelContext.save()` per user action. If adding model fields, update the schema in `OneFocusApp` and previews; if changing lock duration or week start, edit shared policies (`TodayLockPolicy`, `WeekPolicy`).
