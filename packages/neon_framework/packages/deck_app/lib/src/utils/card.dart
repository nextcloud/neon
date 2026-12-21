import 'package:flutter/material.dart';
import 'package:neon_framework/utils.dart';
import 'package:nextcloud/deck.dart' as deck;

/// Parses a colour stored by Deck as a hex value without the leading #.
Color deckColor(String? hex, {Color fallback = Colors.grey}) {
  if (hex == null || hex.isEmpty) {
    return fallback;
  }
  try {
    return HexColor(hex);
  } on FormatException {
    return fallback;
  }
}

/// The due date of [card], if it has one.
DateTime? cardDueDate(deck.Card card) => card.duedate != null ? DateTime.tryParse(card.duedate!)?.toLocal() : null;

/// Whether [card] is marked as done.
bool cardIsDone(deck.Card card) => card.done != null;

/// Whether [card] is past its due date and not done.
bool cardIsOverdue(deck.Card card) {
  final due = cardDueDate(card);
  return due != null && !cardIsDone(card) && due.isBefore(DateTime.now());
}
