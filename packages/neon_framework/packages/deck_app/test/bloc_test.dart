import 'dart:convert';

import 'package:built_collection/built_collection.dart';
import 'package:deck_app/src/blocs/board.dart';
import 'package:deck_app/src/blocs/deck.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:neon_framework/blocs.dart';
import 'package:neon_framework/models.dart';
import 'package:neon_framework/testing.dart';
import 'package:nextcloud/deck.dart' as deck;

Response ocs(Object? data) => Response(
      json.encode({
        'ocs': {
          'meta': {'status': 'ok', 'statuscode': 200},
          'data': data,
        },
      }),
      200,
      headers: {'content-type': 'application/json'},
    );

Map<String, dynamic> boardJson(int id, String title) => {
      'id': id,
      'title': title,
      'owner': 'admin',
      'teamId': null,
      'color': '0082c9',
      'archived': false,
      'labels': <dynamic>[],
      'acl': <dynamic>[],
      'permissions': {
        'PERMISSION_READ': true,
        'PERMISSION_EDIT': true,
        'PERMISSION_MANAGE': true,
        'PERMISSION_SHARE': true,
      },
      'users': <dynamic>[],
      'stacks': <dynamic>[],
      'activeSessions': <dynamic>[],
      'deletedAt': 0,
      'lastModified': 0,
      'shareToken': null,
      'externalId': null,
      'settings': <dynamic>[],
      'ETag': '',
    };

Map<String, dynamic> cardJson(int id, int stackId, int order, {String? done, String? duedate}) => {
      'id': id,
      'title': 'Card $id',
      'description': '',
      'color': null,
      'stackId': stackId,
      'type': 'plain',
      'lastModified': 0,
      'lastEditor': null,
      'createdAt': 0,
      'labels': <dynamic>[],
      'assignedUsers': <dynamic>[],
      'attachments': <dynamic>[],
      'attachmentCount': 0,
      'owner': {'primaryKey': 'admin', 'uid': 'admin', 'displayname': 'admin', 'type': 0},
      'order': order,
      'archived': false,
      'done': done,
      'duedate': duedate,
      'startdate': null,
      'deletedAt': 0,
      'commentsUnread': 0,
      'commentsCount': 0,
      'dependentCards': <dynamic>[],
      'ETag': '',
    };

Map<String, dynamic> stackJson(int id, int order, List<Map<String, dynamic>> cards) => {
      'id': id,
      'title': 'Stack $id',
      'boardId': 1,
      'deletedAt': 0,
      'lastModified': 0,
      'cards': cards,
      'order': order,
      'isDoneColumn': false,
      'ETag': '',
    };

void main() {
  late Account account;
  late List<Map<String, dynamic>> boards;
  late List<Map<String, dynamic>> stacks;
  late List<Map<String, dynamic>> requests;

  setUpAll(() {
    FakeNeonStorage.setup();
  });

  setUp(() {
    boards = [boardJson(1, 'First')];
    stacks = [
      stackJson(11, 1, [cardJson(102, 11, 0, duedate: '2026-01-02T03:04:05+00:00')]),
      stackJson(10, 0, [cardJson(100, 10, 0)]),
    ];
    requests = [];

    account = mockServer({
      RegExp(r'/ocs/v2\.php/apps/deck/api/v1\.1/boards$'): {
        'get': (match, request) => ocs(boards),
        'post': (match, request) {
          final body = json.decode(request.body) as Map<String, dynamic>;
          final board = boardJson(boards.length + 1, body['title'] as String);
          boards.add(board);
          return ocs(board);
        },
      },
      RegExp(r'/ocs/v2\.php/apps/deck/api/v1\.1/stacks/1$'): {
        'get': (match, request) => ocs(stacks),
      },
      RegExp(r'/ocs/v2\.php/apps/deck/api/v1\.1/cards/([0-9]+)$'): {
        'put': (match, request) {
          final body = json.decode(request.body) as Map<String, dynamic>;
          requests.add(body);
          return ocs(cardJson(int.parse(match.group(1)!), body['stackId'] as int, body['order'] as int));
        },
      },
      RegExp(r'/ocs/v2\.php/apps/deck/api/v1\.1/cards/([0-9]+)/reorder$'): {
        'put': (match, request) {
          final body = json.decode(request.body) as Map<String, dynamic>;
          requests.add(body);
          return ocs(<dynamic>[]);
        },
      },
    });
  });

  group('DeckBloc', () {
    late DeckBloc bloc;

    setUp(() {
      bloc = DeckBloc(account: account);
    });

    tearDown(() {
      bloc.dispose();
    });

    test('refresh', () async {
      expect(
        bloc.boards.transformResult((e) => BuiltList<String>(e.map((b) => b.title))),
        emitsInOrder([
          Result<BuiltList<String>>.loading(),
          Result.success(BuiltList<String>(['First'])),
        ]),
      );
    });

    test('createBoard', () async {
      expect(
        bloc.boards.transformResult((e) => BuiltList<String>(e.map((b) => b.title))),
        emitsInOrder([
          Result<BuiltList<String>>.loading(),
          Result.success(BuiltList<String>(['First'])),
          Result.success(BuiltList<String>(['First'])).asLoading(),
          Result.success(BuiltList<String>(['First', 'Second'])),
        ]),
      );

      // The delay is necessary to avoid a race condition with loading twice at the same time
      await Future<void>.delayed(const Duration(milliseconds: 1));
      bloc.createBoard('Second');
    });
  });

  group('DeckBoardBloc', () {
    late DeckBoardBloc bloc;

    setUp(() async {
      final board = (await account.client.deck.boardOcs.index()).body.ocs.data.single;
      bloc = DeckBoardBloc(account: account, board: board);
    });

    tearDown(() {
      bloc.dispose();
    });

    test('stacks are in board order', () async {
      expect(
        bloc.stacks.transformResult((e) => BuiltList<int>(e.map((s) => s.id))),
        emitsInOrder([
          Result<BuiltList<int>>.loading(),
          Result.success(BuiltList<int>([10, 11])),
        ]),
      );
    });

    test('updateCard sends the fields the server would otherwise clear', () async {
      final result = await bloc.stacks.firstWhere((r) => r.hasData);
      final card = result.requireData.last.cards!.single;

      bloc.updateCard(card, title: 'Renamed');
      await Future<void>.delayed(const Duration(milliseconds: 10));

      expect(requests.single['title'], 'Renamed');
      expect(requests.single['duedate'], '2026-01-02T03:04:05+00:00');
      expect(requests.single['owner'], 'admin');
      expect(requests.single.containsKey('description'), isFalse);
    });

    test('updateCard clears the due date and marks done', () async {
      final result = await bloc.stacks.firstWhere((r) => r.hasData);
      final card = result.requireData.last.cards!.single;
      final done = DateTime.utc(2026, 2, 3, 4, 5, 6);

      bloc.updateCard(card, duedate: (value: null), done: (value: done));
      await Future<void>.delayed(const Duration(milliseconds: 10));

      expect(requests.single['duedate'], isNull);
      expect(requests.single['done'], done.toIso8601String());
    });

    test('moveCard appends to the target stack', () async {
      final result = await bloc.stacks.firstWhere((r) => r.hasData);
      final card = result.requireData.first.cards!.single;

      bloc.moveCard(card, 11);
      await Future<void>.delayed(const Duration(milliseconds: 10));

      expect(requests.single, {'stackId': 11, 'order': 1, 'boardId': 1});
    });
  });
}
