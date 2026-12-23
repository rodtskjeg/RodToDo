# Rebuild the to-do app on a working base

*Improvement report for rodtskjeg/to-do-app-flutter. Date: 2026-12-22. Based on a code audit of commit `f80e77a` (branch `docs/improvement-report`, level with `origin/master`), a market and UX review of leading to-do apps, and a review of Flutter practice as of December 2026.*

The app does not build today. On the installed toolchain (Flutter 3.47.9, Dart 3.13.7), `flutter pub get` fails because two unused dev dependencies, `hive_generator` and `build_runner`, need an SDK package that no longer exists, so `flutter analyze` and `flutter test` fail too. Behind that blocker sits a small, readable single-screen app of about 230 lines: add a task in a dialog, tick it off, swipe to delete. It stores tasks as untyped `[String, bool]` pairs in Hive, keeps all state in `setState`, ships the template counter test, and still says "Counter App" in the title bar. Leading apps (Todoist, TickTick, Things, Apple Reminders, Google Tasks) win on fast capture, a Today view, reminders and a calm, polished UI, while users complain most about paywalls, unreliable reminders and lock-in ([Zapier](https://zapier.com/blog/best-todo-list-apps/), [Unstar](https://unstar.app/blog/todoist-ticktick-things-3-microsoft-todo-apple-reminders-todo-apps-ranked-2026)). The best path for a portfolio app is to fix the build, adopt the layered architecture the Flutter team recommends, with a typed model and tests, then polish the core loop (capture, complete, undo) with a themed, accessible redesign before you add scope. Flutter 3.50 deprecated the bundled Material library in November 2026, so you should decide on the SDK upgrade before the Figma work starts ([Flutter 3.50 blog](https://flutter.dev/blog/whats-new-in-flutter-3-50)).

## Executive summary

**Current state**

- **It does not build.** `flutter pub get` ends with "version solving failed" because of `hive_generator ^2.0.1` and `build_runner ^2.4.15` (`pubspec.yaml:50-51`), which the code never uses.
- **One screen, three actions, no structure.** Add, toggle and swipe-delete work on an untyped `List` stored under one Hive key. There is no Task model, no edit, no reorder, no due dates and no error handling.
- **Zero working tests and no CI.** The only test is the Flutter template counter test, and it fails with `HiveError: Box not found`.
- **The UI is template-era.** Hardcoded yellow and orange colours, no dark theme, no accessibility labels, three colour pairs that fail WCAG AA contrast, and a "Counter App" title.
- **The repo does not present well.** No description, topics, license, screenshots or setup steps; platform IDs are still `com.example`.

**Top five improvements (value for effort)**

1. **Make it build and test green:** remove the two unused dev dependencies, replace the template test, fix the title and the obvious bugs (empty tasks, text overflow, undisposed controller).
2. **Introduce a typed `Task` model, a repository and a ViewModel** (the official MVVM pattern), with unit and widget tests, so you can change the UI without touching storage.
3. **Replace unmaintained `hive` 2.2.3** with `drift` or `hive_ce`, migrating the existing data.
4. **Polish the core loop:** quick-add sheet, swipe actions with an Undo snackbar plus a long-press alternative, edit, and a themed light/dark redesign that passes accessibility checks.
5. **Present it as a portfolio piece:** README with screenshots, MIT license, GitHub description and topics, and a CI workflow with badges.

## Current state: a working idea on a broken base

### Scorecard

| Area | Status | Key issue |
|---|---|---|
| Build and dependencies | Broken | `pub get` fails on Flutter 3.47.9; `hive` and `hive_flutter` have had no release since 2022 and 2021 |
| Code structure | Weak | All logic in one `StatefulWidget`; widgets in a `utils/` folder; file name typo |
| Data and persistence | Weak | Untyped `[title, done]` pairs read by index; no id, dates or order; no error handling |
| State management | Basic | `setState` only; persistence mixed into UI callbacks |
| Features | Minimal | Add, toggle, swipe-delete; no edit, undo, reorder, due dates, reminders or search |
| UI and theming | Template | Hardcoded `Colors.*`; no `ColorScheme`, no dark theme; "Counter App" title |
| Accessibility | Poor | No semantics or tooltips; swipe-only delete; contrast failures; breaks at large text |
| Tests and CI | None | Template counter test fails; no `.github/` workflows |
| Platform setup | Template | `com.example` IDs, default icons, debug-signed release, iOS target 12.0 |
| GitHub presentation | Minimal | Empty description, no topics, no license, 16-line README without screenshots |
| Security and privacy | Fine | No secrets in code or history; no network code; local unencrypted storage |

### Blocking issues

These stop the app from building, testing or launching on current tooling.

| Issue | Where | Fix |
|---|---|---|
| `flutter pub get` fails: "`So, because to_do_app depends on both hive_generator ^2.0.1 and build_runner ^2.4.15, version solving failed.`" The root cause is "`_macros from sdk doesn't exist`". Analyze and test fail at the same step. | `pubspec.yaml:50-51` | Delete both lines. Nothing in `lib/` uses `@HiveType` or generated parts. In a scratch copy without them, `pub get` succeeded and `flutter analyze` reported 3 infos, 0 errors. |
| The only test is the template "Counter increments smoke test". It throws `HiveError: Box not found` and looks for a counter text "0" that the app never shows. | `test/widget_test.dart:1-30` | Replace with real tests (see Core upgrade). |
| iOS deployment target is 12.0. Flutter 3.47 raised the minimum to iOS 15 ([Flutter 3.47 blog](https://flutter.dev/blog/whats-new-in-flutter-3-47)). **Unverified:** nobody ran an iOS build during the audit. | `ios/Runner.xcodeproj/project.pbxproj:349,475,526` | Raise to 15.0 and check UIScene adoption, which Xcode 27 builds require. |

One side effect to expect: the first successful `pub get` makes the Flutter tool rewrite `analysis_options.yaml` to exclude build and platform folders. Commit that change with the dependency fix.

### Important issues

These are real bugs or gaps a reviewer would notice.

| Issue | Where |
|---|---|
| Empty or whitespace-only tasks are saved without validation. | `lib/pages/home_page.dart:45-52` |
| Long titles overflow: a bare `Text` sits in a `Row` with no `Expanded`, so you get a RenderFlex overflow instead of wrapping. | `lib/utils/to_do_tile.dart:40-53` |
| The dialog content has a fixed `height: 120`, which overflows at large text sizes. | `lib/utils/dialo_box.dart:26-27` |
| The `TextEditingController` is never disposed, and Cancel does not clear it, so cancelled text reappears next time. | `lib/pages/home_page.dart:32-33, 64-66` |
| `Navigator.of(context).pop()` runs inside `setState`, and persistence runs outside it for add but inside it for toggle and delete. | `lib/pages/home_page.dart:46-51` vs `39-42`, `74-77` |
| Slidable tiles have no `key` and callbacks capture the list `index`, so slide state can stick to the wrong row after a delete. **Unverified:** known pitfall, not reproduced. | `lib/pages/home_page.dart:117-122` |
| Delete has no undo or confirmation and works only by swipe. | `lib/pages/home_page.dart:73-78`, `lib/utils/to_do_tile.dart:22-37` |
| Data is `List<dynamic>` read by magic index (`[0]` title, `[1]` done). Corrupt box contents would throw at runtime. | `lib/data/database.dart:3-20`, `lib/pages/home_page.dart:40,47,118-119` |
| No error handling around `Hive.initFlutter`, `openBox` or `put`; a storage failure crashes the app before the first frame. | `lib/main.dart:6-8`, `lib/data/database.dart:18` |
| AppBar says "Counter App". | `lib/pages/home_page.dart:83` |
| Contrast fails WCAG AA by the audit's own calculation: grey[600] done-text on yellow is about 3.8:1, white "Delete" on red about 3.7:1, orange checkbox on yellow about 1.8:1 (non-text needs 3:1). The yellow button on the yellow dialog has no visible edge. | `lib/utils/to_do_tile.dart:31-34, 47, 57, 62`; `lib/utils/my_button.dart:18` |
| The FAB has no tooltip, so screen readers announce only "button". No `Semantics` anywhere in `lib/`. | `lib/pages/home_page.dart:129-133` |
| No `darkTheme`, no `colorScheme`; widgets hardcode colours. | `lib/main.dart:18-32`, `lib/pages/home_page.dart:84` |
| Runtime storage relies on `hive` 2.2.3 (last release 30 Jun 2022) and `hive_flutter` 1.1.0 (20 Jun 2021). They still resolve on Dart 3.13, so the risk is future maintenance. | `pubspec.yaml` ([pub.dev hive](https://pub.dev/api/packages/hive), [hive_flutter](https://pub.dev/api/packages/hive_flutter)) |
| Release builds sign with the debug key; IDs are `com.example.to_do_app` and `com.example.toDoApp`. | `android/app/build.gradle.kts`, `ios/Runner.xcodeproj/project.pbxproj:371` |
| No LICENSE file, so the public code is all-rights-reserved and others have no permission to reuse it as the README's "starting point to learn" suggests. | repo root |

### Nice-to-have fixes

| Issue | Where |
|---|---|
| Dead field `List toDoList = [];` with a wrong comment; comments that describe the wrong thing (lines 16, 31). | `lib/pages/home_page.dart:16-17, 31-35` |
| Hive box fetched in two places; the seed-or-load decision sits in `initState` instead of the data layer. Seed data lives in memory until the first action. | `lib/pages/home_page.dart:17, 22-29`; `lib/data/database.dart:5-11` |
| Key strings `'toDoBox'` and `'TODOLIST'` repeated as literals. | `lib/main.dart:8`, `lib/data/database.dart:5,14,18`, `lib/pages/home_page.dart:17,24` |
| File name typo `dialo_box.dart`; `utils/` holds widgets; `MyButton` is a generic name. | `lib/utils/` |
| `ToDoTile` defaults `taskTitle` to seed text; loose callback types (`Function(bool?)?`) instead of `ValueChanged<bool?>` / `VoidCallback`; `onDelete` passes an unused context. | `lib/utils/to_do_tile.dart:7-16, 28-30` |
| The checkbox handler ignores its `value` and flips the flag instead. | `lib/pages/home_page.dart:38-40` |
| Enter does not save: no `onSubmitted`, `autofocus` or `textInputAction`. | `lib/utils/dialo_box.dart:32-44` |
| Code not run through `dart format`; 3 `sort_child_properties_last` infos. | `lib/pages/home_page.dart:93, 99, 117, 131`; `lib/utils/to_do_tile.dart:40` |
| All strings hardcoded in English; no `flutter_localizations` or ARB files. | `lib/` |
| Unused `cupertino_icons`; `flutter_slidable` 4.0.0 (latest 5.2.0); `flutter_lints` 5.0.0 (latest 6.0.0). | `pubspec.yaml` ([pub.dev flutter_slidable](https://pub.dev/api/packages/flutter_slidable)) |
| Web manifest and pubspec still say "A new Flutter project."; default Flutter launcher icons; raw "to_do_app" label on Android. | `web/manifest.json:2,8`, `pubspec.yaml:2`, `android/app/src/main/AndroidManifest.xml` |

## Leading apps win on fast capture and trust

The 2026 leaders have not changed much. Zapier's December 2026 roundup picks Todoist for power and simplicity, TickTick for its all-in-one calendar, Pomodoro and habits, Things for design, Apple Reminders and Google Tasks for being free and built in, and Any.do for its "My Day" view ([Zapier](https://zapier.com/blog/best-todo-list-apps/)). Zapier's criteria read like a spec for your app: **adding a task takes a couple of taps**, you get a few ways to organize (lists, tags, due dates), reminders arrive by notification or widget, and the interface stays clean. Zapier states that **AI features "were not a deciding factor"**. Things won Mac App of the Year at the 2026 App Store Awards on design alone ([Cultured Code](https://culturedcode.com/blog)), and reviewers credit its feel to "fluid animations" ([Lifestack](https://lifestack.ai/blog/things-3-review)).

The complaints point to where a small open-source app can compete. One-star and two-star reviews across the big apps repeat the same themes: **reminders that stop firing after OS updates, 30 to 120 second sync delays, natural-language input behind paywalls, and recurring-task bugs** ([Unstar](https://unstar.app/blog/todoist-ticktick-things-3-microsoft-todo-apple-reminders-todo-apps-ranked-2026)). Unstar sells review analysis and publishes no counts, so treat these themes as editorial. Successful open-source apps lean on the opposite promise: Super Productivity "does NOT actively collect any data" and needs no account ([F-Droid](https://f-droid.org/en/packages/com.superproductivity.superproductivity/)). New 2026 indie launches such as QuickList compete on minimalism and no signup ([Product Hunt](https://www.producthunt.com/products/quicklist-3/launches)).

| Pattern | Who does it | Evidence | Fit for this app |
|---|---|---|---|
| Capture in one or two taps, optional natural-language dates | Todoist, TickTick | [Zapier](https://zapier.com/blog/best-todo-list-apps/) | Core: quick-add sheet |
| Swipe actions with a visible Undo snackbar | Gmail (reference pattern) | [NN/g](https://www.nngroup.com/articles/contextual-swipe/) | Core: replaces confirm-less delete |
| Non-gesture alternative to swipe (long-press, menu) | Accessibility guidance | [LogRocket](https://blog.logrocket.com/ux-design/accessible-swipe-contextual-action-triggers), [Flutter docs](https://docs.flutter.dev/ui/accessibility) | Core: needed for screen readers |
| Today / My Day view | Any.do, Microsoft To Do, Things | [Zapier](https://zapier.com/blog/best-todo-list-apps/) | Feature: once tasks have dates |
| Home and lock screen widgets | TickTick, Things 3.24 | [MacRumors](https://macrumors.com/2026/09/14/things-3-updated-for-ios-27) | Later: medium effort |
| Free themes and app icons | Todoist (made free Nov 2026) | [Todoist changelog](https://www.todoist.com/help/articles/changelog-HD3jJAtLd) | Redesign: light/dark, dynamic colour |
| Tasks exposed to AI agents via MCP | Todoist, Any.do | [Todoist changelog](https://www.todoist.com/help/articles/changelog-HD3jJAtLd), [Zapier](https://zapier.com/blog/best-todo-list-apps/) | Optional: on-trend, not decisive |

Design language moved on as well. Google's Material 3 Expressive research (46 studies, more than 18,000 participants) found users **spotted key elements up to 4x faster**, but usability dropped when designs broke familiar patterns, and a "strong minority preferred calmer" versions ([Google Design](https://design.google/library/expressive-material-design-google-research)). Apple's Liquid Glass puts translucent controls above content ([Apple Newsroom](https://www.apple.com/newsroom/2025/06/apple-introduces-a-delightful-and-elegant-new-software-design/)). Flutter has no official widgets for either: the Expressive umbrella issue is still open with no component marked done ([flutter#168813](https://github.com/flutter/flutter/issues/168813)), and only community packages exist ([material_expressive](https://pub.dev/packages/material_expressive), [m3_expressive](https://pub.dev/packages/m3_expressive)).

## Recommended improvements, ranked by value for effort

Effort assumes one developer learning as they go. S means hours, M means a day or two, L means several days.

### Must-fix: make it build and run correctly

| # | Change | Effort | Why |
|---|---|---|---|
| 1 | Remove `hive_generator` and `build_runner` from `pubspec.yaml`; run `pub get`; commit the auto-updated `analysis_options.yaml` | S | Unblocks every other step |
| 2 | Change the AppBar title from "Counter App" to the app name | S | The first thing any reviewer sees |
| 3 | Delete the template test; add one smoke test that pumps the app with a temp-dir Hive (or a fake repository) | S | Gets `flutter test` green |
| 4 | Validate input (trim, reject empty), wrap the tile `Text` in `Expanded`, drop the fixed dialog height | S | Fixes the three crash-or-garbage bugs |
| 5 | Dispose the controller, clear it on Cancel, move `pop()` out of `setState`, add `ValueKey`s to tiles | S | Removes lifecycle and state bugs |
| 6 | Run `dart format` and `dart fix --apply`; resolve the 3 analyzer infos | S | Clean baseline before refactoring |
| 7 | Raise the iOS deployment target to 15.0 and run one Android and one iOS build | S-M | Confirms the app launches on current toolchains (not verified so far) |

### Core upgrade: architecture, persistence, tests

The official Flutter architecture guide strongly recommends **separate UI and data layers, MVVM (Views plus ViewModels), repositories as the source of truth, and dependency injection with `provider`**. It calls a domain layer unnecessary overhead for most apps and says state management "comes down to personal preference" ([Flutter architecture recommendations](https://docs.flutter.dev/app-architecture/recommendations)). For this app that maps to `TaskRepository` (storage) feeding a `TaskListViewModel` (`ChangeNotifier`) feeding the views.

| # | Change | Effort | Why |
|---|---|---|---|
| 8 | Add an immutable `Task` model: `id`, `title`, `done`, `createdAt`, `sortOrder`, with nullable `dueDate` and `note` reserved for later | S | Replaces magic indices; enables edit, reorder and undo by id |
| 9 | Add a `TaskRepository` interface with one storage implementation and an in-memory fake for tests | M | Moves Hive calls out of widgets (`home_page.dart:17`, `database.dart:5`) |
| 10 | Add `TaskListViewModel` (`ChangeNotifier`) provided with `provider`; views only read state and call methods | M | Follows the official guide; makes logic unit-testable |
| 11 | Replace `hive`/`hive_flutter` with `drift` or `hive_ce` (see Open decisions), with a one-time import of the old `TODOLIST` box | M | `hive_ce` 2.26.2 shipped on 22 Dec 2026 ([pub.dev](https://pub.dev/packages/hive_ce)); `drift` appears in the official database guide ([Choose a database](https://docs.flutter.dev/data-and-backend/persistence/choose-a-database)) |
| 12 | Catch and surface storage errors (startup error screen, failed-save snackbar) | S | Today a storage failure crashes the app |
| 13 | Tests: 5 to 15 unit tests on repository and ViewModel, 2 to 5 widget tests (add, toggle, delete with undo, empty state), plus `meetsGuideline` accessibility checks | M | The official guide expects unit tests for every repository and ViewModel and widget tests for views, using fakes ([architecture guide](https://docs.flutter.dev/app-architecture/recommendations)) |
| 14 | Theme through `ColorScheme.fromSeed` with light and dark variants; widgets read `Theme.of(context)` instead of `Colors.*` | S-M | Fixes contrast, dark mode and hardcoded colours in one step, and gives the Figma design tokens to map onto |
| 15 | Upgrade to Flutter 3.50 and migrate to `material_ui` (see Open decisions); bump `flutter_slidable` to 5.x and `flutter_lints` to 6.x | M | 3.50 deprecates bundled `material.dart`; `dart fix --apply --code=migrate_design_widgets` automates the import change ([Flutter 3.50 blog](https://flutter.dev/blog/whats-new-in-flutter-3-50)). Slidable 5.x breaking changes are unchecked. |
| 16 | Platform identity: real application ID, app label "To-Do" (or the chosen name), launcher icons via `flutter_launcher_icons`, a release signing config kept out of git | S-M | Removes template leftovers; needed for any APK you publish |

### Feature additions

The market review ranks features by value for effort for a solo Flutter developer. The list below keeps that order and adds the basics the audit found missing (edit, reorder, clear completed), which rank first because they cost little and every leading app has them.

| # | Feature | Value | Effort | Why |
|---|---|---|---|---|
| 17 | Edit a task (tap to open), clear completed, reorder by drag plus move up/down actions | High | S-M | Basic expectations the app lacks; move actions make reorder accessible |
| 18 | Undo snackbar for delete and complete; long-press menu as the non-gesture route | High | S | NN/g: make undo "highly salient" for frequent actions ([NN/g](https://www.nngroup.com/articles/contextual-swipe/)) |
| 19 | Quick-add bottom sheet with Enter-to-save and chips for date and priority | High | S-M | Fast capture is Zapier's first criterion ([Zapier](https://zapier.com/blog/best-todo-list-apps/)) |
| 20 | Micro-animations: animated check, list insert and remove; light haptics | High | S-M | Reviewers tie Things' quality to its motion ([Lifestack](https://lifestack.ai/blog/things-3-review)) |
| 21 | Due dates, a Today view with an Overdue section, friendly empty states | Med-High | M | Standard across the leaders |
| 22 | JSON export and import; "no account, works offline" stated in the README | Med | S-M | Answers lock-in and privacy complaints |
| 23 | Local reminders with recurrence, tested for DST and reboot | High | M-L | Failing reminders top the complaint list ([Unstar](https://unstar.app/blog/todoist-ticktick-things-3-microsoft-todo-apple-reminders-todo-apps-ranked-2026)); needs notification permissions |
| 24 | Natural-language dates ("tomorrow 5pm") | High | M | Paywalled in Todoist, so a differentiator |
| 25 | Android home-screen widget | Med-High | M | Expected in 2026; native code involved |
| 26 | Search, tags or multiple lists | Med | M | Useful once lists grow |
| Skip | Collaboration, cloud sync backend, calendar time-blocking, habits, Pomodoro, AI | Low for portfolio | L | Large scope; AI does not decide reviews |

### UX/UI redesign direction (inputs for Figma)

This section lists what the Figma file needs to cover. It does not pick a visual style; you choose that. The current look (yellow tiles on yellow-100, orange FAB) offers no tokens worth keeping, so treat the redesign as a fresh start on Material 3 theming.

**Screens and states to design**

| Screen or component | States to cover |
|---|---|
| Task list (home) | Empty (first run), a few tasks, a long list, mixed done and open, very long titles that wrap |
| Task row | Open, done, swiped (complete and delete actions), long-press menu open, focused (keyboard), with and without due date chip, overdue |
| Quick-add sheet | Empty, typing, validation error (empty title), with date and priority chips set |
| Task detail / edit | Title, note, due date, delete; unsaved-changes handling |
| Undo snackbar | After delete, after complete |
| Today view (if in scope) | Today, Overdue section, nothing due |
| Settings / About | Theme (system, light, dark), export and import, version, license link |
| Error states | Storage failed at startup; save failed |
| App icon and splash | Adaptive Android icon with monochrome variant, iOS icon light, dark and tinted |

**Patterns to design for**

Design the primary action as one obvious control (FAB or bottom input) that opens the quick-add sheet. Pair every swipe with a visible alternative: swipe right completes, swipe left deletes, both show Undo, and a long-press menu offers the same actions ([LogRocket](https://blog.logrocket.com/ux-design/accessible-swipe-contextual-action-triggers)). Show done tasks with more than colour (strike-through plus a checked icon), and mark priority and overdue with an icon or label as well as colour. Specify motion for check, insert, remove and reorder so the implementation has a reference.

**Style options for you to choose from** (not a recommendation)

| Direction | What it means in Flutter | Trade-off |
|---|---|---|
| Plain Material 3 | `ColorScheme.fromSeed`, optional Android dynamic colour, stock M3 components | Lowest risk; can look generic with the default purple seed |
| M3 Expressive-inspired | Larger primary actions, varied corner shapes, spring motion, built by hand on M3 | Matches Google's 2025-26 direction; no official Flutter widgets yet ([flutter#168813](https://github.com/flutter/flutter/issues/168813)) |
| Calm / minimal | One accent colour, generous whitespace, strong type hierarchy | Serves the "strong minority" who prefer calmer designs ([Google Design](https://design.google/library/expressive-material-design-google-research)) |

**Accessibility targets**

| Target | Value | How to check |
|---|---|---|
| Tap targets | At least 48x48 dp | `meetsGuideline(androidTapTargetGuideline)` and `iOSTapTargetGuideline` in widget tests |
| Text contrast | At least 4.5:1 for body text, 3:1 for icons, borders and checkbox states | `textContrastGuideline`; check every colour pair in Figma, light and dark |
| Labels | Every icon button labelled (FAB "Add task"); task row announces title and state | `labeledTapTargetGuideline`; TalkBack and VoiceOver pass |
| Text scale | Layout holds at 200% with no clipping or overflow | Widget test with a large `TextScaler`; Figma frames at large text |
| Gestures | Every swipe action also reachable without a gesture; reorder via move up/down | Manual screen-reader pass |
| Undo | Delete and complete undoable | Widget test |
| Colour independence | Status never shown by colour alone | Grayscale check in Figma |

Sources for the targets: [Flutter accessibility docs](https://docs.flutter.dev/ui/accessibility) (48x48 targets, 4.5:1 contrast, large text, undo). The `meetsGuideline` matcher names come from the research tool's general knowledge and are **unverified** against the API docs. The EU Accessibility Act covers apps since June 2025 via EN 301 549 (WCAG 2.1 AA) ([W3C WAI](https://www.w3.org/WAI/policies/european-union), [Level Access](https://www.levelaccess.com/compliance-overview/european-accessibility-act/)); its legal scope does not appear to reach a free hobby app (an inference), but meeting it reads well in a portfolio.

### GitHub presentation

The repo today has an empty description, no topics, no license, a 16-line README whose emoji lines render as loose paragraphs and which claims a "responsive" UI the code does not have, and six commits with messages like "done" (`README.md:1-16`, `gh repo view`). Reviewers rarely build the code, so screenshots and a downloadable APK carry most of the weight. The items below follow community convention; the research found no authoritative 2026 source for them.

| # | Change | Effort |
|---|---|---|
| 27 | Add an MIT `LICENSE` | S |
| 28 | Set the GitHub description (one line: what it is and the stack) and topics such as `flutter`, `dart`, `material-design`, `android`, `todo-app` | S |
| 29 | Rewrite the README: title and badges (CI, coverage, Flutter version, license), one-line pitch, light and dark screenshots or a GIF, features, architecture diagram, tech stack, getting started, testing, roadmap, license | M |
| 30 | Add `.github/workflows/ci.yml`: `subosito/flutter-action@v2`, then `flutter analyze`, `dart format --set-exit-if-changed .`, `flutter test --coverage`, coverage upload ([subosito/flutter-action](https://github.com/subosito/flutter-action)) | S-M |
| 31 | Tag-triggered release workflow that attaches a signed APK to GitHub Releases | M |
| 32 | Fix the web manifest and pubspec descriptions; from now on, write commit messages that describe the change | S |

## Open decisions for the owner

| Decision | Options | Recommendation | Why |
|---|---|---|---|
| Upgrade to Flutter 3.50 and `material_ui` now? | Stay on 3.47.9 / upgrade to 3.50 and migrate imports | **Upgrade, right after the must-fix step and before the redesign** | 3.50 deprecates bundled `material.dart`, and `flutter create` now uses `material_ui` by default ([Flutter 3.50 blog](https://flutter.dev/blog/whats-new-in-flutter-3-50)). Migrating a 230-line app costs little now and more after a redesign. The migration guide itself was not read, so expect small surprises. |
| Storage engine | `hive_ce` / `drift` / `shared_preferences` | **`drift` if you plan due dates, a Today view or search; `hive_ce` if the app stays a flat list** | `drift` gives typed queries, reactive streams, migrations and an in-memory DB for tests, and the official guide lists it ([Choose a database](https://docs.flutter.dev/data-and-backend/persistence/choose-a-database)). `hive_ce` is the smallest change from today's code. Avoid original `isar`: no stable release in about three years ([pub.dev isar](https://pub.dev/packages/isar)). |
| State management | `provider` + `ChangeNotifier` / Riverpod 3 / Bloc | **`provider` + `ChangeNotifier` (official MVVM)** | The official guide recommends it, it is the easiest to learn, and the same pattern can carry over to your other Flutter apps. Riverpod shows community skills but adds concepts; Bloc adds boilerplate a single screen does not need. Community opinion here conflicts ([startdebugging.net](https://startdebugging.net/2026/06/provider-vs-riverpod-vs-bloc-for-flutter-state-management-in-2026/)). |
| Scope for version 1 | Core polish only / add dates and Today / add reminders and widgets | **v1: must-fix, core upgrade, items 17-22. v2: reminders, natural-language dates, widget** | Reminders need permissions, background scheduling and careful tests; they deserve their own milestone. |
| Routing | `Navigator` / `go_router` | **Plain `Navigator` until you have three or more screens or deep links** | `go_router` is the official preference for most apps ([go_router](https://pub.dev/packages/go_router)), but list, edit and settings work fine without it. |
| M3 Expressive packages | Use a community package / hand-build the ideas / ignore | **Hand-build any Expressive ideas on standard M3** | Official support has no date ([flutter#168813](https://github.com/flutter/flutter/issues/168813)); community packages have unverified maintenance. |
| Platforms | Keep all six / Android + iOS / Android + iOS + web demo | **Android and iOS, plus web if you want a live demo link in the README** | The desktop folders are untouched template code you would have to maintain and test. Deleting them is reversible with `flutter create --platforms`. |
| Localization | English only / English + German | **Set up ARB files now with English; add German if you want** | Moving strings into ARB files costs little during the redesign and removes the hardcoded strings the audit found. |
| License | MIT / Apache-2.0 | **MIT** | Shortest and most common for portfolio projects; either works. |

## What this report could not verify

The audit did not run the app on a device or emulator, so the visual description and the overflow and Slidable bugs come from reading code. Nobody ran an Android or iOS build, so Gradle 8.10.2 and AGP compatibility and the iOS 12.0 target remain unchecked. The contrast ratios are the auditor's own calculations. The scratch-copy results (analyze with 3 infos, the test failure) used a modified `pubspec.yaml`. Breaking changes in `flutter_slidable` 5.x, the exact `material_ui` migration guide, and current versions of `flutter_launcher_icons`, `codecov-action` and `very_good_analysis` were not checked. Complaint themes about leading apps come from aggregators and editorial sources, not counted reviews.

## Conclusion

The gap between this app and a strong portfolio piece is smaller than the issue list suggests. Most problems trace back to one choice: UI widgets talking straight to an untyped Hive list. Once you add a `Task` model, a repository and a ViewModel, you can fix the bugs (index-based delete, missing undo, no error handling) as small, testable changes, and the redesign reduces to new screens on a theme. Keep the order: fix the build, upgrade the SDK, restructure with tests, then design and add features. Doing the Figma work before the SDK and architecture decisions would mean designing against a codebase you are about to replace.

## Sources

Code audit: local repository at commit `f80e77a`; commands `flutter pub get`, `flutter analyze`, `flutter test`, `flutter pub outdated`, `gh repo view rodtskjeg/to-do-app-flutter`, run on 2026-12-22.

Flutter and Dart
- Flutter 3.50 release blog: <https://flutter.dev/blog/whats-new-in-flutter-3-50>
- Flutter 3.47 release blog: <https://flutter.dev/blog/whats-new-in-flutter-3-47>
- Flutter release notes: <https://docs.flutter.dev/release/release-notes>
- Flutter "What's new": <https://docs.flutter.dev/release/whats-new>
- Flutter breaking changes: <https://docs.flutter.dev/release/breaking-changes>
- Dart language evolution: <https://dart.dev/resources/language/evolution>
- Flutter architecture recommendations: <https://docs.flutter.dev/app-architecture/recommendations>
- Choose a database: <https://docs.flutter.dev/data-and-backend/persistence/choose-a-database>
- Flutter accessibility: <https://docs.flutter.dev/ui/accessibility>
- Flutter MCP server and agent plugins: <https://docs.flutter.dev/ai/mcp-server>
- Decoupling Material and Cupertino (seen via search summary only): <https://flutter.dev/blog/decoupling-material-cupertino>
- M3 Expressive umbrella issue: <https://github.com/flutter/flutter/issues/168813>
- subosito/flutter-action: <https://github.com/subosito/flutter-action>

Packages (pub.dev)
- hive: <https://pub.dev/api/packages/hive>
- hive_flutter: <https://pub.dev/api/packages/hive_flutter>
- hive_generator: <https://pub.dev/api/packages/hive_generator>
- hive_ce: <https://pub.dev/packages/hive_ce>
- flutter_slidable: <https://pub.dev/api/packages/flutter_slidable>
- isar: <https://pub.dev/packages/isar>
- go_router: <https://pub.dev/packages/go_router>
- material_expressive: <https://pub.dev/packages/material_expressive>
- m3_expressive: <https://pub.dev/packages/m3_expressive>
- PowerSync, Flutter local database options: <https://powersync.com/blog/flutter-local-database-options>
- startdebugging.net, Provider vs Riverpod vs Bloc 2026: <https://startdebugging.net/2026/06/provider-vs-riverpod-vs-bloc-for-flutter-state-management-in-2026/>
- dev.to, Flutter state management in 2026: <https://dev.to/ishaquehassan/flutter-state-management-in-2026-a-decision-guide-for-production-apps-4b36>

Market and UX
- Zapier, best to-do list apps: <https://zapier.com/blog/best-todo-list-apps/>
- TechRadar, best to-do list apps: <https://www.techradar.com/best/best-todo-list-apps>
- Todoist 2026 changelog: <https://www.todoist.com/help/articles/changelog-HD3jJAtLd>
- Cultured Code blog: <https://culturedcode.com/blog>
- MacRumors, Things 3.24 for iOS 27: <https://macrumors.com/2026/09/14/things-3-updated-for-ios-27>
- MacRumors, Things 3.23 repeating to-dos: <https://macrumors.com/2026/08/19/things-3-23-brings-long-requested-overhaul-of-repeating-to-dos>
- Unstar, to-do apps ranked 2026: <https://unstar.app/blog/todoist-ticktick-things-3-microsoft-todo-apple-reminders-todo-apps-ranked-2026>
- Lifestack, Things 3 review: <https://lifestack.ai/blog/things-3-review>
- Capterra, TickTick reviews: <https://www.capterra.com/p/170641/TickTick/reviews/>
- QuickList on Product Hunt: <https://www.producthunt.com/products/quicklist-3/launches>
- Super Productivity on F-Droid: <https://f-droid.org/en/packages/com.superproductivity.superproductivity/>
- Tasks.org on Google Play: <https://play.google.com/store/apps/details?id=org.tasks>
- NN/g, contextual swipe: <https://www.nngroup.com/articles/contextual-swipe/>
- LogRocket, accessible swipe actions: <https://blog.logrocket.com/ux-design/accessible-swipe-contextual-action-triggers>
- Google Design, M3 Expressive research: <https://design.google/library/expressive-material-design-google-research>
- Apple Newsroom, Liquid Glass: <https://www.apple.com/newsroom/2025/06/apple-introduces-a-delightful-and-elegant-new-software-design/>

Accessibility regulation
- W3C WAI, EU policies: <https://www.w3.org/WAI/policies/european-union>
- Level Access, European Accessibility Act: <https://www.levelaccess.com/compliance-overview/european-accessibility-act/>
- BrowserStack, EN 301 549 v4.1.1: <https://www.browserstack.com/blog/what-en-301-549-v4-1-1-means-for-your-accessibility-strategy/>
