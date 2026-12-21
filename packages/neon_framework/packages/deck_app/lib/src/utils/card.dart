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

/// Black or white, whichever reads better on [background].
Color deckForegroundColor(Color background) {
  final luminance = background.computeLuminance();
  return (luminance + 0.05) / 0.05 >= 1.05 / (luminance + 0.05) ? Colors.black : Colors.white;
}

/// A chip for a label of a card, in the colour of the label.
Widget deckLabelChip(deck.Label label, {bool compact = false}) {
  final color = deckColor(label.color);
  return Chip(
    label: Text(label.title),
    labelStyle: TextStyle(color: deckForegroundColor(color)),
    backgroundColor: color,
    side: BorderSide.none,
    visualDensity: compact ? VisualDensity.compact : null,
    materialTapTargetSize: compact ? MaterialTapTargetSize.shrinkWrap : null,
  );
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
