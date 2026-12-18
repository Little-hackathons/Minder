import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:minder/core/logic/durations.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/data/matrix_repository.dart';
import 'package:minder/data/providers.dart';
import 'package:minder/features/nine/nine_dialogs.dart';
import 'package:minder/l10n/l10n.dart';
import 'package:minder/shared/models/app_models.dart';
import 'package:minder/shared/widgets/app_icon.dart';
import 'package:minder/shared/widgets/minder_block.dart';
import 'package:minder/shared/widgets/minder_buttons.dart';
import 'package:minder/shared/widgets/minder_dialog.dart';
import 'package:minder/shared/widgets/minder_scaffold.dart';
import 'package:minder/shared/widgets/progress_block.dart';
import 'package:minder/shared/widgets/screen_header.dart';
import 'package:minder/shared/widgets/task_row.dart';

/// «Девять дел», the 1-3-5 rule (Figma 89:201, empty 248:2394): progress,
/// one big, three medium and five small slots, and «Завершить день».
class NineScreen extends ConsumerWidget {
  const NineScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final things = ref.watch(nineThingsProvider).valueOrNull ?? const [];
    final done = things.where((t) => t.isCompleted).length;
    final remaining = remainingSeconds<NineThing>(
      things,
      isDone: (t) => t.isCompleted,
      duration: (t) => t.durationSeconds,
    );

