import 'package:built_collection/built_collection.dart';
import 'package:deck_app/l10n/localizations.dart';
import 'package:deck_app/src/utils/card.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:neon_framework/theme.dart';
import 'package:nextcloud/deck.dart' as deck;

/// A card in a stack, with its labels, due date and comment count.
class DeckCardTile extends StatelessWidget {
  const DeckCardTile({
    required this.card,
    required this.onTap,
    super.key,
  });

  final deck.Card card;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final due = cardDueDate(card);
    final overdue = cardIsOverdue(card);
    final labels = card.labels ?? BuiltList<deck.Label>();

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (cardIsDone(card)) ...[
                    Icon(
                      AdaptiveIcons.check_circle,
                      size: smallIconSize,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 4),
                  ],
                  Expanded(
                    child: Text(
                      card.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        decoration: cardIsDone(card) ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ),
                ],
              ),
              if (labels.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    for (final label in labels)
                      Chip(
                        label: Text(label.title),
                        backgroundColor: deckColor(label.color),
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                  ],
                ),
              ],
              if (due != null || card.commentsCount > 0) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (due != null) ...[
                      Icon(
                        Icons.schedule,
                        size: smallIconSize,
                        color: overdue ? theme.colorScheme.error : null,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        overdue
                            ? '${DeckLocalizations.of(context).cardOverdue} · ${DateFormat.yMMMd().format(due)}'
                            : DateFormat.yMMMd().format(due),
                        style: TextStyle(color: overdue ? theme.colorScheme.error : null),
                      ),
                      const SizedBox(width: 12),
                    ],
                    if (card.commentsCount > 0) ...[
                      const Icon(
                        Icons.comment_outlined,
                        size: smallIconSize,
                      ),
                      const SizedBox(width: 4),
                      Text(card.commentsCount.toString()),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
