import 'dart:async';

import 'package:built_collection/built_collection.dart';
import 'package:dynamite_runtime/http_client.dart';
import 'package:logging/logging.dart';
import 'package:neon_framework/blocs.dart';
import 'package:neon_framework/models.dart';
import 'package:neon_framework/utils.dart';
import 'package:nextcloud/deck.dart' as deck;
import 'package:rxdart/rxdart.dart';

/// A value to set on a card, which may be null to clear it.
typedef DeckCardValue<T> = ({T? value});

sealed class DeckBoardBloc implements InteractiveBloc {
  factory DeckBoardBloc({
    required Account account,
    required deck.Board board,
  }) = _DeckBoardBloc;

  /// The board this bloc manages.
  deck.Board get board;

  /// The stacks of the board with their cards, in board order.
  BehaviorSubject<Result<BuiltList<deck.Stack>>> get stacks;

  /// Adds a stack with the given [title] at the end of the board.
  void createStack(String title);

  /// Deletes the stack with the given [stackId].
  void deleteStack(int stackId);

  /// Makes the stack with the given [stackId] the done stack of the board, or stops it being one.
  void setDoneStack(int stackId, {required bool isDone});

  /// Adds a card with the given [title] at the end of the stack with the given [stackId].
  void createCard(int stackId, String title);

  /// Moves [card] to the end of the stack with the given [stackId].
  void moveCard(deck.Card card, int stackId);

  /// Updates [card].
  ///
  /// Fields left as null keep their value. Pass a record to [duedate] or [done] to set them, with a null value to
  /// clear them.
  void updateCard(
    deck.Card card, {
    String? title,
    String? description,
    DeckCardValue<DateTime>? duedate,
    DeckCardValue<DateTime>? done,
    bool? archived,
  });
}

class _DeckBoardBloc extends InteractiveBloc implements DeckBoardBloc {
  _DeckBoardBloc({
    required this.account,
    required this.board,
  }) {
    unawaited(refresh());
  }

  @override
  final log = Logger('DeckBoardBloc');

  final Account account;

  @override
  final deck.Board board;

  @override
  final stacks = BehaviorSubject();

  @override
  void dispose() {
    unawaited(stacks.close());
    super.dispose();
  }

  @override
  Future<void> refresh() async {
    await RequestManager.instance.wrap(
      account: account,
      subject: stacks,
      getRequest: () => account.client.deck.stackOcs.$index_Request(boardId: board.id),
      converter: ResponseConverter(account.client.deck.stackOcs.$index_Serializer()),
      unwrap: (response) => BuiltList(response.body.ocs.data.toList()..sort((a, b) => a.order.compareTo(b.order))),
    );
  }

  int get _stackCount => stacks.valueOrNull?.data?.length ?? 0;

  int _cardCount(int stackId) =>
      stacks.valueOrNull?.data?.where((stack) => stack.id == stackId).firstOrNull?.cards?.length ?? 0;

  @override
  Future<void> createStack(String title) async {
    await wrapAction(
      () async => account.client.deck.stackOcs.create(
        $body: deck.StackOcsCreateRequestApplicationJson(
          (b) => b
            ..title = title
            ..boardId = board.id
            ..order = _stackCount,
        ),
      ),
    );
  }

  @override
  Future<void> deleteStack(int stackId) async {
    await wrapAction(
      () async => account.client.deck.stackOcs.delete(
        stackId: stackId,
        boardId: board.id,
      ),
    );
  }

  @override
  Future<void> setDoneStack(int stackId, {required bool isDone}) async {
    await wrapAction(
      () async => account.client.deck.stackOcs.setDoneStack(
        stackId: stackId,
        $body: deck.StackOcsSetDoneStackRequestApplicationJson(
          (b) => b
            ..boardId = board.id
            ..isDone = isDone,
        ),
      ),
    );
  }

  @override
  Future<void> createCard(int stackId, String title) async {
    await wrapAction(
      () async => account.client.deck.cardOcs.create(
        $body: deck.CardOcsCreateRequestApplicationJson(
          (b) => b
            ..title = title
            ..stackId = stackId
            ..boardId = board.id,
        ),
      ),
    );
  }

  @override
  Future<void> moveCard(deck.Card card, int stackId) async {
    if (card.stackId == stackId) {
      return;
    }

    await wrapAction(
      () async => account.client.deck.cardOcs.reorder(
        cardId: card.id,
        $body: deck.CardOcsReorderRequestApplicationJson(
          (b) => b
            ..stackId = stackId
            ..order = _cardCount(stackId)
            ..boardId = board.id,
        ),
      ),
    );
  }

  @override
  Future<void> updateCard(
    deck.Card card, {
    String? title,
    String? description,
    DeckCardValue<DateTime>? duedate,
    DeckCardValue<DateTime>? done,
    bool? archived,
  }) async {
    // The server replaces the card: due date, start date and done are cleared when left out, so they are always sent.
    final owner = card.owner.participant?.uid ?? card.owner.string;

    await wrapAction(
      () async => account.client.deck.cardOcs.$update(
        cardId: card.id.toString(),
        $body: deck.CardOcsUpdateRequestApplicationJson(
          (b) => b
            ..id = card.id
            ..title = title ?? card.title
            ..stackId = card.stackId
            ..type = card.type
            ..order = card.order
            ..boardId = board.id
            ..deletedAt = card.deletedAt
            ..owner = owner != null ? (cardOcsUpdateRequestApplicationJsonOwner0: null, string: owner) : null
            ..archived = archived ?? card.archived
            ..description = description
            ..duedate = duedate != null ? duedate.value?.toUtc().toIso8601String() : card.duedate
            ..startdate = card.startdate
            ..done = done != null ? done.value?.toUtc().toIso8601String() : card.done,
        ),
      ),
    );
  }
}
