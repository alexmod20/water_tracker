# Product Requirements Document — AquaFlow Water Tracker

**Version:** 1.0
**Date:** 2026-03-30
**Platform:** iOS & Android (Flutter)

---

## 1. Product Overview

### 1.1 Purpose

AquaFlow is a personal daily hydration tracking app that helps users build and maintain healthy water intake habits through frictionless logging, visual feedback, streak motivation, and intelligent reminders.

### 1.2 Target Users

- Health-conscious individuals tracking daily fluid intake
- Users recovering from illness or managing medical conditions requiring fluid monitoring
- Fitness enthusiasts tracking hydration alongside workouts
- Anyone looking to build a consistent water-drinking habit

### 1.3 Core Value Proposition

- Immediate, satisfying feedback loop (log water → animated progress ring fills)
- Streak-based habit reinforcement with consecutive day tracking
- Effortless logging via quick-add presets (one tap to log)
- Contextual history via Day / Week / Month views

---

## 2. Current Implementation Status

### 2.1 Functional Features (v0.1)

| Feature | Status | Notes |
|---|---|---|
| Animated water progress ring | ✅ Implemented | Wave fill animation, 1200ms ease-out |
| Quick-add presets (250/500/750ml) | ✅ Implemented | 3 preset chips + custom dialog |
| Custom water amount input | ✅ Implemented | Dialog with number input |
| Streak tracking | ✅ Implemented | Loops back 365 days |
| History screen (Day/Week/Month) | ✅ Implemented | Bar charts via fl_chart |
| Daily goal persistence | ✅ Implemented | Saved in Hive, default 2500ml |
| Goal configuration screen | ✅ Implemented | Slider + manual input, 500–5000ml |
| Reminder settings screen | ✅ Implemented | UI complete, save to Hive |
| Time-of-day greeting | ✅ Implemented | Good Morning/Afternoon/Evening |
| AquaFlow design system | ✅ Implemented | Ocean Sky Blue, Manrope font, M3 |

### 2.2 Critical Gaps (Must Fix)

| Gap | Impact | Priority |
|---|---|---|
| No navigation to Goal or Reminders screens | Users cannot change goal or enable reminders | P0 |
| Notifications not implemented despite dependency | Core advertised feature non-functional | P0 |
| No entry deletion or undo | Users cannot correct mistakes | P1 |
| Username "Alex" hardcoded | Breaks personalization | P1 |
| Custom amount dialog: no input validation | Can log 0ml or negative amounts | P1 |
| Streak calculation runs on every water add | Performance degrades with large datasets | P2 |
| No onboarding flow | First-time experience unclear | P2 |

---

## 3. User Stories

### 3.1 Core Tracking

**US-01 — Log Water (Preset)**
As a user, I want to tap a preset amount (Glass / Bottle / Large Bottle) and confirm it in one tap, so that logging water is effortless.
*Acceptance:* Entry appears in today's log immediately; progress ring animates to new fill level.

**US-02 — Log Water (Custom)**
As a user, I want to enter an arbitrary amount (e.g. 180ml for my coffee mug), so that I am not limited to presets.
*Acceptance:* Custom dialog validates input ≥ 50ml and ≤ 2000ml. Entry labeled "Custom."

**US-03 — View Daily Progress**
As a user, I want to see my current intake vs. my goal at a glance, so that I know whether I am on track.
*Acceptance:* Progress ring shows real-time percentage. Stats row shows streak and recent entries.

**US-04 — Delete an Entry**
As a user, I want to delete a water entry I logged by mistake, so that my data stays accurate.
*Acceptance:* Swipe-to-delete in the today's log list with undo SnackBar (5s window).

### 3.2 Goal & Settings

**US-05 — Set Daily Goal**
As a user, I want to set my personal daily water goal (500–5000ml), so that the app targets my specific needs.
*Acceptance:* Goal screen accessible from home. Slider + manual input. Saves immediately. Progress ring recalculates.

**US-06 — Set User Name**
As a user, I want to enter my name so the greeting feels personal, not generic.
*Acceptance:* Name configurable in settings. Persisted in Hive. Shown in home greeting.

### 3.3 Reminders

