import 'dart:async';

import 'package:built_collection/built_collection.dart';
import 'package:dynamite_runtime/http_client.dart';
import 'package:logging/logging.dart';
import 'package:neon_framework/blocs.dart';
import 'package:neon_framework/models.dart';
import 'package:neon_framework/utils.dart';
import 'package:nextcloud/deck.dart' as deck;
import 'package:rxdart/rxdart.dart';

/// The default colour of a new board, the Nextcloud blue.
const defaultBoardColor = '0082c9';

sealed class DeckBloc implements InteractiveBloc {
  factory DeckBloc({
    required Account account,
  }) = _DeckBloc;

  /// Creates a board with the given [title] and [color], a hex value without the leading #.
  void createBoard(String title, {String color = defaultBoardColor});

  /// The boards of the current user.
  BehaviorSubject<Result<BuiltList<deck.Board>>> get boards;
}

class _DeckBloc extends InteractiveBloc implements DeckBloc {
  _DeckBloc({
    required this.account,
  }) {
    unawaited(refresh());
  }

  @override
  final log = Logger('DeckBloc');

  final Account account;

  @override
  final boards = BehaviorSubject();

  @override
  void dispose() {
    unawaited(boards.close());
    super.dispose();
  }

  @override
  Future<void> refresh() async {
    await RequestManager.instance.wrap(
      account: account,
      subject: boards,
      getRequest: account.client.deck.boardOcs.$index_Request,
      converter: ResponseConverter(account.client.deck.boardOcs.$index_Serializer()),
      unwrap: (response) => response.body.ocs.data,
    );
  }

  @override
  Future<void> createBoard(String title, {String color = defaultBoardColor}) async {
    await wrapAction(
      () async => account.client.deck.boardOcs.create(
        $body: deck.BoardOcsCreateRequestApplicationJson(
          (b) => b
            ..title = title
            ..color = color,
        ),
      ),
    );
  }
}
