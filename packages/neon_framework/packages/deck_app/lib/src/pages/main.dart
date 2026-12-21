import 'dart:async';

import 'package:deck_app/l10n/localizations.dart';
import 'package:deck_app/src/blocs/board.dart';
import 'package:deck_app/src/blocs/deck.dart';
import 'package:deck_app/src/options.dart';
import 'package:deck_app/src/pages/board.dart';
import 'package:deck_app/src/sort/boards.dart';
import 'package:deck_app/src/utils/card.dart';
import 'package:flutter/material.dart';
import 'package:neon_framework/blocs.dart';
import 'package:neon_framework/models.dart';
import 'package:neon_framework/sort_box.dart';
import 'package:neon_framework/theme.dart';
import 'package:neon_framework/utils.dart';
import 'package:neon_framework/widgets.dart';
import 'package:nextcloud/deck.dart' as deck;

/// Lists the boards of the current user.
class DeckMainPage extends StatefulWidget {
  const DeckMainPage({
    super.key,
  });

  @override
  State<DeckMainPage> createState() => _DeckMainPageState();
}

class _DeckMainPageState extends State<DeckMainPage> {
  late DeckBloc bloc;
  late final StreamSubscription<Object> errorsSubscription;

  @override
  void initState() {
    super.initState();

    bloc = NeonProvider.of<DeckBloc>(context);

    errorsSubscription = bloc.errors.listen((error) {
      if (mounted) {
        NeonError.showSnackbar(context, error);
      }
    });
  }

  @override
  void dispose() {
    unawaited(errorsSubscription.cancel());

    super.dispose();
  }

  Future<void> _createBoard() async {
    final title = await showRenameDialog(
      context: context,
      title: DeckLocalizations.of(context).boardCreate,
      initialValue: '',
    );
    if (title != null && title.isNotEmpty) {
      bloc.createBoard(title);
    }
  }

  @override
  Widget build(BuildContext context) {
    final options = NeonProvider.of<DeckOptions>(context);

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _createBoard,
        tooltip: DeckLocalizations.of(context).boardCreate,
        child: Icon(AdaptiveIcons.add),
      ),
      body: ValueListenableBuilder(
        valueListenable: options.showArchivedBoardsOption,
        builder: (context, showArchived, _) => ResultBuilder.behaviorSubject(
          subject: bloc.boards,
          builder: (context, boards) => SortBoxBuilder(
            sortBox: boardsSortBox,
            sortProperty: options.boardsSortPropertyOption,
            sortBoxOrder: options.boardsSortBoxOrderOption,
            input: boards.data?.where((board) => showArchived || !board.archived).toList(),
            builder: (context, sorted) => NeonListView(
              scrollKey: 'deck-boards',
              isLoading: boards.isLoading,
              error: boards.error,
              onRefresh: bloc.refresh,
              itemCount: sorted.length,
              itemBuilder: (context, index) => _buildBoard(context, sorted[index]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBoard(BuildContext context, deck.Board board) => ListTile(
        leading: CircleAvatar(
          radius: 8,
          backgroundColor: deckColor(board.color),
        ),
        title: Text(board.title),
        subtitle: board.archived ? Text(DeckLocalizations.of(context).boardArchived) : null,
        onTap: () async {
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (context) => DeckBoardPage(
                bloc: DeckBoardBloc(
                  account: NeonProvider.of<Account>(context),
                  board: board,
                ),
              ),
            ),
          );
        },
      );
}
