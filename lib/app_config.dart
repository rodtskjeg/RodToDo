import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

/// What you change first when you make this app your own.
/// See docs/CUSTOMISE.md.
class AppConfig {
  const AppConfig({
    this.name = 'RodToDo',
    this.lightAccent = const Color(0xFF2F5BEA),
    this.darkAccent = const Color(0xFF7FD6B5),
    this.labels = true,
    this.sections = true,
    this.subtasks = true,
    this.reminders = true,
    this.smartInput = true,
    this.comments = true,
    this.templates = true,
    this.progress = true,
    this.homeWidget = true,
    this.appGroup = 'group.io.github.rodtskjeg.rodtodo',
  });

  /// Shown in the app. The name under the icon is set in the native files.
  final String name;

  /// Buttons, selected chips and check marks. Text on top turns dark or white
  /// by itself. Links use the accent too, so keep it readable on the
  /// background (4.5:1).
  final Color lightAccent, darkAccent;

  /// Feature switches. Off hides the buttons that create these things;
  /// existing data stays visible and is never deleted.
  final bool labels, sections, subtasks, reminders;

  /// Reads dates and markers such as "tomorrow at 9 #Work" while typing.
  final bool smartInput;

  final bool comments, templates;

  /// The daily goal and history.
  final bool progress;

  /// Keeps the home-screen widget up to date.
  final bool homeWidget;

  /// Shared storage of the app and its iOS widget. Must match the entitlement
  /// files and `TodayWidget.swift` in `ios`.
  final String appGroup;
}

extension AppConfigX on BuildContext {
  AppConfig get config => read<AppConfig>();
}