**US-07 — Enable Hydration Reminders**
As a user, I want to receive periodic push notifications reminding me to drink water during my waking hours, so that I don't forget throughout the day.
*Acceptance:* Toggle enables recurring local notifications at selected interval. No notifications sent outside wake-up/bedtime window.

**US-08 — Configure Reminder Interval**
As a user, I want to choose how often reminders fire (30min / 1h / 1.5h / 2h / custom), so that reminders match my daily rhythm.
*Acceptance:* Frequency saved to Hive. Notification scheduler updated on save.

**US-09 — Set Sleep Window**
As a user, I want to define my wake-up and bedtime so reminders only arrive during waking hours.
*Acceptance:* TimePicker for both times. Default 07:00 wake / 22:00 bed. No notification fires between bedTime and wakeUpTime.

### 3.4 History & Insights

**US-10 — View Day History**
As a user, I want to see all entries I logged today with timestamps and amounts, so that I can review my intake pattern.
*Acceptance:* Day tab shows list of WaterEntry tiles ordered newest first.

**US-11 — View Weekly Bar Chart**
As a user, I want to see a bar chart of my daily intake over the last 7 days, so that I can spot trends.
*Acceptance:* Bars colored green if goal met, blue otherwise. Goal line shown as dashed horizontal rule. Weekly average displayed.

**US-12 — View Monthly Summary**
As a user, I want to see weekly averages over the last 30 days and a count of goal-met days, so that I can assess my monthly habits.
*Acceptance:* 4 bars (one per week). Stats show Avg/Day and "Goals Hit: X / 30."

### 3.5 Habit Motivation

**US-13 — Streak Tracking**
As a user, I want to see how many consecutive days I have met my daily goal, so that I am motivated to maintain my streak.
*Acceptance:* Streak badge shows current count. Resets to 0 if goal not met today. Increments once per day goal is met.

---

## 4. Functional Requirements

### 4.1 Home Screen

| ID | Requirement |
|---|---|
| H-01 | Display animated wave progress ring (260px) showing current ml / goal ml |
| H-02 | Greeting adapts to time of day and shows configurable user name |
| H-03 | Settings icon button (top-left or top-right) navigates to Settings screen |
| H-04 | History icon button navigates to History screen |
| H-05 | Streak badge shows current streak count |
| H-06 | Quick-add section shows exactly 3 preset cards; selected card visually highlighted |
| H-07 | Confirm button shows selected amount and triggers water addition on tap |
| H-08 | "Add Custom Amount" button opens input dialog |
| H-09 | Custom dialog validates: integer, min 50ml, max 2000ml |
| H-10 | Progress ring fill animates on every water addition (1200ms easeOutCubic) |
| H-11 | Daily summary card shows last 3 entries (timestamp + amount) |

### 4.2 Goal Screen

| ID | Requirement |
|---|---|
| G-01 | Accessible from home screen via settings/navigation |
| G-02 | Slider range 500–5000ml with 50ml step |
| G-03 | Manual text field syncs bidirectionally with slider |
| G-04 | Manual input clamped to [500, 5000]; non-numeric input ignored |
| G-05 | Save updates Hive and refreshes HomeController |
| G-06 | Success SnackBar shown after save |

### 4.3 Reminders Screen

| ID | Requirement |
|---|---|
| R-01 | Accessible from home screen via settings/navigation |
| R-02 | Master toggle enables/disables all notifications |
| R-03 | Frequency chips: 30, 60, 90, 120 min + Custom |
| R-04 | Custom selector: hours (0–4) + minutes (0, 15, 30, 45) dropdowns |
| R-05 | Wake-up and bedtime pickers use native TimePicker |
| R-06 | Save creates scheduled local notifications if enabled |
| R-07 | Save cancels all scheduled notifications if disabled |
| R-08 | No notification fires outside wake-up/bedtime window |

### 4.4 Notification System

| ID | Requirement |
|---|---|
| N-01 | Use `flutter_local_notifications` (already in pubspec) |
| N-02 | Request notification permission on first enable |
| N-03 | Notification title: "Time to hydrate! 💧" |
| N-04 | Notification body: shows current progress toward goal (e.g., "You've had 1.2 L — you're 48% there!") |
| N-05 | Tapping notification deep-links to home screen |
| N-06 | Notifications rescheduled after device restart (via boot receiver on Android) |
| N-07 | Cancel all notifications when app is uninstalled (handled by OS) |

