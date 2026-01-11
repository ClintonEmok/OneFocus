# OneFocus v1.0 - Feature Documentation

**Release Date:** January 11, 2026  
**Status:** Early Access

## Overview
OneFocus is a minimal daily ritual app for focused intention and reflection. Users set one focus each day, then return later to reflect on their progress.

---

## Core Features

### 1. Daily Focus & Reflection
**Purpose:** Minimal daily ritual—type today's focus, come back later to reflect

**Key Behaviors:**
- Single `DailyEntry` per day with `focus` and optional `reflection` fields
- Focus is editable for 30 minutes from first open (`openedAt` timestamp)
- After timer expires or day passes, entry becomes read-only (`savedAt` marks lock)
- Empty reflections are automatically trimmed to `nil`
- Past days are always locked and read-only

**Implementation:**
- Data model: `DailyEntry` in [OneFocus/Models/DailyEntry.swift](../OneFocus/Models/DailyEntry.swift)
- Edit policy: [OneFocus/Policies/TodayLockPolicy.swift](../OneFocus/Policies/TodayLockPolicy.swift)
- View model: [OneFocus/ViewModels/TodayViewModel.swift](../OneFocus/ViewModels/TodayViewModel.swift)

---

### 2. Multi-Step Onboarding
**Purpose:** Guide new users through the app's core concepts

**Steps:**
1. **Welcome** - App introduction and early access messaging
2. **One Focus** - Explains morning focus setting and 30-minute edit window
3. **Evening Reflection** - Describes the reflection ritual
4. **Timeline Overview** - Shows how to review past entries
5. **Ready to Begin** - Final screen before starting first day

**Features:**
- Swipeable TabView navigation
- Custom page indicators (purple/gray dots)
- SF Symbols icons for each step
- "Continue" and "Skip" buttons
- Smooth animations between steps

**Implementation:**
- [OneFocus/Views/OnboardingView.swift](../OneFocus/Views/OnboardingView.swift)

---

### 3. Timeline Navigation
**Purpose:** Browse and review daily entries across different time scales

**Zoom Levels:**
- **Day View** - Single day detail with focus/reflection
- **Week View** - 7-day summary with completion indicators
- **Month View** - Grid calendar + week list with double-tap toggle
- **Stats View** - Weekly summaries and completion metrics

**Navigation Gestures:**
- Horizontal swipe: Page through days/weeks/months or enter stats
- Vertical swipe: Zoom between day ↔ week ↔ month
- Double-tap: Toggle focus/reflection display when locked

**Implementation:**
- Root: [OneFocus/Views/TImeline/TimelineRootView.swift](../OneFocus/Views/TImeline/TimelineRootView.swift)
- Zoom states: [OneFocus/Views/TImeline/TimelineZoom.swift](../OneFocus/Views/TImeline/TimelineZoom.swift)
- Day view: [OneFocus/Views/Today/TodayView.swift](../OneFocus/Views/Today/TodayView.swift)
- Week view: [OneFocus/Views/Week/WeekView.swift](../OneFocus/Views/Week/WeekView.swift)
- Month view: [OneFocus/Views/Month/MonthView.swift](../OneFocus/Views/Month/MonthView.swift)

---

### 4. Today Pager with Parallax
**Purpose:** Smooth navigation between today and past days

**Features:**
- Horizontal paging between daily entries
- Parallax background effects
- Date picker sheet for jumping to specific dates
- Swipe left from today to access stats
- Only today is editable, past days are read-only

**Implementation:**
- [OneFocus/Views/Today/TodayPagerView.swift](../OneFocus/Views/Today/TodayPagerView.swift)

---

### 5. Day Rollover Safety
**Purpose:** Ensure data integrity during day transitions

**Behaviors:**
- On app open/foreground: Lock yesterday if it had focus but no `savedAt`
- Midnight transition: Auto-lock previous day and seed new entry
- Today entry seeded with `openedAt` on first access

**Implementation:**
- Policy: [OneFocus/Policies/DayRolloverPolicy.swift](../OneFocus/Policies/DayRolloverPolicy.swift)
- Timeline root handles midnight checks

---

### 6. Stats & Analytics
**Purpose:** Track completion rates and weekly patterns

**Metrics:**
- Weekly completion rate: reflections ÷ focus days
- Daily streak tracking
- Weekly summaries via `StatsBuilder` → `StatsSummary`

**Implementation:**
- Builder: [OneFocus/Views/Stats/Builders/StatsBuilder.swift](../OneFocus/Views/Stats/Builders/StatsBuilder.swift)
- View: [OneFocus/Views/Stats/Views/StatsView.swift](../OneFocus/Views/Stats/Views/StatsView.swift)
- Legacy view: [OneFocus/Views/StatsOldView.swift](../OneFocus/Views/StatsOldView.swift)

---

## Design System

### Color Palette
Defined in [OneFocus/Color+Theme.swift](../OneFocus/Color+Theme.swift)

**Usage:**
- `accentPurple` - Sparingly for highlights and CTAs
- `background` - Main app background
- `cardSurface` - Card backgrounds
- `primaryText` / `secondaryText` - Text hierarchy

### Motion Tokens
Defined in [OneFocus/Views/Design/Motion+Tokens.swift](../OneFocus/Views/Design/Motion+Tokens.swift)

Standard animation timing and easing curves for consistent motion design.

---

## Data Architecture

### SwiftData Schema
**Model:** `DailyEntry`
```swift
id: UUID
date: Date
focus: String
reflection: String?
openedAt: Date?
savedAt: Date?
```

**Storage:**
- Local SwiftData persistence
- Schema defined in [OneFocus/OneFocusApp.swift](../OneFocus/OneFocusApp.swift)
- In-memory containers for previews

**Key Rules:**
- Entries sorted by date descending
- Grouped by `Calendar.startOfDay` for consistency
- `savedAt != nil` marks entry as read-only
- Empty reflections trimmed to `nil` on save

### Policies
- **TodayLockPolicy:** 30-minute edit window from `openedAt`
- **DayRolloverPolicy:** Auto-lock and seeding on day transitions
- **WeekPolicy:** Week start preferences (Monday preferred)

---

## Technical Conventions

### Date Handling
- Always normalize with `Calendar.startOfDay`
- Use consistent calendar instance throughout app
- Week start currently uses Calendar defaults (WeekPolicy available)

### Data Mutations
- Call `modelContext.save()` after each user-initiated change
- Use helpers: `handleFocusMutation` and `handleReflectionMutation`
- Never mutate past entries from Today UI

### Testing
- Use in-memory `modelContainer` for SwiftUI previews
- Example pattern shown in existing preview files

---

## Known Limitations

1. No cloud sync (local-only storage)
2. No export/import functionality
3. Week start policy not fully integrated
4. Stats view has legacy variant

---

## Future Considerations

- Cloud backup/sync
- Rich text editing for reflections
- Reminders/notifications
- Data export (JSON/CSV)
- Widgets
- Share entries as images
