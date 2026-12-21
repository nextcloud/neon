import 'dart:async';

import 'package:built_collection/built_collection.dart';
import 'package:deck_app/l10n/localizations.dart';
import 'package:deck_app/src/blocs/board.dart';
import 'package:deck_app/src/pages/card.dart';
import 'package:deck_app/src/widgets/card_tile.dart';
import 'package:flutter/material.dart';
import 'package:neon_framework/blocs.dart';
import 'package:neon_framework/theme.dart';
import 'package:neon_framework/utils.dart';
import 'package:neon_framework/widgets.dart';
import 'package:nextcloud/deck.dart' as deck;

enum _StackAction {
  toggleDone,
  delete,
}

/// Shows the stacks of a board, one tab each, with their cards.
class DeckBoardPage extends StatefulWidget {
  const DeckBoardPage({
    required this.bloc,
    super.key,
  });

  final DeckBoardBloc bloc;

  @override
  State<DeckBoardPage> createState() => _DeckBoardPageState();
}

class _DeckBoardPageState extends State<DeckBoardPage> {
  late final StreamSubscription<Object> errorsSubscription;
  int currentStack = 0;

  @override
  void initState() {
    super.initState();

    errorsSubscription = widget.bloc.errors.listen((error) {
      if (mounted) {
        NeonError.showSnackbar(context, error);
      }
    });
  }

  @override
  void dispose() {
    unawaited(errorsSubscription.cancel());
    widget.bloc.dispose();

    super.dispose();
  }

  Future<String?> _askTitle(String title) => showRenameDialog(
        context: context,
        title: title,
        initialValue: '',
      );

  Future<void> _createStack() async {
    final title = await _askTitle(DeckLocalizations.of(context).stackCreate);
    if (title != null && title.isNotEmpty) {
      widget.bloc.createStack(title);
    }
  }

  Future<void> _createCard(deck.Stack stack) async {
    final title = await _askTitle(DeckLocalizations.of(context).cardCreate);
    if (title != null && title.isNotEmpty) {
      widget.bloc.createCard(stack.id, title);
    }
  }

  Future<void> _onStackAction(deck.Stack stack, _StackAction action) async {
    switch (action) {
      case _StackAction.toggleDone:
        widget.bloc.setDoneStack(stack.id, isDone: !stack.isDoneColumn);
      case _StackAction.delete:
        final confirmed = await showConfirmationDialog(
          context: context,
          title: DeckLocalizations.of(context).stackDeleteConfirm(stack.title),
        );
        if (confirmed) {
          widget.bloc.deleteStack(stack.id);
        }
    }
  }

  @override
  Widget build(BuildContext context) => ResultBuilder.behaviorSubject(
        subject: widget.bloc.stacks,
        builder: (context, stacksResult) {
          final stacks = stacksResult.data ?? BuiltList<deck.Stack>();
          final index = stacks.isEmpty ? 0 : currentStack.clamp(0, stacks.length - 1);

          return DefaultTabController(
            key: ValueKey(stacks.length),
            length: stacks.length,
            initialIndex: index,
            child: Scaffold(
              appBar: AppBar(
                title: Text(widget.bloc.board.title),
                actions: [
                  IconButton(
                    onPressed: _createStack,
                    tooltip: DeckLocalizations.of(context).stackCreate,
                    icon: const Icon(Icons.playlist_add),
                  ),
                  if (stacks.isNotEmpty)
                    Builder(
                      builder: (context) => PopupMenuButton<_StackAction>(
                        onSelected: (action) async => _onStackAction(
                          stacks[DefaultTabController.of(context).index.clamp(0, stacks.length - 1)],
                          action,
                        ),
                        itemBuilder: (context) {
                          final stack = stacks[DefaultTabController.of(context).index.clamp(0, stacks.length - 1)];
                          return [
                            PopupMenuItem(
                              value: _StackAction.toggleDone,
                              child: Text(
                                stack.isDoneColumn
                                    ? DeckLocalizations.of(context).stackUnsetDone
                                    : DeckLocalizations.of(context).stackSetDone,
                              ),
                            ),
                            PopupMenuItem(
                              value: _StackAction.delete,
                              child: Text(DeckLocalizations.of(context).stackDelete),
                            ),
                          ];
                        },
                      ),
                    ),
                ],
                bottom: stacks.isEmpty
                    ? null
                    : TabBar(
                        isScrollable: true,
                        tabAlignment: TabAlignment.start,
                        onTap: (index) => currentStack = index,
                        tabs: [
                          for (final stack in stacks)
                            Tab(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (stack.isDoneColumn) ...[
                                    Icon(AdaptiveIcons.check, size: smallIconSize),
                                    const SizedBox(width: 4),
                                  ],
                                  Text(stack.title),
                                ],
                              ),
                            ),
                        ],
                      ),
              ),
              floatingActionButton: stacks.isEmpty
                  ? null
                  : Builder(
                      builder: (context) => FloatingActionButton(
                        onPressed: () async =>
                            _createCard(stacks[DefaultTabController.of(context).index.clamp(0, stacks.length - 1)]),
                        tooltip: DeckLocalizations.of(context).cardCreate,
                        child: Icon(AdaptiveIcons.add),
                      ),
                    ),
              body: stacks.isEmpty
                  ? NeonListView(
                      scrollKey: 'deck-board-${widget.bloc.board.id}-empty',
                      isLoading: stacksResult.isLoading,
                      error: stacksResult.error,
                      onRefresh: widget.bloc.refresh,
                      itemCount: stacksResult.hasData ? 1 : 0,
                      itemBuilder: (context, _) => ListTile(
                        title: Text(DeckLocalizations.of(context).stacksEmpty),
                      ),
                    )
                  : TabBarView(
                      children: [
                        for (final stack in stacks) _buildStack(context, stacks, stack, stacksResult),
                      ],
                    ),
            ),
          );
        },
      );

  Widget _buildStack(
    BuildContext context,
    BuiltList<deck.Stack> stacks,
    deck.Stack stack,
    Result<BuiltList<deck.Stack>> stacksResult,
  ) {
    final cards = (stack.cards ?? BuiltList<deck.Card>()).where((card) => !card.archived).toList()
      ..sort((a, b) => a.order.compareTo(b.order));

    return NeonListView(
      scrollKey: 'deck-stack-${stack.id}',
      isLoading: stacksResult.isLoading,
      error: stacksResult.error,
      onRefresh: widget.bloc.refresh,
      itemCount: cards.isEmpty ? 1 : cards.length,
      itemBuilder: (context, index) => cards.isEmpty
          ? ListTile(title: Text(DeckLocalizations.of(context).stackEmpty))
          : DeckCardTile(
              card: cards[index],
              onTap: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) => DeckCardPage(
                      bloc: widget.bloc,
                      cardId: cards[index].id,
                    ),
                  ),
                );
              },
            ),
    );
  }
}
