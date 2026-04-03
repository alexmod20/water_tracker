# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```bash
# Install dependencies
flutter pub get

# Run app
flutter run

# Code generation (required after modifying any @HiveType model)
flutter pub run build_runner build

# Watch mode for code generation during development
flutter pub run build_runner watch

# Analyze code
flutter analyze

# Run tests
flutter test

# Clean build artifacts
flutter clean
```

## Architecture

Flutter app using **feature-based Clean Architecture** with Riverpod state management.

```
lib/
├── main.dart          # Hive initialization, ProviderScope setup
├── app.dart           # MaterialApp.router with AquaFlow theme
├── core/
│   ├── constants/     # App-wide defaults (goal: 2500ml, presets, Hive keys)
│   ├── database/      # HiveService — static methods for all persistence
│   ├── notifications/ # NotificationService — schedule/cancel local notifications
│   ├── providers/     # Theme provider
│   ├── router/        # GoRouter with routes: /, /settings, /goal, /reminders, /history, /onboarding
│   ├── theme/         # AquaFlow design system (AppColors, Manrope font, M3 theme)
│   └── utils/         # Date formatting utilities
└── features/
    ├── home/          # Main dashboard — HomeController (Notifier), WaterEntry model
    ├── goal/          # Daily goal configuration screen
    ├── reminders/     # Notification settings — ReminderSettings model (wired to NotificationService)
    ├── history/       # Historical data & fl_chart visualizations; swipe-to-delete entries
    ├── settings/      # Settings screen (username, goal, reminders, presets); presets_screen
    └── onboarding/    # First-launch onboarding screen
```

**State management:** `HomeController extends Notifier<HomeState>` via `homeControllerProvider`. Each feature follows the domain/presentation split.

**Persistence:** Two Hive boxes — `water_entries` (WaterEntry objects, typeId: 0) and `settings` (goal, streak, reminder config). `HiveService` is the single access point for both.

**Navigation:** GoRouter declarative routing. All routes defined in `core/router/app_router.dart`.

**Design system:** Generated with Stitch and documented in [.stitch/DESIGN.md](.stitch/DESIGN.md). Primary color is Ocean Sky Blue (#2B8CEE), Manrope font via Google Fonts, 8px grid, 300ms ease-in-out animations.

## Code Generation

`water_entry.g.dart` and `reminder_settings.g.dart` are auto-generated — do not edit them manually. Run `build_runner build` after any changes to files annotated with `@HiveType` or `@HiveField`.

## Key Dependencies

| Package | Purpose |
|---|---|
| `flutter_riverpod` 3.2.1 | State management |
| `go_router` 17.1.0 | Navigation |
| `hive` + `hive_flutter` | Local NoSQL storage |
| `fl_chart` | History charts |
| `flutter_local_notifications` | Reminder notifications (dependency present, **not yet wired up**) |
| `google_fonts` | Manrope typeface |

## Known Gaps

These are intentional TODOs, not bugs to silently "fix":

- **No onboarding flow** — first-time experience is unclear. A 3-step wizard (set name → set goal → enable reminders) is planned.
- **Streak optimization** — streak is recalculated on every water add; should cache daily totals and recalculate only on date boundary crossing.
- **No notification deep-link** — tapping a notification should deep-link to the home screen via `context.go('/')`.
- **No boot receiver (Android)** — notifications are not rescheduled after device restart.

See `PRD.md` for full requirements, roadmap, and acceptance criteria.

## Workflow

When you need to work on a new feature, follow these steps:

 - Check if there are some file to commit, if yes commit them
 - Understand the requirements. Ask me if you need more information or there are some gaps in the requirements.
 - Plan the implementation. 
 - When you plan, check in Stitch project if is necessary to modify the interface or create a new screen. If yes the first step in the plan is to draw it using Stitch. After that, wait for my approval before proceeding with the implementation.
 - Before writing code, create a new branch and switch to it.
 - When the task is complete and I approve it, update the PRD.md file and CLAUDE.md file if is necessary.
 - To finish, create a pull request and switch back to the main branch.
 