### 4.5 History Screen

| ID | Requirement |
|---|---|
| Hi-01 | Three tabs: Day, Week (default), Month |
| Hi-02 | Day tab: list of WaterEntry tiles with swipe-to-delete |
| Hi-03 | Week tab: 7-day bar chart, goal line, weekly average card |
| Hi-04 | Month tab: 4-week bar chart, monthly average, goals-hit count |
| Hi-05 | Bar chart Y-axis max = max(goalMl × 1.2, maxDailyTotal × 1.2) |
| Hi-06 | Empty state messaging for screens with no data |

### 4.6 Settings Screen (New)

| ID | Requirement |
|---|---|
| S-01 | Accessible via settings icon on home screen |
| S-02 | Sections: Profile, Goal, Reminders, Data |
| S-03 | Profile section: editable user name field |
| S-04 | Goal section: tappable row navigates to Goal screen |
| S-05 | Reminders section: tappable row navigates to Reminders screen |
| S-06 | Data section: "Clear All Data" destructive action with confirmation dialog |

### 4.7 Entry Management

| ID | Requirement |
|---|---|
| E-01 | Swipe-to-delete on entry tiles in Day tab of History |
| E-02 | Undo SnackBar appears for 5 seconds after deletion |
| E-03 | Deleting last entry of a goal-met day recalculates streak |
| E-04 | No edit functionality required (delete + re-add is sufficient) |

---

## 5. Non-Functional Requirements

### 5.1 Performance

| ID | Requirement |
|---|---|
| P-01 | Progress ring animation must run at 60fps on mid-range devices |
| P-02 | Streak calculation must not block UI thread; run in Isolate if > 100ms |
| P-03 | Home screen must reach interactive state within 500ms of cold launch |
| P-04 | Hive reads for today's entries must complete within 50ms |

### 5.2 Data & Privacy

| ID | Requirement |
|---|---|
| D-01 | All data stored locally; no network requests made |
| D-02 | No analytics SDK; no user data transmitted |
| D-03 | App functions fully offline |

### 5.3 Accessibility

| ID | Requirement |
|---|---|
| A-01 | All interactive elements have semantic labels for screen readers |
| A-02 | Minimum tap target size 48×48 dp (Material guideline) |
| A-03 | Color is never the sole differentiator (patterns/labels accompany color-coded bars) |

### 5.4 Compatibility

| ID | Requirement |
|---|---|
| C-01 | iOS 14+ |
| C-02 | Android API 21+ (Android 5.0) |
| C-03 | Tested on screen sizes: 375px (SE) to 430px (Pro Max) wide |

---

## 6. Data Models

### 6.1 WaterEntry (existing, Hive typeId: 0)

| Field | Type | Notes |
|---|---|---|
| amountMl | int | Must be > 0 |
| timestamp | DateTime | UTC stored, displayed in device locale |
| label | String | e.g. "Glass", "Bottle", "Custom" |
| icon | String | e.g. "glass", "drop", "bottle", "custom" |

### 6.2 ReminderSettings (existing, Hive typeId: 1)

| Field | Type | Notes |
|---|---|---|
| intervalMinutes | int | Total minutes between notifications |
| wakeUpTime | String | "HH:MM" 24h format |
| bedTime | String | "HH:MM" 24h format |
| isEnabled | bool | Master toggle |

### 6.3 UserSettings (new, Hive settings box)

| Key | Type | Default |
|---|---|---|
| `user_name` | String | "You" |
| `daily_goal` | int | 2500 |
| `streak_count` | int | 0 |
| `last_active_date` | String | "" |
| `reminder_settings` | ReminderSettings | disabled, 60min, 07:00–22:00 |

---

## 7. Navigation & Information Architecture

### 7.1 Route Map

```
HomeScreen (/)
├── [Settings icon] → SettingsScreen (/settings)
│   ├── [Goal row] → GoalScreen (/goal)
│   └── [Reminders row] → RemindersScreen (/reminders)
└── [History icon] → HistoryScreen (/history)
                      ├── Day Tab
                      ├── Week Tab (default)
                      └── Month Tab
```

