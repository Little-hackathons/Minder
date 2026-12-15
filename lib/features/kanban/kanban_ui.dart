import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:minder/core/logic/kanban_logic.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/l10n/l10n.dart';
import 'package:minder/shared/models/app_models.dart';

extension CardStatusL10n on CardStatus {
  String label(AppLocalizations l10n) => switch (this) {
        CardStatus.notStarted => l10n.statusNotStarted,
        CardStatus.inProgress => l10n.statusInProgress,
        CardStatus.done => l10n.statusDone,
      };
}

extension CardPriorityL10n on CardPriority {
  String label(AppLocalizations l10n) => switch (this) {
        CardPriority.none => l10n.priorityNone,
        CardPriority.low => l10n.priorityLow,
        CardPriority.medium => l10n.priorityMedium,
        CardPriority.high => l10n.priorityHigh,
      };

  /// Высокий — 1 ступень, Средний — 3, Низкий — 4, Нет — серый.
  Color get color => urgency?.color ?? AppColors.grey;
}

extension BoardLabelL10n on BoardLabel {
  String label(AppLocalizations l10n) => switch (this) {
        BoardLabel.important => l10n.boardLabelImportant,
        BoardLabel.deadlines => l10n.boardLabelDeadlines,
        BoardLabel.manyTasks => l10n.boardLabelManyTasks,
        BoardLabel.noProblems => l10n.boardLabelNoProblems,
      };

  Color get color => urgency.color;
}

/// A card on the board screen (Figma 177:265): outline and a 7 px strip in
/// the priority colour, title, a two-line description and the priority /
/// date tags in the bottom-left corner. Done cards are grey and struck out.
class KanbanCardTile extends StatelessWidget {
  const KanbanCardTile({
    super.key,
    required this.card,
    required this.now,
    this.onTap,
  });

  final KanbanCard card;
  final DateTime now;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final done = card.status == CardStatus.done;
    final priority = CardPriority.of(card.priority);
    final accent = done ? AppColors.grey : priority.color;
    final due = card.dueDate;

    // Widths from Figma 177:265: priority 92 px, date 77 px (minimums).
    final tags = <({String text, Color color, double width})>[
      if (priority != CardPriority.none)
        (text: priority.label(l10n), color: accent, width: 92),
      if (due != null)
        (
          text: DateFormat('d MMM', context.localeName).format(due),
          color: done
              ? AppColors.grey
              : deadlineUrgency(due, now)?.color ?? AppColors.white,
          width: 77,
        ),
    ];

    return Material(
      color: AppColors.block,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(color: accent),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(height: 7, color: accent),
            Padding(
              padding: EdgeInsets.fromLTRB(17, 14, 17, tags.isEmpty ? 14 : 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    card.title,
                    style: context.text.bodyCard.copyWith(
                      color: done ? AppColors.grey : AppColors.white,
                      decoration: done ? TextDecoration.lineThrough : null,
                      decorationColor: AppColors.grey,
                    ),
                  ),
                  if (card.description.trim().isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      card.description.trim(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.caption.copyWith(
                        color: AppColors.grey,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (tags.isNotEmpty) _TagStrip(tags: tags),
          ],
        ),
      ),
    );
  }
}

/// Priority and date tags glued together in the card's bottom-left corner,
/// separated by a 2 px line, the last one rounded at the top right.
class _TagStrip extends StatelessWidget {
  const _TagStrip({required this.tags});

  final List<({String text, Color color, double width})> tags;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < tags.length; i++) ...[
            if (i > 0) const SizedBox(width: 2),
            Container(
              height: 22,
              constraints: BoxConstraints(minWidth: tags[i].width),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: tags[i].color,
                borderRadius: BorderRadius.only(
                  topRight: i == tags.length - 1
                      ? const Radius.circular(AppRadius.card)
                      : Radius.zero,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                tags[i].text,
                style: context.text.labelTag.copyWith(color: AppColors.block),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
