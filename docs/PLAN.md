# RodToDo: plan for v1

*Plan for RodToDo (repo rodtskjeg/to-do-app-flutter), 2026-12-22. Approved 2026-12-22. Based on [IMPROVEMENT_REPORT.md](IMPROVEMENT_REPORT.md). Item numbers (#1 to #32) refer to that report.*

## Goal

You turn a broken single-screen tutorial into a small, polished to-do app that builds on current Flutter, has tests and CI, follows the official Flutter architecture, and looks good in screenshots on GitHub.

v1 ships: a working build, a typed data layer with tests, a Figma-designed light and dark UI, edit, reorder, undo, quick-add, due dates with a Today view, JSON export, and a proper README.

v2 (later, not in this plan): reminders, natural-language dates, home-screen widget, search and tags.

## Order of work

| Step | What | Output | Your approval |
|---|---|---|---|
| 1 | This plan | `docs/PLAN.md` + PDF | Needed before step 2 |
| 2 | Figma design | One Figma file in RodtSkjeg Team | Needed before step 3 |
| 3 | Implementation, phases A to D below | Four pull requests into `master` | You review each PR |
| 4 | GitHub presentation, phase E | README, description, topics, license, CI | You review the PR |

Each phase gets its own branch and pull request, so you can review small changes. I commit and push only when you say so.

## Decisions

### Taken from the report's recommendations

| Topic | Decision | Reason in one line |
|---|---|---|
| Flutter version | Flutter 3.50 with `material_ui` | 3.50 deprecates the bundled Material library; migrating 230 lines costs little now |
| State management | `provider` + `ChangeNotifier` (MVVM) | Official Flutter recommendation, easiest to learn |
| Storage | `drift` (SQLite) | v1 has due dates and a Today view, which need queries |
| Old data | One-time import from the old Hive box, then drop `hive` | Keeps tasks of anyone who installed the old version |
| Routing | Plain `Navigator` | Three screens do not need `go_router` |
| Platforms | Android, iOS, web demo; remove desktop folders | Desktop folders are untested template code |
| Strings | ARB files (`flutter_localizations`) | Removes hardcoded strings during the redesign |
| License | MIT | Short and common for portfolio projects |
| Expressive design | Build any Expressive ideas by hand on Material 3 | No official Flutter widgets; community packages unverified |

### Decided by you (2026-12-22)

| Topic | Decision |
|---|---|
| App name | **RodToDo** |
| Visual style | Matte glass: frosted, mostly opaque surfaces, soft blur, no lens effects. Light mode = sample A "Frost" (cool white, blue accent `#2F5BEA`); dark mode = sample B "Graphite" (graphite, mint accent `#7FD6B5`). Inter in both modes (Cyrillic support). Samples: Figma file "RodTo – style samples" |
| Languages | English, Russian, German (three ARB files) |
| Flutter 3.50 | Installed with FVM and pinned for this project only; the global SDK stays on 3.47.9 |
| Application ID | `io.github.rodtskjeg.rodtodo` (default; tell me if you want another) |

## Step 2: Figma design

One file, "RodToDo v1", in RodtSkjeg Team. I build it with the `figma-use`, `figma-generate-library` and `figma-generate-design` skills and check the visual direction against `ui-ux-pro-max` and `frontend-design`.

| Figma page | Content |
|---|---|
| Cover | App name, style direction, version |
| Foundations | Colour tokens (light and dark), type scale, spacing, corner radius, elevation, motion specs; tokens as Figma variables so they map 1:1 to the Flutter `ColorScheme` and `ThemeExtension` |
| Components | Task row (open, done, overdue, with date chip, swiped, long-press menu, focused), quick-add sheet, chips, FAB, undo snackbar, empty state, dialogs |
| Screens | Task list (empty, few, long list, long titles), Today view (today, overdue, nothing due), edit task, settings and about, error states; each in light and dark |
| Large text | Key screens at 200% text scale |
| Flows | Prototype links for add, complete with undo, delete with undo, edit, reorder |
| App icon | Adaptive Android icon with monochrome layer, iOS light, dark and tinted |

Accessibility in the design: contrast of at least 4.5:1 for text and 3:1 for icons and borders, checked for every colour pair in both themes; tap targets of at least 48x48 dp; done, priority and overdue shown with an icon or text as well as colour.

Your seat in RodtSkjeg Team is "View". If Figma limits the MCP calls, you need to switch your seat to Full in the team settings.

## Step 3: implementation

Rules for every phase: write a failing test first where it makes sense, keep the diff focused, and finish with `dart format`, `flutter analyze` (0 issues), `flutter test` (all green) and a debug build.

### Phase A: make it build and fix the bugs

Branch `fix/build-and-core-bugs`. Report items #1 to #7.

1. Remove `hive_generator` and `build_runner`; commit the regenerated `analysis_options.yaml`.
2. Replace the template test with a smoke test that starts the app on a temporary Hive directory.
3. Fix the title, reject empty tasks, wrap long titles, drop the fixed dialog height.
4. Dispose the text controller, clear it on Cancel, move `pop()` out of `setState`, add `ValueKey`s to rows.
5. Run `dart format` and `dart fix --apply`.
6. Raise the iOS target to 15.0, set the application ID and app label.
7. Run one Android and one iOS debug build.

Done when: the app builds on Flutter 3.47.9, analyze shows 0 issues, tests pass.

### Phase B: Flutter 3.50 and new architecture

Branch `refactor/architecture`. Report items #8 to #15.

1. Install FVM, pin Flutter 3.50 in `.fvmrc`, add `.fvm/` to `.gitignore`; run `dart fix --apply --code=migrate_design_widgets`; bump `flutter_lints` to 6.
2. Add the `Task` model (`id`, `title`, `done`, `createdAt`, `sortOrder`, `dueDate`, `note`).
3. Add `TaskRepository` with a `drift` implementation and an in-memory fake for tests.
4. Import the old Hive `TODOLIST` box once, then remove `hive` and `hive_flutter`.
5. Add `TaskListViewModel` and wire it with `provider`; the current screen keeps its look but only talks to the ViewModel.
6. Show storage errors (startup error screen, failed-save snackbar).
7. Tests: unit tests for repository, ViewModel and migration; widget tests for add, toggle and delete.

Done when: the app behaves as before on the new base, and tests cover repository and ViewModel.

### Phase C: redesign from Figma

Branch `feat/redesign`. Report items #14, #16, #20.

1. Build the theme from the Figma tokens: light and dark `ColorScheme`, text theme, `ThemeExtension` for custom tokens.
2. Rebuild the list, row, quick-add sheet, empty and error states as in Figma (`figma-design-to-code` skill).
3. Add the animations from the motion specs and light haptics.
4. Generate launcher icons and the splash screen from the Figma icon.
5. Widget tests with `meetsGuideline` checks for tap targets, labels and contrast; one test at 200% text scale.

### Phase D: v1 features

Branch `feat/v1-features`. Report items #17 to #22.

1. Edit a task, clear completed, reorder by drag plus move up and down actions.
2. Undo snackbar after delete and complete; long-press menu with the same actions.
3. Quick-add sheet with Enter to save and chips for date and priority.
4. Due dates, Today view with an Overdue section, empty states.
5. Settings: theme (system, light, dark), JSON export and import, about and license.
6. Move all strings to ARB files: English, Russian and German. Test that the longest strings (often German) fit, and that Cyrillic renders in the chosen font.

Done when: every feature has a widget test, and a manual run on an Android emulator and the iOS simulator shows no layout problems.

### Phase E: GitHub presentation

Branch `docs/github-presentation`. Report items #27 to #32.

1. Add an MIT `LICENSE`.
2. Add `.github/workflows/ci.yml`: analyze, format check, tests with coverage.
3. Write the README with `create-readme`, then revise it with `stop-slop`: pitch, light and dark screenshots or a GIF, features, architecture diagram, stack, getting started, tests, roadmap, license.
4. Set the GitHub description and topics (`flutter`, `dart`, `material-design`, `android`, `ios`, `todo-app`).
5. Fix the pubspec and web manifest descriptions.
6. Optional: a tag-triggered release workflow with a signed APK. This needs a signing key stored as GitHub secrets, which you create yourself; I never handle the key.

## Out of scope for v1

Reminders and recurrence, natural-language dates, home-screen widget, search, tags, multiple lists, sync, collaboration, AI features. These go to a v2 plan.

## Risks

| Risk | What we do |
|---|---|
| `material_ui` migration has surprises (guide not read yet) | Phase B runs it on the small old UI first, before the redesign |
| Glass blur costs performance on older Android phones | Use blur on few, small surfaces (app bar, sheet, nav), test on a low-end emulator, fall back to a solid tinted surface if needed |
| Matte glass hurts text contrast | Glass surfaces get enough opacity that text stays at 4.5:1 or more over any background; checked in Figma for both themes |
| Figma MCP limits on a "View" seat | Switch to a Full seat, or I mock screens in HTML first |
| `flutter_slidable` 5.x breaking changes | Check the changelog in phase C; swap for `Dismissible` if it fights the design |
| Old Hive data migration fails | Migration has its own unit tests with a sample box |

## Status

- Plan approved on 2026-12-22.
- Style chosen on 2026-12-22: A (light) + B (dark), name RodToDo.
- Figma design "RodToDo v1" approved on 2026-12-22: https://www.figma.com/design/Kuk0MzMhKCdVWdkB421kHV
- Next: implementation, phases A to E.
