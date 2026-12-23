<div align="center">

<img src="docs/images/icon.png" alt="RodToDo icon" width="80" height="80">

# RodToDo

A small offline to-do app for iPhone and Android, built with Flutter. Free to use as a template for your own.

[![CI](https://github.com/rodtskjeg/to-do-app-flutter/actions/workflows/ci.yml/badge.svg)](https://github.com/rodtskjeg/to-do-app-flutter/actions/workflows/ci.yml)
![Flutter 3.50](https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter&logoColor=white)
![Platforms](https://img.shields.io/badge/platforms-iOS%20%7C%20Android-555)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)

[Download](#download) · [Features](#features) · [Screenshots](#screenshots) · [Getting started](#getting-started) · [Make it your own](docs/CUSTOMISE.md) · [How it's built](#how-its-built) · [Tests](#tests)

<img src="docs/images/cover.jpg" alt="RodToDo in light and dark mode" width="100%">

</div>

RodToDo shows what is due today, what is coming up, and everything else. Tasks live in a SQLite database on your phone; RodToDo has no account and sends nothing to a server. The matte-glass design puts soft colour behind frosted cards, in a light and a dark theme. You can use it in English, German or Russian.

## Download

**Android 7 or newer:** open the [latest release](https://github.com/rodtskjeg/RodToDo/releases/latest) on your phone, download the APK and tap it. Android asks once whether your browser may install apps.

**iPhone:** Apple only allows installs through the App Store or TestFlight, and RodToDo is not there yet. You can [build it yourself](#getting-started) with Xcode.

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
- **Goals and history.** Set a daily goal, see the last seven days, and look up what you finished and when.
- **Comments and files.** Add remarks, photos and documents to a task.
- **Templates.** Start a list from a trip, an event or a weekly review, or save your own list as a template.
- **Home-screen widget.** Today's tasks at a glance on Android and iPhone.
- **Five more colours.** Choose the accent colour in the settings.
- **Swipe and undo.** Swipe right to complete and left to delete, or choose other actions. Completing, deleting and clearing finished tasks all offer Undo.
- **Edit in place.** Changes save as you make them, so the screen needs no Save button.
- **Your own order.** Press and hold to drag tasks in All tasks, or use Move up and Move down from the menu.
- **Backups, export and import.** The app keeps seven daily backups on the phone. To move to another phone, share everything as a JSON file; attached files are not part of it.
- **Accessible.** 48 px tap targets, screen reader actions for every row, WCAG contrast in both themes, and layouts that hold at 200% text size.

## Screenshots

<img src="docs/images/screens-light.jpg" alt="Today, a list as a board, the calendar and progress in light mode" width="100%">
<img src="docs/images/screens-dark.jpg" alt="Lists, search, a task and settings in dark mode" width="100%">

The first screens, the components and the icon were designed in Figma. Later screens reuse those components.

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
> With `DEMO=true` you can also pass `--dart-define=SCREEN=upcoming` (or `lists`, `list`, `all`, `search`, `calendar`, `board`, `edit`, `settings`, `menu`, `progress`, `templates`) to open that screen at start. We took the screenshots above this way on the iOS simulator.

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
| Home-screen widget | `home_widget`, with Kotlin and SwiftUI views |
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
