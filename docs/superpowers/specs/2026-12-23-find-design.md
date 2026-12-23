# Package 3: Find and view (design)

Status: built. No Figma designs: the screens reuse the components of package 1.

## Goals

Search, saved filters, sorting, grouping, board, calendar, and changing several
tasks at once.

## Rules

| Topic | Rule |
|---|---|
| Search | Every typed word must be in the title or note. Sub-tasks count, archived lists do not |
| Filters | Date, priority, lists, labels, completed. Parts combine with "and", choices in one part with "or" |
| Saved filter | A search with a name. It opens the same screen, so it can be changed and saved again |
| Deleted list or label | A filter that uses it stays and finds nothing for it, so Undo restores everything |
| View options | Sort, group and layout per screen, stored on this device and not exported |
| Move up and down | Only offered in "My order" without groups |
| Board | Columns are the sections, or the groups when the list is grouped. Tasks can be dropped on sections and priorities |
| Without dragging | Section and priority can also be changed in the edit screen |
| Calendar | One dot per open task, up to three. Shows the next date of a repeating task only |
| Selection | Starts from the task menu. The back gesture ends it. Every change can be undone |

## Storage

Database version 4 adds the table `filters`. Export format 4; older files still
import.
