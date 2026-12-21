// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class DeckLocalizationsEn extends DeckLocalizations {
  DeckLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get general => 'General';

  @override
  String get boards => 'Boards';

  @override
  String get boardCreate => 'Create board';

  @override
  String get boardArchived => 'Archived';

  @override
  String get boardShowArchived => 'Show archived boards';

  @override
  String get stackCreate => 'Add list';

  @override
  String get stackEmpty => 'No cards';

  @override
  String get stacksEmpty => 'This board has no lists';

  @override
  String get stackDelete => 'Delete list';

  @override
  String stackDeleteConfirm(String name) {
    return 'Delete the list \'$name\' and its cards?';
  }

  @override
  String get stackSetDone => 'Mark as done list';

  @override
  String get stackUnsetDone => 'Unmark as done list';

  @override
  String get cardCreate => 'Add card';

  @override
  String get cardTitle => 'Card title';

  @override
  String get cardDescription => 'Description';

  @override
  String get cardDescriptionEmpty => 'No description';

  @override
  String get cardEdit => 'Edit';

  @override
  String get cardSave => 'Save';

  @override
  String get cardDueDate => 'Due date';

  @override
  String get cardDueDateNone => 'No due date';

  @override
  String get cardDueDateClear => 'Remove due date';

  @override
  String get cardMarkDone => 'Mark as done';

  @override
  String get cardMarkNotDone => 'Mark as not done';

  @override
  String get cardMove => 'Move to list';

  @override
  String get cardArchive => 'Archive card';

  @override
  String get cardUnarchive => 'Unarchive card';

  @override
  String get cardLabels => 'Labels';

  @override
  String get cardAssignees => 'Assigned to';

  @override
  String get cardOverdue => 'Overdue';

  @override
  String get optionsBoardsSortProperty => 'How to sort boards';

  @override
  String get optionsBoardsSortPropertyAlphabetical => 'Alphabetical';

  @override
  String get optionsBoardsSortPropertyLastModified => 'Last modified';

  @override
  String get optionsBoardsSortOrder => 'Sort order of boards';
}
