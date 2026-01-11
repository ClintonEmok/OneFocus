# OneFocus - Feature-Based Architecture

## Directory Structure

```
OneFocus/
├── App/                          # App entry point & root configuration
│   ├── OneFocusApp.swift        # SwiftData setup, app initialization
│   ├── ContentView.swift        # Root navigation shell
│   └── Color+Theme.swift        # Design tokens & semantic colors
│
├── Features/                     # Feature modules (each feature is self-contained)
│   ├── Today/                    # Daily focus & reflection
│   │   ├── Views/
│   │   │   ├── TodayView.swift
│   │   │   └── TodayPagerView.swift
│   │   ├── ViewModels/
│   │   │   └── TodayViewModel.swift
│   │   └── Policies/
│   │       └── TodayLockPolicy.swift (30-min edit window)
│   │
│   ├── Timeline/                 # Timeline navigation & zoom
│   │   ├── Views/
│   │   │   ├── TimelineRootView.swift
│   │   │   └── TimelineZoom.swift
│   │   └── Policies/
│   │       └── DayRolloverPolicy.swift
│   │
│   ├── Week/                     # Week view display
│   │   └── Views/
│   │       ├── WeekView.swift
│   │       └── DayRowView.swift
│   │
│   ├── Month/                    # Month view display
│   │   └── Views/
│   │       ├── MonthView.swift
│   │       ├── MonthDayGrid.swift
│   │       ├── MonthSummaryView.swift
│   │       └── MonthWeekList.swift
│   │
│   ├── Stats/                    # Statistics & analytics
│   │   ├── Views/
│   │   │   ├── StatsView.swift
│   │   │   └── StatsOldView.swift (legacy)
│   │   ├── Builders/
│   │   │   └── StatsBuilder.swift
│   │   ├── Domain/
│   │   │   ├── StatsSummary.swift
│   │   │   └── StatsScope.swift
│   │   └── Policies/
│   │       └── PeriodPolicy.swift
│   │
│   ├── Onboarding/               # Multi-step onboarding flow
│   │   └── Views/
│   │       ├── OnboardingView.swift
│   │       └── OnboardingView_OLD.swift (backup)
│   │
│   ├── History/                  # Historical entry browsing
│   │   └── Views/
│   │       ├── HistoryView.swift
│   │       └── HistoryTimelineView.swift
│   │
│   └── Settings/                 # Settings & preferences
│       └── Views/
│           └── SettingsView.swift
│
├── Shared/                       # Reusable across features
│   ├── Components/               # Reusable UI components
│   │   ├── CustomTabBar.swift
│   │   ├── EditorSurface.swift
│   │   ├── FloatingSheet.swift
│   │   ├── HeaderToggle.swift
│   │   ├── LockOverlay.swift
│   │   ├── PrimaryCard.swift
│   │   ├── StatusLine.swift
│   │   └── TimerCard.swift
│   │
│   ├── Design/                   # Design system
│   │   └── Motion+Tokens.swift
│   │
│   ├── Models/                   # Core data models
│   │   ├── DailyEntry.swift
│   │   └── Item.swift
│   │
│   └── Helpers/                  # Utility functions
│       └── DateFormatting.swift
│
├── WeekPolicy.swift              # Global week policy (used across features)
│
└── Assets.xcassets/
    └── Color sets & App icon
```

## Feature Organization

### Each Feature Contains:
- **Views/** - SwiftUI views for that feature
- **ViewModels/** (optional) - State management specific to feature
- **Policies/** (optional) - Business logic & rules for feature
- **Builders/** (optional) - Complex object construction (Stats feature)
- **Domain/** (optional) - Data structures & types (Stats feature)

### Benefits:
1. **Modularity** - Features are self-contained; easier to locate related code
2. **Scalability** - Adding new features follows consistent pattern
3. **Testability** - Feature-specific logic grouped together
4. **Clarity** - Clear separation between feature-specific and shared code

## Import Pattern

```swift
// Feature imports (within feature or from other features)
import Features.Today          // TodayView, TodayViewModel
import Features.Timeline       // TimelineRootView
import Features.Stats          // StatsView, StatsBuilder

// Shared imports
import Shared.Components       // Reusable UI components
import Shared.Design           // Motion tokens, colors
import Shared.Models           // DailyEntry, data models
```

## Guidelines

### When to Add Code to Shared/
- Component used by **2+ features**
- Core data model (DailyEntry, Item)
- Design tokens, colors, animations
- Utility functions (date formatting)

### When to Add Code to a Feature/
- Views specific to that feature
- Business logic for that feature
- Models/data only used in that feature
- Policies governing that feature's behavior

### Global Policies
- `WeekPolicy.swift` - Week start logic (used across Timeline, Stats)
- Feature-specific policies live in feature folder

## Migration Notes

Files have been reorganized from type-based structure:
```
Old: Views/ → Views/{Today, Timeline, Week, Month, Stats, Components, Design}
New: Features/{Today, Timeline, Week, Month, Stats}/Views
     Shared/{Components, Design}
```

All import statements need updating in Xcode after this restructure.
