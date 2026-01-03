# TodayView — Variant C: Mode-Switched Floating Sheet

Portfolio-grade implementation of a calm, minimal journaling interface using **Mode-Switched Floating Sheet** layout.

## Overview

**Variant C** presents a single primary card anchoring the day (Focus), with Reflection appearing as an elevated, animated floating sheet when toggled. This keeps the UI minimal and intentional while showcasing smooth animations and thoughtful interaction design.

---

## Components

All components are **presentational** (no direct model writes) and live in `Views/Components/`. Persistence flows through `TodayViewContainer` → `TodayViewModel` → `modelContext`.

### 1. **Motion+Tokens.swift** — `Views/Design/`

Centralized animation timing tokens:
- `Motion.fast` (160ms) — underlines, micro-interactions
- `Motion.medium` (300ms) — sheet slides, fades
- `Motion.elastic` — spring for interactive gestures
- `Motion.easeOut`, `Motion.easeIn`, `Motion.easeInOut` — easing curves

### 2. **HeaderToggle.swift**

Text-based two-option toggle with animated underline.

**Props:**
- `selection: FocusMode` — current mode (`.focus` or `.reflection`)
- `isReflectionLocked: Bool` — disables Reflection when `true`
- `onSelect: (FocusMode) -> Void` — callback when user taps a mode

**Behavior:**
- Animated underline moves between options using `matchedGeometryEffect`
- Haptic feedback (medium impact) when tapping locked Reflection
- Accessibility: announces lock state, exposes selection trait

### 3. **PrimaryCard.swift**

Anchor surface showing date, Focus/Reflection summary, toggle, and status.

**Props:**
- `entry: DailyEntry?` — today's entry (or `nil`)
- `mode: FocusMode` — current view mode
- `isReflectionLocked: Bool` — determines if Reflection can be opened
- `remainingSeconds: Int?` — edit time remaining
- `onToggle: (FocusMode) -> Void` — callback when toggle tapped
- `onAddFocus: () -> Void` — callback when "Add Focus" CTA tapped

**Visual:**
- Corner radius: 24
- Background: `cardSurface`
- Shadow: `background.opacity(0.12)`, radius 6, y:4
- Internal padding: 20

**States:**
- Empty focus → shows "Add today's Focus" CTA
- Focus exists → shows focus text (line limit 3)
- Reflection mode → shows reflection text (line limit 4) or "No reflection yet"

### 4. **FloatingSheet.swift**

Elevated, draggable sheet with backdrop and interactive dismiss.

**Props:**
- `isPresented: Bool` — controls sheet visibility
- `maxHeight: CGFloat?` — optional max height (default: 78% of screen)
- `onDismiss: () -> Void` — callback when dismissed
- `content: @ViewBuilder` — sheet content

**Behavior:**
- Slides up/down with `Motion.easeInOut`
- Backdrop fades to `Color.black.opacity(0.36)`
- Drag-to-dismiss: threshold 35% of height or velocity > 500
- Interactive drag respects scroll boundaries
- Accessibility: announces "Reflection editor opened" on present

**Visual:**
- Corner radius: 18 (top corners only)
- Background: `cardSurfaceElevated`
- Shadow: `background.opacity(0.18)`, radius 12, y:8
- Drag handle: 36×4 capsule at top

### 5. **EditorSurface.swift**

Contained multi-line editor with autosave debounce.

**Props:**
- `text: Binding<String>` — reflection text binding
- `placeholder: String` — default: "Write your reflection…"
- `charLimit: Int?` — default: 2000
- `onSave: () -> Void` — called after debounce or on dismiss
- `onCancel: () -> Void` — called when "Done" tapped

**Behavior:**
- Autosave debounce: 800ms after last edit
- Immediate save on dismiss
- Character counter appears at 85% of limit
- Auto-focuses editor on appear
- Enforces char limit (hard cap)

**Visual:**
- Border: `cardBorder` (1px stroke)
- Corner radius: 12
- Internal padding: 18
- Footer: character count + "Done" button

### 6. **StatusLine.swift**

Compact status display for remaining time or savedAt timestamp.

**Props:**
- `remainingSeconds: Int?` — edit time remaining
- `savedAt: Date?` — last save timestamp

