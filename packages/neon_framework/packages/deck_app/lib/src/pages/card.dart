import 'dart:async';

import 'package:deck_app/l10n/localizations.dart';
import 'package:deck_app/src/blocs/board.dart';
import 'package:deck_app/src/utils/card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:intl/intl.dart';
import 'package:neon_framework/blocs.dart';
import 'package:neon_framework/models.dart';
import 'package:neon_framework/theme.dart';
import 'package:neon_framework/utils.dart';
import 'package:neon_framework/widgets.dart';
import 'package:nextcloud/deck.dart' as deck;

enum _CardAction {
  move,
  archive,
}

/// Shows a card and lets the user change it.
class DeckCardPage extends StatefulWidget {
  const DeckCardPage({
    required this.bloc,
    required this.cardId,
    super.key,
  });

  final DeckBoardBloc bloc;

  final int cardId;

  @override
  State<DeckCardPage> createState() => _DeckCardPageState();
}

class _DeckCardPageState extends State<DeckCardPage> {
  final descriptionController = TextEditingController();
  bool editingDescription = false;

  @override
  void dispose() {
    descriptionController.dispose();
    super.dispose();
  }

  deck.Card? _findCard(Result<dynamic> _) {
    for (final stack in widget.bloc.stacks.valueOrNull?.data ?? const <deck.Stack>[]) {
      for (final card in stack.cards ?? const <deck.Card>[]) {
        if (card.id == widget.cardId) {
          return card;
        }
      }
    }
    return null;
  }

  Future<void> _rename(deck.Card card) async {
    final title = await showRenameDialog(
      context: context,
      title: DeckLocalizations.of(context).cardTitle,
      initialValue: card.title,
    );
    if (title != null && title.isNotEmpty && title != card.title) {
      widget.bloc.updateCard(card, title: title);
    }
  }

  Future<void> _pickDueDate(deck.Card card) async {
    final now = DateTime.now();
    final current = cardDueDate(card);
    final date = await showDatePicker(
      context: context,
      initialDate: current ?? now,
      firstDate: DateTime(now.year - 10),
      lastDate: DateTime(now.year + 10),
    );
    if (date == null || !mounted) {
      return;
    }
    final time = await showTimePicker(
      context: context,
      initialTime: current != null ? TimeOfDay.fromDateTime(current) : const TimeOfDay(hour: 12, minute: 0),
    );
    if (!mounted) {
      return;
    }
    final due = DateTime(date.year, date.month, date.day, time?.hour ?? 12, time?.minute ?? 0);
    widget.bloc.updateCard(card, duedate: (value: due));
  }

