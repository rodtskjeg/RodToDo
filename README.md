<div align="center">

<img src="docs/images/icon.png" alt="RodToDo icon" width="80" height="80">

# RodToDo

A small offline to-do app for iPhone and Android, built with Flutter. Free to use as a template for your own.

[![CI](https://github.com/rodtskjeg/to-do-app-flutter/actions/workflows/ci.yml/badge.svg)](https://github.com/rodtskjeg/to-do-app-flutter/actions/workflows/ci.yml)
![Flutter 3.50](https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter&logoColor=white)
![Platforms](https://img.shields.io/badge/platforms-iOS%20%7C%20Android-555)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)

[Features](#features) · [Screenshots](#screenshots) · [Getting started](#getting-started) · [Make it your own](docs/CUSTOMISE.md) · [How it's built](#how-its-built) · [Tests](#tests)

<img src="docs/images/cover.jpg" alt="RodToDo in light and dark mode" width="100%">

</div>

RodToDo shows what is due today, what is coming up, and everything else. Tasks live in a SQLite database on your phone; RodToDo has no account and sends nothing to a server. The matte-glass design puts soft colour behind frosted cards, in a light and a dark theme. You can use it in English, German or Russian.

## Features

- **Three tabs.** Today shows overdue and due tasks with a progress bar. Upcoming groups tasks by day. Lists holds everything else.
- **Lists and sections.** Six colours, lists inside lists, favourites, and an archive that hides a list without losing it.
- **Sub-tasks, labels and priorities.** Break a task into steps, connect tasks across lists, and mark them low, medium or high.
- **Quick add that reads along.** Type “Call Anna tomorrow at 9 #Work @phone !high” and the app fills in date, time, list, label and priority. Works in English, German and Russian, and every detail also has a chip.
- **Times, deadlines and repeats.** Every day, every second Monday, the 31st, or three days after you last did it.
- **Reminders.** Notifications come from the phone itself, without a server.
- **Find and filter.** Search titles and notes, narrow down by date, priority, list and label, and save the search as a filter.
- **Your view.** Sort and group every list, show it as a board with columns to drag between, or open the calendar.
- **Change many at once.** Press and hold a task, choose Select, then complete, move, date, label or delete them together.
- **Swipe and undo.** Swipe right to complete, swipe left to delete. Completing, deleting and clearing finished tasks all offer Undo.
- **Edit in place.** Changes save as you make them, so the screen needs no Save button.
- **Your own order.** Press and hold to drag tasks in All tasks, or use Move up and Move down from the menu.
- **Export and import.** Share everything as a JSON file and restore them on another phone.
- **Accessible.** 48 px tap targets, screen reader actions for every row, WCAG contrast in both themes, and layouts that hold at 200% text size.

## Screenshots

<img src="docs/images/screens-light.jpg" alt="Today, Upcoming, Edit task and Settings in light mode" width="100%">
<img src="docs/images/screens-dark.jpg" alt="Today, Upcoming, Edit task and Settings in dark mode" width="100%">

We designed the app in Figma first: foundations, components, 24 screens in light and dark, and the app icon.

## Getting started

You need [FVM](https://fvm.app) and Xcode or Android Studio. The project pins Flutter 3.50.4 in `.fvmrc`.

```bash
git clone https://github.com/rodtskjeg/to-do-app-flutter.git
cd to-do-app-flutter
fvm install
fvm flutter pub get
fvm flutter run
```

To start with sample tasks, add `--dart-define=DEMO=true`:

```bash
fvm flutter run --dart-define=DEMO=true
```

> [!TIP]
> With `DEMO=true` you can also pass `--dart-define=SCREEN=upcoming` (or `lists`, `list`, `all`, `search`, `calendar`, `board`, `edit`, `settings`, `menu`) to open that screen at start. We took the screenshots above this way on the iOS simulator.

## How it's built

```mermaid
flowchart LR
  UI["Screens and widgets<br/>lib/ui"] --> VM["TaskListViewModel<br/>ChangeNotifier"]
  VM --> Repo["TaskRepository<br/>interface"]
  Repo --> Drift["DriftTaskRepository<br/>SQLite via drift"]
  UI --> Settings["SettingsController<br/>shared_preferences"]
```

| Layer | What it does | Where |
|---|---|---|
| Domain | `Task`, `TaskList`, `Section` and `Label`, plain immutable classes | `lib/domain` |
| Data | SQLite tables with drift, the repository, the JSON export format, settings storage | `lib/data` |
| View model | Views, ordering, undo, import and export. Reports storage errors without crashing | `lib/ui/tasks` |
| UI | Material widgets themed with `RodColors`, a `ThemeExtension` that holds the Figma tokens | `lib/ui` |

| Part | Choice |
|---|---|
| State | `provider` with `ChangeNotifier` (MVVM) |
| Storage | `drift` (SQLite) |
| Settings | `shared_preferences` |
| Reminders | `flutter_local_notifications` |
| Translations | ARB files and `gen-l10n` (`lib/l10n`) |
| Font | Inter, bundled under the SIL Open Font License |

After you change the database schema, regenerate the drift code:

```bash
fvm dart run build_runner build
```

## Tests

```bash
fvm flutter analyze
fvm flutter test
```

The suite covers:
- **Storage:** the drift repository against an in-memory database, the upgrades from older database versions, and the JSON format.
- **Dates:** repeat rules and typed text in three languages.
- **View model:** tested with a fake repository.
- **Widgets:** every user flow, plus accessibility checks (tap targets, labels, contrast) in light and dark, at 200% text size, and in German and Russian.

CI runs format, analyze and tests on every pull request.

> [!NOTE]
> RodToDo targets iOS 15+ and Android 7+ (API 24). There is no web or desktop build.

## Roadmap

- Times, recurring tasks and reminders
- Search, saved filters, board and calendar
- Goals, templates and home-screen widgets
