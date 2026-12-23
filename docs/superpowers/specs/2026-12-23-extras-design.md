# Package 4: Extras (design)

Status: built. No Figma designs: the screens reuse the components of package 1.

## Goals

Daily goal and history, comments and files, templates, own swipes, accent
colours, a home-screen widget and automatic backups.

## Rules

| Topic | Rule |
|---|---|
| History | Every completion is kept, also each round of a repeating task. It outlives the task. Undo and reopening take it back |
| Streak | Days in a row that reached the goal. Today does not break it while it is still open |
| Comments | Go with their task and come back with Undo |
| Files | Copied into the app's folder. Unused ones are removed at the next start, unless a backup mentions them |
| Templates | Keep sections, open tasks and sub-tasks as plain text, without dates |
| Swipes | Six choices per direction. All of them can also be reached without a gesture |
| Colours | Every pair has at least 4.5:1 contrast on its background, checked by a test |
| Widget | Gets overdue tasks and the next seven days, and picks today's itself, so it stays right without opening the app. A tap opens the app |
| Backup | Once a day and before every import, the newest seven stay. They are on the phone only and go when the app is deleted |

## Storage

Database version 5 adds `completions`, `comments` and `templates`. Export
format 5; older files still import. Files themselves are not exported.