### 7.2 Navigation Rules

- All sub-screens use back-arrow to pop (no bottom nav needed at current scope)
- GoRouter `push` used for all navigation (preserves back stack)
- Deep link from notification → `context.go('/')` (home, not push)

---

## 8. Design & UX Guidelines

Refer to [.stitch/DESIGN.md](.stitch/DESIGN.md) for full design token specification. Key constraints for new features:

- **Primary action color:** Ocean Sky Blue `#2B8CEE` (buttons, active states, progress)
- **Success / streak / goal-met:** Fresh Mint Green `#34D399`
- **Warning / reminders / partial:** Warm Sunset Amber `#F59E0B`
- **Destructive:** Coral Alert `#EF4444` (delete actions only)
- **Typography:** Manrope exclusively; numeric displays in ExtraBold (800) at large scale
- **Spacing:** 8px base unit; 24px page margins; 16px card gaps
- **Corner radius:** 12px cards, 24px bottom sheets, pill (stadium) for buttons
- **Animations:** 300ms ease-in-out default; 1200ms easeOutCubic for progress ring fill; spring curves for water effects

---

## 9. Roadmap

### Phase 1 — Foundation Fixes (P0 / P1)

1. **Settings navigation** — add settings icon to home `AppBar`; create `SettingsScreen` linking to Goal and Reminders
2. **Implement notifications** — wire `flutter_local_notifications` to `ReminderSettings`; schedule/cancel on toggle
3. **Entry deletion** — swipe-to-delete in History Day tab with undo
4. **Input validation** — enforce min/max on custom water dialog; show error text
5. **User name** — add `user_name` to Hive settings; editable in Settings screen; displayed in greeting

### Phase 2 — Quality & Completeness (P2)

1. **Onboarding** — 3-step wizard on first launch: set name → set goal → enable reminders
2. **Streak optimization** — cache daily totals in Hive; recalculate only on date boundary crossing
3. **App icon + splash** — custom AquaFlow branding (water drop logo)
4. **Quick-add customization** — let users choose their 3 preset amounts
5. **Accessibility pass** — semantic labels, minimum tap targets

### Phase 3 — Growth Features (P3)

1. **Data export** — export history as CSV from Settings
2. **iCloud / Google Drive backup** — opt-in sync of Hive boxes
3. **Dark mode** — AquaFlow dark palette (deep navy canvas, same blue accents)
4. **Widget** — iOS/Android home screen widget showing daily progress
5. **Units** — toggle between ml and fl oz
6. **Achievements** — milestone badges (7-day streak, first goal met, 10L total, etc.)

---

## 10. Open Questions

| # | Question | Owner | Decision Needed By |
|---|---|---|---|
| 1 | Should reminder notifications include a quick-add action button (e.g. "Log 250ml") directly from the notification shade? | Product | Phase 1 |
| 2 | Should streak reset at midnight regardless of time zone, or be based on calendar day in user's local time? | Engineering | Phase 1 |
| 3 | Should deleted entries be soft-deleted (hidden, recoverable) or hard-deleted from Hive? | Product | Phase 1 |
| 4 | Is cloud sync in scope, or will local-only remain the privacy-first stance permanently? | Product | Phase 3 |
| 5 | What is the correct Application ID? Currently `com.example.water_tracker` — needs a real bundle ID before App Store submission. | Product/Eng | Pre-submission |

---

## 11. Acceptance Criteria Summary

A release is shippable when all of the following are true:

- [ ] User can navigate to Goal screen and Reminders screen from home
- [ ] Setting and saving a goal updates the progress ring immediately
- [ ] Enabling reminders schedules local notifications within the waking window
- [ ] Disabling reminders cancels all pending notifications
- [ ] Users can delete a logged entry; streak recalculates correctly
- [ ] Custom water amount dialog rejects values < 50ml or > 2000ml
- [ ] User name is configurable and appears in greeting
- [ ] History Day / Week / Month tabs display correct aggregated data
- [ ] App launches cold in < 500ms on a mid-range 2023 Android device
- [ ] No crashes on first install (no prior Hive data)
