import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of DeckLocalizations
/// returned by `DeckLocalizations.of(context)`.
///
/// Applications need to include `DeckLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: DeckLocalizations.localizationsDelegates,
///   supportedLocales: DeckLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the DeckLocalizations.supportedLocales
/// property.
abstract class DeckLocalizations {
  DeckLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static DeckLocalizations of(BuildContext context) {
    return Localizations.of<DeckLocalizations>(context, DeckLocalizations)!;
  }

  static const LocalizationsDelegate<DeckLocalizations> delegate = _DeckLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// No description provided for @boards.
  ///
  /// In en, this message translates to:
  /// **'Boards'**
  String get boards;

  /// No description provided for @boardCreate.
  ///
  /// In en, this message translates to:
  /// **'Create board'**
  String get boardCreate;

  /// No description provided for @boardArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get boardArchived;

  /// No description provided for @boardShowArchived.
  ///
  /// In en, this message translates to:
  /// **'Show archived boards'**
  String get boardShowArchived;

  /// No description provided for @stackCreate.
  ///
  /// In en, this message translates to:
  /// **'Add list'**
  String get stackCreate;

  /// No description provided for @stackEmpty.
  ///
  /// In en, this message translates to:
  /// **'No cards'**
  String get stackEmpty;

  /// No description provided for @stacksEmpty.
  ///
  /// In en, this message translates to:
  /// **'This board has no lists'**
  String get stacksEmpty;

  /// No description provided for @stackDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete list'**
  String get stackDelete;

  /// No description provided for @stackDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete the list \'{name}\' and its cards?'**
  String stackDeleteConfirm(String name);

  /// No description provided for @stackSetDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as done list'**
  String get stackSetDone;

  /// No description provided for @stackUnsetDone.
  ///
  /// In en, this message translates to:
  /// **'Unmark as done list'**
  String get stackUnsetDone;

  /// No description provided for @cardCreate.
  ///
  /// In en, this message translates to:
  /// **'Add card'**
  String get cardCreate;

  /// No description provided for @cardTitle.
  ///
  /// In en, this message translates to:
  /// **'Card title'**
  String get cardTitle;

  /// No description provided for @cardDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get cardDescription;

  /// No description provided for @cardDescriptionEmpty.
  ///
  /// In en, this message translates to:
  /// **'No description'**
  String get cardDescriptionEmpty;

  /// No description provided for @cardEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get cardEdit;

  /// No description provided for @cardSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get cardSave;

  /// No description provided for @cardDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get cardDueDate;

  /// No description provided for @cardDueDateNone.
  ///
  /// In en, this message translates to:
  /// **'No due date'**
  String get cardDueDateNone;

  /// No description provided for @cardDueDateClear.
  ///
  /// In en, this message translates to:
  /// **'Remove due date'**
  String get cardDueDateClear;

  /// No description provided for @cardMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as done'**
  String get cardMarkDone;

  /// No description provided for @cardMarkNotDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as not done'**
  String get cardMarkNotDone;

  /// No description provided for @cardMove.
  ///
  /// In en, this message translates to:
  /// **'Move to list'**
  String get cardMove;

  /// No description provided for @cardArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive card'**
  String get cardArchive;

  /// No description provided for @cardUnarchive.
  ///
  /// In en, this message translates to:
  /// **'Unarchive card'**
  String get cardUnarchive;

  /// No description provided for @cardLabels.
  ///
  /// In en, this message translates to:
  /// **'Labels'**
  String get cardLabels;

  /// No description provided for @cardAssignees.
  ///
  /// In en, this message translates to:
  /// **'Assigned to'**
  String get cardAssignees;

  /// No description provided for @cardOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get cardOverdue;

  /// No description provided for @optionsBoardsSortProperty.
  ///
  /// In en, this message translates to:
  /// **'How to sort boards'**
  String get optionsBoardsSortProperty;

  /// No description provided for @optionsBoardsSortPropertyAlphabetical.
  ///
  /// In en, this message translates to:
  /// **'Alphabetical'**
  String get optionsBoardsSortPropertyAlphabetical;

  /// No description provided for @optionsBoardsSortPropertyLastModified.
  ///
  /// In en, this message translates to:
  /// **'Last modified'**
  String get optionsBoardsSortPropertyLastModified;

  /// No description provided for @optionsBoardsSortOrder.
  ///
  /// In en, this message translates to:
  /// **'Sort order of boards'**
  String get optionsBoardsSortOrder;
}

class _DeckLocalizationsDelegate extends LocalizationsDelegate<DeckLocalizations> {
  const _DeckLocalizationsDelegate();

  @override
  Future<DeckLocalizations> load(Locale locale) {
    return SynchronousFuture<DeckLocalizations>(lookupDeckLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_DeckLocalizationsDelegate old) => false;
}

DeckLocalizations lookupDeckLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return DeckLocalizationsEn();
  }

  throw FlutterError('DeckLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
