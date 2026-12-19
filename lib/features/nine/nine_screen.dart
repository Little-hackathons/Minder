import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:minder/core/logic/durations.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/data/matrix_repository.dart';
import 'package:minder/data/providers.dart';
import 'package:minder/features/nine/nine_dialogs.dart';
import 'package:minder/l10n/l10n.dart';
import 'package:minder/shared/models/app_models.dart';
import 'package:minder/shared/ui/minder_dialog.dart';
import 'package:minder/shared/layout/minder_scaffold.dart';
import 'package:minder/shared/layout/screen_header.dart';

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

    final wide = wideLayout(context);
    final finish = FilledButton.tonal(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.button),
          ),
        ),
        onPressed: done == 0 ? null : () => _finishDay(context, ref),
        child: Text(l10n.nineFinishDay, style: const TextStyle(fontSize: 16)));
    return MinderScaffold(
        header: DetailHeader(title: l10n.nineTitle),
        body: ListView(
            padding: wide
                ? const EdgeInsets.fromLTRB(24, 8, 24, 28)
                : EdgeInsets.fromLTRB(
                    16, 8, 16, MinderScaffold.navInset(context)),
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
                      style:
                          const TextStyle(fontSize: 14, color: AppColors.grey)),
                if (wide) ...[const SizedBox(width: 16), finish],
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
                const SizedBox(height: 16),
                _Section(
                    size: size,
                    all: things,
                    things: things.where((t) => t.size == size).toList()
                      ..sort((a, b) => a.position.compareTo(b.position))),
              ],
              if (!wide) ...[const SizedBox(height: 20), finish],
            ]));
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
    final wide = wideLayout(context);
    return Material(
        color: AppColors.block,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(children: [
              Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(children: [
                    Expanded(
                        child: Text(_title(l10n),
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w600))),
                    const SizedBox(width: 12),
                    Text('${things.length}/${size.slots}',
                        style: const TextStyle(
                            fontSize: 14, color: AppColors.grey)),
                    const SizedBox(width: 12),
                    if (free > 0 && !wide)
                      IconButton.filledTonal(
                          tooltip: l10n.nineAdd,
                          onPressed: () =>
                              addNineThing(context, ref, all, size),
                          icon: const Icon(Icons.add_rounded))
                    else if (free > 0)
                      TextButton.icon(
                          onPressed: () =>
                              addNineThing(context, ref, all, size),
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: Text(l10n.nineAdd,
                              style: const TextStyle(fontSize: 14)))
                    else
                      const SizedBox(height: 48),
                  ])),
              for (final t in things)
                ListTile(
                    key: ValueKey(t.uid),
                    dense: true,
                    onTap: () => _edit(context, ref, t),
                    contentPadding: const EdgeInsets.only(left: 12, right: 24),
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
}
