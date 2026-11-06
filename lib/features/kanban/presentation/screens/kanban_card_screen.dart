import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:minder/core/logic/kanban_logic.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/data/kanban_repository.dart';
import 'package:minder/data/providers.dart';
import 'package:minder/features/kanban/kanban_ui.dart';
import 'package:minder/l10n/l10n.dart';
import 'package:minder/shared/models/app_models.dart';
import 'package:minder/shared/widgets/app_icon.dart';
import 'package:minder/shared/widgets/minder_dialog.dart';
import 'package:minder/shared/widgets/minder_scaffold.dart';

/// Card editor (Figma 177:329): title, priority, deadline and description.
/// Saves on its own: text shortly after typing stops, the rest at once.
class KanbanCardScreen extends ConsumerStatefulWidget {
  const KanbanCardScreen({super.key, required this.cardUid});

  final String cardUid;

  @override
  ConsumerState<KanbanCardScreen> createState() => _KanbanCardScreenState();
}

class _KanbanCardScreenState extends ConsumerState<KanbanCardScreen> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  bool _loaded = false;
  bool _deleted = false;
  Timer? _debounce;
  late final KanbanRepository _repo;

  /// Latest version of the card, kept for [dispose] (ref is unusable there).
  KanbanCard? _card;

  @override
  void initState() {
    super.initState();
    _repo = ref.read(kanbanRepositoryProvider);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    if (!_deleted) _flushOnLeave();
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  void _scheduleSave() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), _saveText);
  }

  Future<void> _saveText() => _repo.updateCard(
        widget.cardUid,
        title: _title.text.trim(),
        description: _description.text,
      );

  /// On leaving: save the text; a card left completely empty (a «+» tapped
  /// by mistake) is removed, one with only a missing title gets a name.
  void _flushOnLeave() {
    final card = _card;
    final title = _title.text.trim();
    if (card == null) return;
    final empty = title.isEmpty &&
        _description.text.trim().isEmpty &&
        card.dueDate == null &&
        card.priority == CardPriority.none.value;
    if (empty) {
      _repo.deleteCard(widget.cardUid);
      return;
    }
    _repo.updateCard(
      widget.cardUid,
      title: title.isEmpty ? _untitled : title,
      description: _description.text,
    );
  }

  String _untitled = '';

  Future<void> _pickDate(KanbanCard card) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: card.dueDate ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 10),
      locale: Locale(context.localeName),
    );
    if (picked != null) {
      await _repo.updateCard(widget.cardUid, dueDate: picked);
    }
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    final ok = await showConfirmDialog(
      context,
      title: l10n.confirmDeleteTitle,
      message: l10n.confirmIrreversible,
      confirmLabel: l10n.commonDelete,
    );
    if (!ok) return;
    _deleted = true;
    _debounce?.cancel();
    await _repo.deleteCard(widget.cardUid);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    _untitled = l10n.cardUntitled;
    final card = ref
        .watch(allCardsProvider)
        .valueOrNull
        ?.where((c) => c.uid == widget.cardUid)
        .firstOrNull;
    final now = ref.watch(clockProvider).valueOrNull ?? DateTime.now();
    _card = card ?? _card;

    if (card != null && !_loaded) {
      _loaded = true;
      _title.text = card.title;
      _description.text = card.description;
    }

    return Scaffold(
      body: MinderBackground(
        child: SafeArea(
          bottom: false,
          child: card == null
              ? const SizedBox.shrink()
              : SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.screenEdge,
                    44,
                    AppSpacing.screenEdge,
                    MediaQuery.viewPaddingOf(context).bottom + 24,
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.block,
                      borderRadius: BorderRadius.circular(AppRadius.block),
                    ),
                    child: _content(context, card, now),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, KanbanCard card, DateTime now) {
    final l10n = context.l10n;
    final due = card.dueDate;
    final dueColor = due == null
        ? AppColors.primary
        : deadlineUrgency(due, now)?.color ?? AppColors.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: Row(
            children: [
              IconButton(
                tooltip: l10n.commonBack,
                onPressed: () => context.pop(),
                icon: const AppIcon(
                  AppIcons.back,
                  size: 20,
                  color: AppColors.primary,
                ),
              ),
              const Spacer(),
              IconButton(
                tooltip: l10n.cardDelete,
                onPressed: _delete,
                icon: const AppIcon(
                  AppIcons.trash,
                  height: 30,
                  color: AppColors.grey,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(29, 8, 29, 0),
          child: TextField(
            controller: _title,
            onChanged: (_) => _scheduleSave(),
            autofocus: card.title.isEmpty,
            minLines: 1,
            maxLines: null,
            textCapitalization: TextCapitalization.sentences,
            style: context.text.titleSection,
            decoration: InputDecoration(
              hintText: l10n.cardTitleHint,
              hintStyle: context.text.titleSection.copyWith(
                color: AppColors.grey,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
              isDense: true,
            ),
          ),
        ),
        Container(
          height: 1,
          margin: const EdgeInsets.fromLTRB(22, 4, 22, 0),
          color: AppColors.grey,
        ),
        const SizedBox(height: 26),
        _SectionTab(title: l10n.cardPriority),
        const SizedBox(height: 21),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 17),
          child: _PrioritySelector(
            value: CardPriority.of(card.priority),
            onChanged: (p) =>
                _repo.updateCard(widget.cardUid, priority: p.value),
          ),
        ),
        const SizedBox(height: 27),
        _SectionTab(title: l10n.cardDeadline),
        const SizedBox(height: 16),
        Center(
          child: SizedBox(
            width: 297,
            child: Material(
              color: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.card),
                side: BorderSide(color: dueColor, width: 2),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => _pickDate(card),
                child: SizedBox(
                  height: 54,
                  child: Row(
                    children: [
                      const SizedBox(width: 16),
                      AppIcon(AppIcons.listTimed, size: 22, color: dueColor),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          due == null
                              ? l10n.cardNoDeadline
                              : DateFormat('d MMMM y', context.localeName)
                                  .format(due),
                          style: context.text.body.copyWith(
                            color:
                                due == null ? AppColors.grey : AppColors.white,
                          ),
                        ),
                      ),
                      if (due != null)
                        IconButton(
                          tooltip: l10n.cardClearDeadline,
                          onPressed: () => _repo.updateCard(
                            widget.cardUid,
                            clearDueDate: true,
                          ),
                          icon: const AppIcon(
                            AppIcons.close,
                            size: 13,
                            color: AppColors.grey,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 27),
        _SectionTab(title: l10n.cardDescription),
        Padding(
          padding: const EdgeInsets.fromLTRB(32, 8, 32, 24),
          child: TextField(
            controller: _description,
            onChanged: (_) => _scheduleSave(),
            minLines: 3,
            maxLines: null,
            textCapitalization: TextCapitalization.sentences,
            keyboardType: TextInputType.multiline,
            style: context.text.body,
            decoration: InputDecoration(
              hintText: l10n.cardDescriptionHint,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: EdgeInsets.zero,
              isDense: true,
            ),
          ),
        ),
      ],
    );
  }
}

/// Section title of the card screen: a plate with rounded top corners on a
/// 2 px line across the block («Приоритет», «Дедлайн», «Описание»).
class _SectionTab extends StatelessWidget {
  const _SectionTab({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.only(left: 32),
            padding: const EdgeInsets.fromLTRB(4, 3, 18, 3),
            decoration: const BoxDecoration(
              color: AppColors.darkened,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(AppRadius.card),
              ),
            ),
            child: Text(
              title,
              style: context.text.titleSection.copyWith(
                color: AppColors.primary,
              ),
            ),
          ),
        ),
        Container(height: 2, color: AppColors.darkened),
      ],
    );
  }
}

/// «Нет / Низкий / Средний / Высокий»: the chosen segment is filled with
/// its urgency colour (Figma 177:389–177:400).
class _PrioritySelector extends StatelessWidget {
  const _PrioritySelector({required this.value, required this.onChanged});

  final CardPriority value;
  final ValueChanged<CardPriority> onChanged;

  // Segment widths in the design: 74 / 100 / 98 / 100.
  static const _flex = {
    CardPriority.none: 74,
    CardPriority.low: 100,
    CardPriority.medium: 98,
    CardPriority.high: 100,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: SizedBox(
        height: 42,
        child: Row(
          children: [
            for (final p in CardPriority.values) ...[
              if (p != CardPriority.values.first)
                const SizedBox(
                    width: 2, child: ColoredBox(color: AppColors.block)),
              Expanded(
                flex: _flex[p]!,
                child: Semantics(
                  selected: p == value,
                  button: true,
                  child: Material(
                    color: p == value ? p.color : AppColors.darkened,
                    child: InkWell(
                      onTap: () => onChanged(p),
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Text(
                              p.label(l10n),
                              style: context.text.body.copyWith(
                                color: p == value
                                    ? AppColors.block
                                    : AppColors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
