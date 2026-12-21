import 'package:deck_app/src/options.dart';
import 'package:neon_framework/sort_box.dart';
import 'package:nextcloud/deck.dart' as deck;

final boardsSortBox = SortBox<BoardsSortProperty, deck.Board>(
  properties: {
    BoardsSortProperty.alphabetical: (board) => board.title.toLowerCase(),
    BoardsSortProperty.lastModified: (board) => board.lastModified,
  },
  boxes: const {
    BoardsSortProperty.alphabetical: {
      (property: BoardsSortProperty.lastModified, order: SortBoxOrder.descending),
    },
    BoardsSortProperty.lastModified: {
      (property: BoardsSortProperty.alphabetical, order: SortBoxOrder.ascending),
    },
  },
);