**Behavior:**
- Shows "Time left: Xm" when `remainingSeconds` > 0
- Shows "Saved: Xm ago" when `savedAt` present
- Hides when both are `nil`

**Visual:**
- Icon: `clock` (remaining) or `checkmark.circle.fill` (saved)
- Font: `.caption`
- Color: `secondaryText`

### 7. **LockOverlay.swift**

Semi-transparent overlay with lock icon and microcopy.

**Props:**
- `message: String` — default: "Reflection is locked — add today's Focus to unlock."
- `onInfoTap: (() -> Void)?` — optional "Learn More" action

**Visual:**
- Background: `cardSurfaceElevated.opacity(0.6)` + `.ultraThinMaterial`
- Icon: `lock.fill` (size 28)
- Text: `subheadline`, centered, secondary color

---

## Container: TodayViewContainer.swift

Thin orchestration layer that:
- Holds `@State` for `selection: FocusMode` and `isReflectionPresented: Bool`
- Queries today's `DailyEntry` via `@Query`
- Delegates lock checks to `TodayViewModel`
- Handles persistence callbacks (set `openedAt`, `savedAt`, save reflection)
- Composes `PrimaryCard` + `FloatingSheet` + `EditorSurface`

**Integration points:**
- `TodayViewModel.isLocked(entry:)` → determines lock state
- `TodayViewModel.remainingSeconds(entry:)` → feeds `StatusLine`
- `modelContext.save()` → persists changes
- Timer: auto-checks lock state every second, triggers auto-save on transition

---

## Integration Steps

### Option A: Replace `TodayView.swift`

1. Rename current `TodayView.swift` → `TodayView_Legacy.swift`
2. Rename `TodayViewContainer.swift` → `TodayView.swift`
3. Update `ContentView.swift` (or navigation root) to use new `TodayView`

### Option B: Side-by-Side Preview

1. Keep both files
2. Add a preview or navigation toggle to compare old vs new
3. Switch when ready

### Sample Integration (ContentView.swift)

```swift
import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            TodayViewContainer() // or TodayView if renamed
                .tabItem {
                    Label("Today", systemImage: "house.fill")
                }
            
            HistoryView()
                .tabItem {
                    Label("History", systemImage: "calendar")
                }
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape")
                }
        }
    }
}
```

---

## QA Checklist

### Functionality
- [ ] Toggle switches between Focus and Reflection with underline animation
- [ ] Reflection locked when no Focus exists
- [ ] Tapping locked Reflection produces haptic feedback
- [ ] FloatingSheet opens when Reflection selected and unlocked
- [ ] Drag-to-dismiss works (35% threshold or velocity > 500)
- [ ] Autosave triggers 800ms after last edit
- [ ] Immediate save on sheet dismiss
- [ ] Character counter appears at 85% of limit (1700 chars)
- [ ] Character limit enforced (2000 chars max)
- [ ] Timer updates remaining seconds every second
- [ ] Auto-save on lock transition (when timer expires)

### Accessibility
- [ ] HeaderToggle announces lock state and current selection
- [ ] FloatingSheet announces "Reflection editor opened" on present
- [ ] LockOverlay has descriptive label explaining lock reason
- [ ] StatusLine announces time/saved state
- [ ] EditorSurface placeholder is announced
- [ ] "Done" button labeled for accessibility
- [ ] VoiceOver focus moves to editor on sheet open
- [ ] VoiceOver focus returns to toggle on sheet close
- [ ] Dynamic Type: text scales appropriately
- [ ] Touch targets: all interactive elements >= 44pt

### Visual Consistency
- [ ] Dark theme tokens used throughout (`background`, `cardSurface`, etc.)
- [ ] Corner radii consistent (card: 24, sheet: 18, controls: 8–12)
- [ ] Shadows match design tokens
- [ ] Purple accent used sparingly (underlines, "Done" button)
- [ ] Text hierarchy clear (title2 bold for Focus, body for Reflection)
- [ ] Spacing consistent with design system (20, 18, 16, 12, 8, 6)

### Motion & Animation
- [ ] Underline animates smoothly with `Motion.easeOut`
- [ ] Sheet slides in/out with `Motion.easeInOut`
- [ ] Backdrop fades in/out with `Motion.easeIn`
- [ ] Drag feels responsive (elastic spring on release)
- [ ] No janky transitions or layout shifts

