import 'package:deck_app/l10n/localizations.dart';
import 'package:neon_framework/settings.dart';
import 'package:neon_framework/sort_box.dart';
import 'package:neon_framework/storage.dart';

class DeckOptions extends AppImplementationOptions {
  DeckOptions(super.storage) {
    super.categories = [
      generalCategory,
    ];
    super.options = [
      showArchivedBoardsOption,
      boardsSortPropertyOption,
      boardsSortBoxOrderOption,
    ];
  }

  final generalCategory = OptionsCategory(
    name: (context) => DeckLocalizations.of(context).general,
  );

  late final showArchivedBoardsOption = ToggleOption(
    storage: super.storage,
    category: generalCategory,
    key: DeckOptionKeys.showArchivedBoards,
    label: (context) => DeckLocalizations.of(context).boardShowArchived,
    defaultValue: false,
  );

  late final boardsSortPropertyOption = SelectOption<BoardsSortProperty>(
    storage: super.storage,
    category: generalCategory,
    key: DeckOptionKeys.boardsSortProperty,
    label: (context) => DeckLocalizations.of(context).optionsBoardsSortProperty,
    defaultValue: BoardsSortProperty.alphabetical,
    values: {
      BoardsSortProperty.alphabetical: (context) => DeckLocalizations.of(context).optionsBoardsSortPropertyAlphabetical,
      BoardsSortProperty.lastModified: (context) => DeckLocalizations.of(context).optionsBoardsSortPropertyLastModified,
    },
  );

  late final boardsSortBoxOrderOption = SelectOption<SortBoxOrder>(
    storage: super.storage,
    category: generalCategory,
    key: DeckOptionKeys.boardsSortBoxOrder,
    label: (context) => DeckLocalizations.of(context).optionsBoardsSortOrder,
    defaultValue: SortBoxOrder.ascending,
    values: sortBoxOrderOptionValues,
  );
}

enum DeckOptionKeys implements Storable {
  showArchivedBoards._('show-archived-boards'),
  boardsSortProperty._('boards-sort-property'),
  boardsSortBoxOrder._('boards-sort-box-order');

  const DeckOptionKeys._(this.value);

  @override
  final String value;
}

enum BoardsSortProperty {
  alphabetical,
  lastModified,
}
