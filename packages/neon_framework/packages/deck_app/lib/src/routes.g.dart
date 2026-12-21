// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'routes.dart';

// **************************************************************************
// GoRouterGenerator
// **************************************************************************

List<RouteBase> get $appRoutes => [
      $deckAppRoute,
    ];

RouteBase get $deckAppRoute => GoRouteData.$route(
      path: '/apps/deck',
      name: 'deck',
      factory: _$DeckAppRoute._fromState,
    );

mixin _$DeckAppRoute on GoRouteData {
  static DeckAppRoute _fromState(GoRouterState state) => const DeckAppRoute();

  @override
  String get location => GoRouteData.$location(
        '/apps/deck',
      );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}
