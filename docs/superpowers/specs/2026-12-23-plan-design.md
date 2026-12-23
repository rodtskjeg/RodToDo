# Package 2: Plan (design)

Status: built. No Figma designs: the screens reuse the components of package 1.

## Goals

Times, duration, deadlines, repeating tasks, reminders, and typed quick add in
English, German and Russian. All on the device.

## Rules

| Topic | Rule |
|---|---|
| Time | Minutes after midnight, next to the calendar day. No time zone is stored: 9:00 stays 9:00 after travelling |
| Order | Within a day, timed tasks come first |
| Deadline | Separate from the due date. A task shows up on whichever comes first |
| Dependent fields | Without a date there is no time or repeat; without a time no duration or reminder |
| Repeat | Every n days, weeks (with weekdays), months or years, from the due date or from completion |
| Completing a repeating task | Moves it to the next date after today, reopens its sub-tasks, and keeps the distance to the deadline. Undo restores all |
| 31st of the month | Uses the last day of short months and returns to the 31st |
| Reminders | Minutes before the time. A setting adds one automatically when a task gets a time |
| Permission | Asked when the first reminder is set, not at the first start |
| Planned notifications | The next 60, because iOS keeps only 64 per app. Planned again on every change and when the app returns |
| Exact alarms (Android) | Used if the user allowed them in the system settings, otherwise a reminder can come a few minutes late |
| Typed text | Recognised words are underlined and leave the title. Chips win over text. "Keep as text" switches it off for that task |
| Not recognised | Dates with slashes (8/1 means different days in the US and Europe) and short weekdays without "on" or "every" |

## Storage

Database version 3 adds five columns to `tasks`. Export format 3; files from
versions 1 and 2 still import.

## Known limits

- With more than 60 reminders, or if the app is not opened for a long time,
  later ones are planned the next time it opens.
- Completed rounds of a repeating task are not kept. Package 4 adds a history.
