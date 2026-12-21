import 'package:deck_app/src/pages/main.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:neon_framework/utils.dart';
import 'package:nextcloud/deck.dart' as deck;

part 'routes.g.dart';

@TypedGoRoute<DeckAppRoute>(
  path: '$appsBaseRoutePrefix${deck.appID}',
  name: deck.appID,
)
@immutable
class DeckAppRoute extends NeonBaseAppRoute with _$DeckAppRoute {
  const DeckAppRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const DeckMainPage();
}