  Future<void> _move(deck.Card card) async {
    final stacks = widget.bloc.stacks.valueOrNull?.data;
    if (stacks == null) {
      return;
    }
    final stackId = await showAdaptiveDialog<int>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(DeckLocalizations.of(context).cardMove),
        children: [
          for (final stack in stacks)
            SimpleDialogOption(
              onPressed: () => Navigator.of(context).pop(stack.id),
              child: Text(stack.title),
            ),
        ],
      ),
    );
    if (stackId != null) {
      widget.bloc.moveCard(card, stackId);
    }
  }

  Future<void> _onAction(deck.Card card, _CardAction action) async {
    switch (action) {
      case _CardAction.move:
        await _move(card);
      case _CardAction.archive:
        widget.bloc.updateCard(card, archived: !card.archived);
        if (!card.archived && mounted) {
          Navigator.of(context).pop();
        }
    }
  }

  @override
  Widget build(BuildContext context) => ResultBuilder.behaviorSubject(
        subject: widget.bloc.stacks,
        builder: (context, stacksResult) {
          final card = _findCard(stacksResult);
          if (card == null) {
            return Scaffold(
              appBar: AppBar(),
              body: Center(
                child: stacksResult.hasError
                    ? NeonError(stacksResult.error, onRetry: widget.bloc.refresh)
                    : NeonLinearProgressIndicator(visible: stacksResult.isLoading),
              ),
            );
          }

          final due = cardDueDate(card);
          final done = cardIsDone(card);

          return Scaffold(
            appBar: AppBar(
              title: Text(card.title),
              actions: [
                IconButton(
                  onPressed: () async => _rename(card),
                  tooltip: DeckLocalizations.of(context).cardEdit,
                  icon: Icon(AdaptiveIcons.edit),
                ),
                PopupMenuButton<_CardAction>(
                  onSelected: (action) async => _onAction(card, action),
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: _CardAction.move,
                      child: Text(DeckLocalizations.of(context).cardMove),
                    ),
                    PopupMenuItem(
                      value: _CardAction.archive,
                      child: Text(
                        card.archived
                            ? DeckLocalizations.of(context).cardUnarchive
                            : DeckLocalizations.of(context).cardArchive,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            body: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                NeonLinearProgressIndicator(visible: stacksResult.isLoading),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: done,
                  title: Text(
                    done ? DeckLocalizations.of(context).cardMarkNotDone : DeckLocalizations.of(context).cardMarkDone,
                  ),
                  onChanged: (value) => widget.bloc.updateCard(
                    card,
                    done: (value: value ?? false ? DateTime.now() : null),
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.schedule,
                    color: cardIsOverdue(card) ? Theme.of(context).colorScheme.error : null,
                  ),
                  title: Text(DeckLocalizations.of(context).cardDueDate),
                  subtitle: Text(
                    due != null
                        ? DateFormat.yMMMd().add_jm().format(due)
                        : DeckLocalizations.of(context).cardDueDateNone,
                  ),
                  onTap: () async => _pickDueDate(card),
                  trailing: due != null
                      ? IconButton(
                          onPressed: () => widget.bloc.updateCard(card, duedate: (value: null)),
                          tooltip: DeckLocalizations.of(context).cardDueDateClear,
                          icon: Icon(AdaptiveIcons.close),
                        )
                      : null,
                ),
                if ((card.labels ?? const <deck.Label>[]).isNotEmpty) ...[
                  Text(DeckLocalizations.of(context).cardLabels, style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      for (final label in card.labels!)
                        Chip(
                          label: Text(label.title),
                          backgroundColor: deckColor(label.color),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
                if ((card.assignedUsers ?? const <deck.Assignment>[]).isNotEmpty) ...[
                  Text(DeckLocalizations.of(context).cardAssignees, style: Theme.of(context).textTheme.titleSmall),
                  for (final assignment in card.assignedUsers!)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(AdaptiveIcons.person),
                      title: Text(
                        assignment.participant.participant?.displayname ??
                            assignment.participant.participant?.uid ??
                            assignment.participant.string ??
                            '',
                      ),
                    ),
                  const SizedBox(height: 16),
                ],
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        DeckLocalizations.of(context).cardDescription,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        if (editingDescription) {
                          widget.bloc.updateCard(card, description: descriptionController.text);
                        } else {
                          descriptionController.text = card.description ?? '';
                        }
                        setState(() {
                          editingDescription = !editingDescription;
                        });
                      },
                      tooltip: editingDescription
                          ? DeckLocalizations.of(context).cardSave
                          : DeckLocalizations.of(context).cardEdit,
                      icon: Icon(editingDescription ? AdaptiveIcons.check : AdaptiveIcons.edit),
                    ),
                  ],
                ),
                if (editingDescription)
                  TextField(
                    controller: descriptionController,
                    autofocus: true,
                    keyboardType: TextInputType.multiline,
                    maxLines: null,
                  )
                else if (card.description?.isNotEmpty ?? false)
                  MarkdownBody(
                    data: card.description!,
                    onTapLink: (text, href, title) async {
                      if (href != null) {
                        await launchUrl(NeonProvider.of<Account>(context), href);
                      }
                    },
                  )
                else
                  Text(DeckLocalizations.of(context).cardDescriptionEmpty),
              ],
            ),
          );
        },
      );
}
