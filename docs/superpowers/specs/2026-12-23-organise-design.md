# Package 1: Organise (design)

Status: approved and built. Figma: page "Screens v2 – Organise" in
https://www.figma.com/design/Kuk0MzMhKCdVWdkB421kHV

## Why

RodToDo becomes a free, offline to-do app that anyone can download from GitHub
and adapt. It keeps its own name, texts and Frost/Graphite look. Todoist was
used as a reference for which features people expect, not for its design.

## Packages

1. **Organise** (this document)
2. Plan: times, recurring tasks, deadlines, duration, reminders, typed quick add
3. Find and view: search, saved filters, sort/group, board, calendar, bulk edit
4. Extras: goals, history, comments and files, templates, swipes, themes,
   widgets, backup

Each package gets its own designs, approval and pull request.

## Goals

- Lists with one parent level or more, sections, sub-tasks, labels, 4 priorities
- Favourites, archive, duplicate, move
- One config file for app name, colours and feature switches, plus a README guide

## Non-goals

Accounts, sync, sharing, assigning, email, calendar connections, AI, location
reminders.

## Rules

| Topic | Rule |
|---|---|
| Navigation | Tabs are Today, Upcoming, Lists. "All tasks" moves into Lists |
| Inbox | Always exists; cannot be renamed, archived or deleted. Tasks without a list go here |
| Lists | Name, one of 6 colours, optional parent, favourite. Up to 3 levels |
| Favourites | Starred lists sort to the top of their level |
| Sections | Belong to one list, can be folded and reordered. Deleting one asks first and deletes its tasks |
| Sub-tasks | Up to 4 levels. Completing a parent completes its open sub-tasks; Undo restores exactly those |
| Labels | Many per task. Names are unique, ignoring upper/lower case. Deleting a label keeps the tasks |
| Priority | None, Low, Medium, High; always a flag plus a word |
| Archive | Hides a list, its sub-lists and tasks everywhere. Restore brings all back |
| Delete list | Asks first, names the number of sections and tasks, offers Archive instead |
| Duplicate | Copies open tasks, sub-tasks, sections and labels; not completed tasks |

## Data

- drift schema 1 → 2: new tables `lists`, `sections`, `labels`, `task_labels`;
  `tasks` gains `listId`, `sectionId`, `parentId`, `priority`.
- Migration: existing tasks go to Inbox; `highPriority` becomes High, the rest None.
- Export format 2 contains everything. Format 1 files can still be imported.

## Approaches

| Approach | Trade-off |
|---|---|
| **Lists as third tab (chosen)** | Keeps the current layout; one extra tap to reach a list |
| Side menu | Fast switching, but a new pattern and hidden by default |
| Bottom navigation | Familiar, but competes with the quick-add bar |

## Done when

- Repository, migration, export and view-model tests pass, including a real
  schema 1 database upgraded to 2
- Widget tests cover each flow in light and dark, at 200% text, in EN, DE and RU
- `fvm flutter analyze` shows 0 issues; manual run on iOS simulator and Android emulator
