import 'package:flutter/foundation.dart';

import 'extras.dart';
import 'task.dart';
import 'task_query.dart';

/// Colour of a list. Stored by name, so the order can change safely.
enum ListColor { blue, violet, mint, amber, rose, slate }

/// A user-made list. Tasks without a list are in the Inbox.
@immutable
class TaskList {
  const TaskList({
    required this.id,
    required this.name,
    required this.sortOrder,
    this.color = ListColor.blue,
    this.parentId,
    this.favourite = false,
    this.archived = false,
  });

  /// A top-level list can hold sub-lists, which can hold one more level.
  static const maxLevels = 3;

  final int id;
  final String name;
  final int sortOrder;
  final ListColor color;
  final int? parentId;
  final bool favourite;
  final bool archived;

  TaskList copyWith({
    int? id,
    String? name,
    int? sortOrder,
    ListColor? color,
    int? Function()? parentId,
    bool? favourite,
    bool? archived,
  }) => TaskList(
    id: id ?? this.id,
    name: name ?? this.name,
    sortOrder: sortOrder ?? this.sortOrder,
    color: color ?? this.color,
    parentId: parentId != null ? parentId() : this.parentId,
    favourite: favourite ?? this.favourite,
    archived: archived ?? this.archived,
  );

  @override
  bool operator ==(Object other) =>
      other is TaskList &&
      other.id == id &&
      other.name == name &&
      other.sortOrder == sortOrder &&
      other.color == color &&
      other.parentId == parentId &&
      other.favourite == favourite &&
      other.archived == archived;

  @override
  int get hashCode =>
      Object.hash(id, name, sortOrder, color, parentId, favourite, archived);

  @override
  String toString() => 'TaskList($id, "$name")';
}

/// A named group of tasks inside one list.
@immutable
class Section {
  const Section({
    required this.id,
    required this.listId,
    required this.name,
    required this.sortOrder,
    this.folded = false,
  });

  final int id;
  final int listId;
  final String name;
  final int sortOrder;
  final bool folded;

  Section copyWith({
    int? id,
    int? listId,
    String? name,
    int? sortOrder,
    bool? folded,
  }) => Section(
    id: id ?? this.id,
    listId: listId ?? this.listId,
    name: name ?? this.name,
    sortOrder: sortOrder ?? this.sortOrder,
    folded: folded ?? this.folded,
  );

  @override
  bool operator ==(Object other) =>
      other is Section &&
      other.id == id &&
      other.listId == listId &&
      other.name == name &&
      other.sortOrder == sortOrder &&
      other.folded == folded;

  @override
  int get hashCode => Object.hash(id, listId, name, sortOrder, folded);

  @override
  String toString() => 'Section($id, "$name")';
}

/// A label that can be put on any number of tasks.
@immutable
class Label {
  const Label({required this.id, required this.name});

  final int id;
  final String name;

  @override
  bool operator ==(Object other) =>
      other is Label && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);

  @override
  String toString() => 'Label($id, "$name")';
}

/// Everything the app stores, as one value.
@immutable
class Snapshot {
  const Snapshot({
    this.lists = const [],
    this.sections = const [],
    this.labels = const [],
    this.tasks = const [],
    this.filters = const [],
    this.completions = const [],
    this.comments = const [],
    this.templates = const [],
  });

  final List<TaskList> lists;
  final List<Section> sections;
  final List<Label> labels;
  final List<Task> tasks;
  final List<SavedFilter> filters;
  final List<Completion> completions;
  final List<Comment> comments;
  final List<ListTemplate> templates;
}