### Edge Cases
- [ ] Empty entry → shows "Add today's Focus" CTA
- [ ] Entry exists but no Focus → Reflection remains locked
- [ ] Entry exists with Focus → Reflection unlocks
- [ ] Editing beyond 30 minutes → auto-saves and locks
- [ ] Rapid toggle switching → no crashes or state corruption
- [ ] Keyboard appears → sheet adjusts height appropriately
- [ ] Orientation change → sheet repositions correctly (if supporting rotation)

---

## Known Limitations & TODOs

1. **Focus Editor:** `handleAddFocus()` currently prints; implement full Focus editor flow
2. **Persistence Strategy:** debounce may conflict with rapid toggling; consider revision if issues arise
3. **Tablet Layout:** sheet max height on iPad could be adaptive (60% instead of 78%)
4. **Haptics:** only lock-tap haptic implemented; consider success haptic on save
5. **Conflict Resolution:** no conflict handling if multiple devices edit simultaneously
6. **Empty Reflection CTA:** consider adding "Add Reflection" button in card when unlocked but empty

---

## Design Tokens Reference

From `Color+Theme.swift`:
- `background` — #16141A
- `cardSurface` — #1D1A22
- `cardSurfaceElevated` — #25232B
- `cardBorder` — #2A2630 @ 18%
- `primaryText` — #E8E6EA
- `secondaryText` — #BDB4C4
- `accentPurple` — #7E6EA8

From `Motion+Tokens.swift`:
- `fast` — 160ms
- `medium` — 300ms
- `elastic` — spring(response: 0.35, damping: 0.78)

---

## Preview Commands

Build and run in Xcode Simulator to test interactions:

```bash
# Open Xcode workspace
open OneFocus.xcodeproj

# Run in simulator (Command+R in Xcode)
# Preview individual components using Xcode Canvas (Command+Option+Enter)
```

Each component has multiple `#Preview` variants:
- `HeaderToggle`: unlocked, locked states
- `StatusLine`: remaining time, saved states
- `LockOverlay`: default, custom message
- `FloatingSheet`: interactive open/close demo
- `EditorSurface`: empty, with content, near limit
- `PrimaryCard`: empty, with Focus, with Reflection, locked
- `TodayViewContainer`: empty state, with Focus, with Reflection

---

## Architecture Notes

### State Boundaries
- **UI state** (`selection`, `isReflectionPresented`) → `TodayViewContainer`
- **Ephemeral draft** (`localDraft`, debounce timer) → `EditorSurface`
- **Model state** (`DailyEntry` fields) → SwiftData + `modelContext`
- **Business logic** (lock checks, time remaining) → `TodayViewModel`

### Side-Effect Flow
1. User taps toggle → `HeaderToggle` calls `onSelect` → `TodayViewContainer.handleToggle`
2. Container checks lock state via `TodayViewModel.isLocked(entry:)`
3. If unlocked, set `isReflectionPresented = true` → sheet animates in
4. User edits → `EditorSurface` debounces → calls `onSave` callback → `handleReflectionSave`
5. Container sets `entry.reflection` and `entry.savedAt`, saves `modelContext`

### Why This Is Lean
- Components have **no SwiftData dependencies** (except `PrimaryCard` for type safety)
- No `@Environment(\.modelContext)` in child components
- All persistence centralized in container
- Easy to test components in isolation with mock data
- Clear separation: presentation vs. orchestration vs. business logic

---

## Feedback & Iteration

This implementation is **complete and functional** but can be refined:

- **Animation polish:** add micro-spring on underline, subtle scale on card when sheet opens
- **Microcopy:** refine messaging for locked state, empty states
- **Keyboard shortcuts:** iPad support (Cmd+1 for Focus, Cmd+2 for Reflection, Esc to dismiss)
- **Gestures:** consider swipe-left/right on card to toggle modes
- **Themes:** extend `Color+Theme.swift` to support light mode or custom palettes

---

**Status:** ✅ Ready for integration and testing  
**Next Steps:** Replace `TodayView.swift` or add to navigation, run QA checklist, iterate on feedback.
