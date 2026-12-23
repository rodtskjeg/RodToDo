import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

import '../domain/task.dart';

/// Sends tasks to the widget on the phone's home screen.
abstract interface class HomeWidgetUpdater {
  Future<void> update({
    required String title,
    required String empty,
    required List<Task> tasks,
  });
}

class PhoneHomeWidget implements HomeWidgetUpdater {
  PhoneHomeWidget({required this.appGroup});

  /// Shared storage of the app and the widget on iOS.
  final String appGroup;
  String? _sent;

  @override
  Future<void> update({
    required String title,
    required String empty,
    required List<Task> tasks,
  }) async {
    final data = encode(title: title, empty: empty, tasks: tasks);
    if (data == _sent) return;
    _sent = data;
    try {
      await HomeWidget.setAppGroupId(appGroup);
      await HomeWidget.saveWidgetData('today', data);
      await HomeWidget.updateWidget(
        androidName: 'TodayWidget',
        iOSName: 'TodayWidget',
      );
    } catch (e) {
      _sent = null;
      debugPrint('Home-screen widget not updated: $e');
    }
  }

  /// The widget compares `day` with the current day itself, so it stays
  /// right after midnight. `time` is in minutes after midnight.
  static String encode({
    required String title,
    required String empty,
    required List<Task> tasks,
  }) => jsonEncode({
    'title': title,
    'empty': empty,
    'tasks': [
      for (final t in tasks.take(60))
        {
          'title': t.title,
          'day': t.day!.toIso8601String().substring(0, 10),
          if (t.dueTime != null && t.day == t.dueDate) 'time': t.dueTime,
        },
    ],
  });
}