    if (wideLayout(context)) {
      return MinderScaffold(
          header: DetailHeader(title: l10n.nineTitle),
          body: ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
              children: [
                Row(children: [
                  Expanded(
                      child: Text(
                          things.isEmpty
                              ? l10n.nineEmptyHint
                              : l10n.listRemaining(l10n.duration(remaining)),
                          style: const TextStyle(fontSize: 16))),
                  if (things.isNotEmpty)
                    Text(l10n.homeNineCompleted(done, things.length),
                        style: const TextStyle(
                            fontSize: 14, color: AppColors.grey)),
                  const SizedBox(width: 16),
                  FilledButton.tonal(
                      onPressed:
                          done == 0 ? null : () => _finishDay(context, ref),
                      child: Text(l10n.nineFinishDay)),
                ]),
                const SizedBox(height: 12),
                TweenAnimationBuilder<double>(
                    duration: motionTime(context, 320),
                    curve: Curves.easeOutCubic,
                    tween:
                        Tween(end: things.isEmpty ? 0.0 : done / things.length),
                    builder: (_, value, child) => LinearProgressIndicator(
                        value: value,
                        minHeight: 4,
                        borderRadius: BorderRadius.circular(4),
                        backgroundColor: Colors.white10)),
                for (final size in NineSize.values) ...[
                  const SizedBox(height: 18),
                  _Section(
                      size: size,
                      all: things,
                      things: things.where((t) => t.size == size).toList()
                        ..sort((a, b) => a.position.compareTo(b.position))),
                ],
              ]));
    }
    return MinderScaffold(
      header: DetailHeader(title: l10n.nineTitle),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screenEdge,
          AppSpacing.blockGap,
          AppSpacing.screenEdge,
          MinderScaffold.navInset(context),
        ),
        children: [
          if (things.isEmpty)
            _EmptyProgress(
              title: l10n.homeNineEmpty,
              hint: l10n.nineEmptyHint,
            )
          else
            ProgressBlock(
              headline: l10n.listRemaining(l10n.duration(remaining)),
              countLabel: l10n.nineProgress(done, NineSize.totalSlots),
              done: done,
              total: NineSize.totalSlots,
            ),
          const SizedBox(height: AppSpacing.blockGap),
          MinderBlock(
            child: Padding(
              padding: const EdgeInsets.only(top: 11, bottom: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final size in NineSize.values)
                    _Section(
                      size: size,
                      things: things.where((t) => t.size == size).toList()
                        ..sort((a, b) => a.position.compareTo(b.position)),
                      all: things,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.blockGap),
          Center(
            child: WideButton(
              label: l10n.nineFinishDay,
              minWidth: 297,
              onPressed: done == 0 ? null : () => _finishDay(context, ref),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _finishDay(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final ok = await showConfirmDialog(
      context,
      title: l10n.nineFinishTitle,
      message: l10n.nineFinishMessage,
      confirmLabel: l10n.nineFinishConfirm,
    );
    if (ok) await ref.read(nineRepositoryProvider).finishDay();
  }
}

/// Free slots per size, not counting [except] (the item being edited).
Map<NineSize, int> _freeSlots(List<NineThing> all, {NineThing? except}) => {
      for (final s in NineSize.values)
        s: freeSlots(all.where((t) => t.uid != except?.uid), s),
    };

Future<void> addNineThing(BuildContext context, WidgetRef ref,
    List<NineThing> all, NineSize size) async {
  final result = await showNineThingDialog(
    context,
    size: size,
    freeSlots: _freeSlots(all),
  );
  if (result is! NineSaved) return;
  try {
    await ref.read(nineRepositoryProvider).add(
          title: result.title,
          size: result.size,
          durationSeconds: result.durationSeconds,
        );
  } on NoFreeSlotException {
    if (context.mounted) await showSlotsFullDialog(context);
  }
}

class _Section extends ConsumerWidget {
  const _Section({required this.size, required this.things, required this.all});

  final NineSize size;
  final List<NineThing> things;
  final List<NineThing> all;

  String _title(AppLocalizations l10n) => switch (size) {
        NineSize.big => l10n.nineSectionBig,
        NineSize.medium => l10n.nineSectionMedium,
        NineSize.small => l10n.nineSectionSmall,
      };

  Future<void> _edit(BuildContext context, WidgetRef ref, NineThing t) async {
    final repo = ref.read(nineRepositoryProvider);
    final result = await showNineThingDialog(
      context,
      title: t.title,
      size: t.size,
      durationSeconds: t.durationSeconds,
      freeSlots: _freeSlots(all, except: t),
      editing: true,
    );
    switch (result) {
      case NineSaved(:final title, :final size, :final durationSeconds):
        try {
          await repo.update(
            t.uid,
            title: title,
            size: size,
            durationSeconds: durationSeconds,
          );
        } on NoFreeSlotException {
          if (context.mounted) await showSlotsFullDialog(context);
        }
      case NineDeleted():
        await repo.delete(t.uid);
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final free = size.slots - things.length;
    if (wideLayout(context)) {
      return Material(
          color: AppColors.block,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(children: [
                Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(children: [
                      Text(_title(l10n),
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w600)),
                      const SizedBox(width: 12),
                      Text('${things.length}/${size.slots}',
                          style: const TextStyle(
                              fontSize: 14, color: AppColors.grey)),
                      const Spacer(),
                      if (free > 0)
                        TextButton.icon(
                            onPressed: () =>
                                addNineThing(context, ref, all, size),
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: Text(l10n.nineAdd,
                                style: const TextStyle(fontSize: 14)))
                      else
                        const SizedBox(height: 46),
                    ])),
                for (final t in things)
                  ListTile(
                      key: ValueKey(t.uid),
                      dense: true,
                      onTap: () => _edit(context, ref, t),
                      contentPadding:
                          const EdgeInsets.only(left: 10, right: 24),
                      leading: Checkbox(
                          value: t.isCompleted,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6)),
                          onChanged: (value) => ref
                              .read(nineRepositoryProvider)
                              .setDone(t.uid, value!)),
                      title: AnimatedDefaultTextStyle(
                          duration: motionTime(context, 160),
                          style: context.text.body.copyWith(
                              fontSize: 16,
                              color: t.isCompleted
                                  ? AppColors.grey
                                  : AppColors.white,
                              decoration: t.isCompleted
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none),
                          child: Text(t.title)),
                      trailing: Text(l10n.duration(t.durationSeconds),
                          style: const TextStyle(
                              fontSize: 14, color: AppColors.grey))),
              ])));
    }
    final last = size == NineSize.values.last;
    return Padding(
      // 6 px to the next section, as in Figma 248:2394.
      padding: EdgeInsets.only(bottom: last ? 0 : 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LineSectionTab(title: _title(l10n), indent: 18, textInset: 8),
          const SizedBox(height: 4),
          for (final t in things)
            _NineRow(
              thing: t,
              onToggle: (v) =>
                  ref.read(nineRepositoryProvider).setDone(t.uid, v),
              onTap: () => _edit(context, ref, t),
            ),
          for (var i = 0; i < free; i++)
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 14),
                child: _SlotAddButton(
                  tooltip: l10n.nineAdd,
                  onPressed: () => addNineThing(context, ref, all, size),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A compact line: checkbox, title and the lime duration right after it.
class _NineRow extends StatelessWidget {
  const _NineRow({
    required this.thing,
    required this.onToggle,
    required this.onTap,
  });

  final NineThing thing;
  final ValueChanged<bool> onToggle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final done = thing.isCompleted;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 34),
        child: Row(
          children: [
            const SizedBox(width: 11),
            MinderCheckbox(
              value: done,
              hitSize: 34,
              semanticLabel: thing.title,
              onChanged: onToggle,
            ),
            const SizedBox(width: 2),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 3, 16, 3),
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: thing.title,
                        style: context.text.body.copyWith(
                          color: done ? AppColors.grey : AppColors.white,
                          decoration: done ? TextDecoration.lineThrough : null,
                          decorationColor: AppColors.grey,
                        ),
                      ),
                      const TextSpan(text: '  '),
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: TimeLabel(
                          context.l10n.duration(thing.durationSeconds),
                          done: done,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lime square with a dark «+»: an empty slot.
class _SlotAddButton extends StatelessWidget {
  const _SlotAddButton({required this.onPressed, required this.tooltip});

  final VoidCallback onPressed;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkResponse(
        onTap: onPressed,
        radius: 20,
        // 30 px square with a 22 px «+», one per 34 px row.
        child: SizedBox.square(
          dimension: 34,
          child: Center(
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(6),
              ),
              alignment: Alignment.center,
              child: const AppIcon(
                AppIcons.plus,
                size: 22,
                color: AppColors.darkened,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The progress block's empty variant: «Дела не заполнены / Можно добавить
/// до девяти дел» (Figma 248:2394).
class _EmptyProgress extends StatelessWidget {
  const _EmptyProgress({required this.title, required this.hint});

  final String title;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final lime = context.text.body.copyWith(color: AppColors.primary);
    return MinderBlock(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            constraints: const BoxConstraints(minHeight: 54),
            color: AppColors.darkened,
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            alignment: Alignment.center,
            child: Text(title, textAlign: TextAlign.center, style: lime),
          ),
          Container(
            constraints: const BoxConstraints(minHeight: 54),
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            alignment: Alignment.center,
            child: Text(hint, textAlign: TextAlign.center, style: lime),
          ),
        ],
      ),
    );
  }
}
