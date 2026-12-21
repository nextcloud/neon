import 'dart:convert';

import 'package:deck_app/l10n/localizations.dart';
import 'package:deck_app/src/blocs/board.dart';
import 'package:deck_app/src/blocs/deck.dart';
import 'package:deck_app/src/options.dart';
import 'package:deck_app/src/pages/board.dart';
import 'package:deck_app/src/pages/card.dart';
import 'package:deck_app/src/pages/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:neon_framework/models.dart';
import 'package:neon_framework/testing.dart';
import 'package:neon_framework/utils.dart';
import 'package:nextcloud/deck.dart' as deck;
import 'package:provider/provider.dart';

import 'testing.dart';

void main() {
  late Account account;
  late DeckOptions options;
  late List<Map<String, dynamic>> boards;
  late List<Map<String, dynamic>> stacks;
  late List<Map<String, dynamic>> requests;

  setUp(() {
    FakeNeonStorage.setup();

    final storage = MockStorage();
    when(() => storage.getBool(any())).thenReturn(null);
    when(() => storage.getString(any())).thenReturn(null);
    // ignore: discarded_futures
    when(() => storage.setBool(any(), any())).thenAnswer((_) async => true);
    options = DeckOptions(storage);

    boards = [
      boardJson(1, 'Work'),
      boardJson(2, 'Groceries', color: 'e9322d'),
      boardJson(3, 'Old projects', archived: true),
    ];
    stacks = [
      stackJson(
        10,
        0,
        [
          cardJson(
            100,
            10,
            0,
            title: 'Send the quote',
            duedate: '2020-01-02T10:00:00+00:00',
            labels: [labelJson(1, 'Urgent', 'e9322d'), labelJson(2, 'Sales', '31cc7c')],
            commentsCount: 3,
          ),
          cardJson(
            101,
            10,
            1,
            title: 'Order parts',
            description: 'Check **stock** first.\n\n- bolts\n- brackets',
            duedate: '2099-03-04T15:30:00+00:00',
            assignedUsers: [
              assignmentJson(1, 101, participantJson('alice', 'Alice Example')),
              assignmentJson(2, 101, 'bob'),
            ],
          ),
        ],
        title: 'To do',
      ),
      stackJson(11, 1, [], title: 'Doing'),
      stackJson(
        12,
        2,
        [cardJson(102, 12, 0, title: 'Book the venue', done: '2026-01-05T09:00:00+00:00')],
        title: 'Done',
        isDoneColumn: true,
      ),
    ];
    requests = [];

    account = mockServer({
      RegExp(r'/ocs/v2\.php/apps/deck/api/v1\.1/boards$'): {
        'get': (match, request) => ocs(boards),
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
    });
  });

  Widget wrap(Widget child, {DeckBloc? bloc}) => TestApp(
        localizationsDelegates: DeckLocalizations.localizationsDelegates,
        supportedLocales: DeckLocalizations.supportedLocales,
        providers: [
          Provider<Account>.value(value: account),
          NeonProvider<DeckOptions>.value(value: options),
          if (bloc != null) NeonProvider<DeckBloc>.value(value: bloc),
        ],
        child: child,
      );

  Future<DeckBloc> deckBloc() async {
    final bloc = DeckBloc(account: account);
    await bloc.boards.firstWhere((result) => result.hasData);
    return bloc;
  }

  Future<DeckBoardBloc> boardBloc() async {
    final board = (await account.client.deck.boardOcs.index()).body.ocs.data.first;
    final bloc = DeckBoardBloc(account: account, board: board);
    await bloc.stacks.firstWhere((result) => result.hasData);
    return bloc;
  }

  testWidgets('Boards', (tester) async {
    final bloc = await tester.runAsync(deckBloc);
    addTearDown(bloc!.dispose);

    await tester.pumpWidgetWithAccessibility(wrap(const DeckMainPage(), bloc: bloc));
    await tester.pumpAndSettle();

    expect(find.text('Groceries'), findsOneWidget);
    expect(find.text('Work'), findsOneWidget);
    expect(find.text('Old projects'), findsNothing);
    await expectLater(find.byType(TestApp), matchesGoldenFile('goldens/main_page.png'));

    await tester.tap(find.text('Work'));
    await tester.pumpAndSettle();

    expect(find.byType(DeckBoardPage), findsOneWidget);
  });

  testWidgets('Boards with archived', (tester) async {
    final bloc = await tester.runAsync(deckBloc);
    addTearDown(bloc!.dispose);
    options.showArchivedBoardsOption.value = true;

    await tester.pumpWidgetWithAccessibility(wrap(const DeckMainPage(), bloc: bloc));
    await tester.pumpAndSettle();

    expect(find.text('Old projects'), findsOneWidget);
    await expectLater(find.byType(TestApp), matchesGoldenFile('goldens/main_page_archived.png'));
  });

  testWidgets('Board', (tester) async {
    final bloc = await tester.runAsync(boardBloc);

    await tester.pumpWidgetWithAccessibility(wrap(DeckBoardPage(bloc: bloc!)));
    await tester.pumpAndSettle();

    expect(find.text('Send the quote'), findsOneWidget);
    expect(find.text('Urgent'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    await expectLater(find.byType(TestApp), matchesGoldenFile('goldens/board_page.png'));

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(find.text('Book the venue'), findsOneWidget);
    await expectLater(find.byType(TestApp), matchesGoldenFile('goldens/board_page_done_stack.png'));

    await tester.tap(find.byTooltip('Show menu'));
    await tester.pumpAndSettle();

    expect(find.text('Unmark as done list'), findsOneWidget);
    await tester.tapAt(Offset.zero);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Doing'));
    await tester.pumpAndSettle();

    await expectLater(find.byType(TestApp), matchesGoldenFile('goldens/board_page_empty_stack.png'));
  });

  testWidgets('Board without stacks', (tester) async {
    stacks.clear();
    final bloc = await tester.runAsync(boardBloc);

    await tester.pumpWidgetWithAccessibility(wrap(DeckBoardPage(bloc: bloc!)));
    await tester.pumpAndSettle();

    expect(find.byType(TabBar), findsNothing);
    expect(find.byType(FloatingActionButton), findsNothing);
    await expectLater(find.byType(TestApp), matchesGoldenFile('goldens/board_page_without_stacks.png'));
  });

  testWidgets('Card', (tester) async {
    final bloc = await tester.runAsync(boardBloc);
    addTearDown(bloc!.dispose);

    await tester.pumpWidgetWithAccessibility(wrap(DeckCardPage(bloc: bloc, cardId: 101)));
    await tester.pumpAndSettle();

    expect(find.text('Order parts'), findsOneWidget);
    expect(find.text('Alice Example'), findsOneWidget);
    expect(find.text('bob'), findsOneWidget);
    await expectLater(find.byType(TestApp), matchesGoldenFile('goldens/card_page.png'));

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();

    expect(requests.single['done'], isNotNull);
    expect(requests.single['duedate'], '2099-03-04T15:30:00+00:00');
  });

  testWidgets('Card with labels and overdue', (tester) async {
    final bloc = await tester.runAsync(boardBloc);
    addTearDown(bloc!.dispose);

    await tester.pumpWidgetWithAccessibility(wrap(DeckCardPage(bloc: bloc, cardId: 100)));
    await tester.pumpAndSettle();

    expect(find.text('Sales'), findsOneWidget);
    await expectLater(find.byType(TestApp), matchesGoldenFile('goldens/card_page_overdue.png'));
  });

  testWidgets('Card editing description', (tester) async {
    final bloc = await tester.runAsync(boardBloc);
    addTearDown(bloc!.dispose);

    await tester.pumpWidgetWithAccessibility(wrap(DeckCardPage(bloc: bloc, cardId: 101)));
    await tester.pumpAndSettle();

    await tester.tap(find.descendant(of: find.byType(ListView), matching: find.byTooltip('Edit')));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'New text');
    await tester.tap(find.byTooltip('Save'));
    await tester.pumpAndSettle();

    expect(requests.single['description'], 'New text');
  });
}
