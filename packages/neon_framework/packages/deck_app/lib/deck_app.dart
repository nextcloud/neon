/// The Neon client for the Deck app.
///
/// Add `DeckApp()` to your runNeon command to execute this app.
library;

import 'package:deck_app/l10n/localizations.dart';
import 'package:deck_app/src/blocs/deck.dart';
import 'package:deck_app/src/options.dart';
import 'package:deck_app/src/pages/main.dart';
import 'package:deck_app/src/routes.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:neon_framework/models.dart';
import 'package:nextcloud/core.dart' as core;
import 'package:nextcloud/deck.dart' as deck;
import 'package:nextcloud/nextcloud.dart';

class DeckApp extends AppImplementation<DeckBloc, DeckOptions> {
  DeckApp();

  @override
  final String id = deck.appID;

  @override
  final List<Locale> supportedLocales = DeckLocalizations.supportedLocales;

  @override
  final LocalizationsDelegate<DeckLocalizations> localizationsDelegate = DeckLocalizations.delegate;

  @override
  late final DeckOptions options = DeckOptions(storage);

  @override
  DeckBloc buildBloc(Account account) => DeckBloc(
        account: account,
      );

  @override
  final Widget page = const DeckMainPage();

  @override
  final RouteBase route = $deckAppRoute;

  @override
  VersionCheck getVersionCheck(
    Account account,
    core.OcsGetCapabilitiesResponseApplicationJson_Ocs_Data capabilities,
  ) =>
      account.client.deck.getVersionCheck(capabilities);
}
