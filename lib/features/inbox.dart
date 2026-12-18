import 'package:flutter/material.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:isar/isar.dart';
import 'package:minder/core/logic/matrix_logic.dart';
import 'package:minder/data/kanban_repository.dart';
import 'package:minder/data/lists_repository.dart';
import 'package:minder/data/matrix_repository.dart';
import 'package:minder/data/providers.dart';
import 'package:minder/features/nine/nine_dialogs.dart';
import 'package:minder/l10n/l10n.dart';
import 'package:minder/shared/models/app_models.dart';
import 'package:minder/shared/widgets/minder_dialog.dart';
import 'package:minder/shared/widgets/minder_scaffold.dart';
import 'package:minder/shared/widgets/screen_header.dart';

enum Folder {
  inbox,
  today,
  scheduled,
  archive,
  trash;

  String label(AppLocalizations l) => switch (this) {
        Folder.inbox => l.inbox,
        Folder.today => l.noteToday,
        Folder.scheduled => l.plannedNotes,
        Folder.archive => l.ideasArchive,
        Folder.trash => l.noteTrash,
      };
  bool matches(InboxEntry e, DateTime now) {
    if (e.trashed) return this == trash;
    if (e.archived) return this == archive;
    if (e.scheduledFor == null) return this == inbox;
    return this == scheduled ||
        (this == today && DateUtils.isSameDay(e.scheduledFor, now));
  }
}

Future<void> quickCapture(BuildContext context, WidgetRef ref,
    {InboxEntry? edit}) async {
  final l = context.l10n;
  final db = ref.read(isarProvider);
  String draft = edit?.text ?? '';
  while (context.mounted) {
    final value = await showTextInputDialog(context,
        title: edit == null ? l.quickNote : l.noteEdit,
        hint: l.noteHint,
        confirmLabel: l.commonSave,
        initialValue: draft);
    if (value == null) return;
    draft = value;
    try {
      if (edit == null) {
        await captureEntry(db, value);
      } else {
        await changeEntry(db, edit, (e) => e.text = value);
      }
      if (context.mounted && edit == null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(l.noteSaved),
            action: SnackBarAction(
                label: l.inbox,
                onPressed: () {
                  if (context.mounted) context.go('/inbox');
                })));
      }
      return;
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.noteError)));
      }
    }
  }
}

Future<void> changeEntry(
    Isar db, InboxEntry original, void Function(InboxEntry) update) async {
  await db.writeTxn(() async {
    final entry = await db.inboxEntrys.get(original.id);
    if (entry == null) throw StateError('Missing entry');
    update(entry);
    await db.inboxEntrys.put(entry);
  });
}

class InboxScreen extends ConsumerStatefulWidget {
  const InboxScreen({super.key, required this.folder});
  final Folder folder;
  @override
  ConsumerState<InboxScreen> createState() => _InboxState();
}

class _InboxState extends ConsumerState<InboxScreen> {
  List<int>? review;
  bool busy = false;

  Future<void> apply(Future<void> Function() action) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await action();
    } on NoFreeSlotException {
      if (mounted) await showSlotsFullDialog(context);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(context.l10n.noteError)));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<T?> choose<T>(String title, Map<T, String> options) => showDialog<T>(
      context: context,
      builder: (ctx) => SimpleDialog(title: Text(title), children: [
            for (final item in options.entries)
              SimpleDialogOption(
                  onPressed: () => Navigator.pop(ctx, item.key),
                  child: Text(item.value)),
          ]));

  Future<void> move(InboxEntry e, String destination) async {
    final l = context.l10n;
    final db = ref.read(isarProvider);
    switch (destination) {
      case 'nine':
        final things = await ref.read(nineThingsProvider.future);
        if (!mounted) return;
        final slots = {
          for (final size in NineSize.values) size: freeSlots(things, size)
        };
        if (slots.values.every((n) => n <= 0)) {
          return showSlotsFullDialog(context);
        }
        final result = await showNineThingDialog(context,
            title: e.text,
            freeSlots: slots,
            size: slots.keys.firstWhere((s) => slots[s]! > 0));
        if (result is NineSaved && mounted) {
          await ref.read(nineRepositoryProvider).add(
              title: result.title,
              size: result.size,
              durationSeconds: result.durationSeconds,
              entryId: e.id);
        }
      case 'matrix':
        final q = await choose(l.navMatrix, {
          Quadrant.importantUrgent: l.quadrantImportantUrgent,
          Quadrant.importantNotUrgent: l.quadrantImportantNotUrgent,
          Quadrant.notImportantUrgent: l.quadrantNotImportantUrgent,
          Quadrant.notImportantNotUrgent: l.quadrantNotImportantNotUrgent
        });
        if (q != null && mounted) {
          await ref
              .read(matrixRepositoryProvider)
              .add(q, e.text, entryId: e.id);
        }
      case 'board':
      case 'list':
        final board = destination == 'board';
        final options = board
            ? {
                for (final b in await ref.read(boardsProvider.future))
                  b.uid: b.title
              }
            : {
                for (final list in await ref.read(checklistsProvider.future))
                  list.uid: list.title
              };
        if (!mounted) return;
        final uid = await choose(board ? l.navKanban : l.navLists, {
          ...options,
          '': '+ ${board ? l.newElementBoard : l.newElementList}'
        });
        if (uid == null || !mounted) return;
        if (uid.isEmpty) {
          final title = await showTextInputDialog(context,
              title: board ? l.newElementBoard : l.newElementList,
              hint: board ? l.dialogNewBoardHint : l.dialogNewListHint,
              confirmLabel: l.commonCreate);
          if (title == null || !mounted) return;
          await createContainer(db, board, title, e);
        } else if (board) {
          await ref
              .read(kanbanRepositoryProvider)
              .addCard(uid, title: e.text, entryId: e.id);
        } else {
          await ref
              .read(listsRepositoryProvider)
              .addItem(uid, e.text, entryId: e.id);
        }
      case 'date':
        final now = DateTime.now();
        final date = await showDatePicker(
            context: context,
            initialDate: e.scheduledFor ?? now,
            firstDate: DateTime(1900),
            lastDate: DateTime(2200));
        if (date != null) {
          await changeEntry(db, e, (item) => item.scheduledFor = date);
        }
      case 'archive':
        await changeEntry(db, e, (item) => item.archived = true);
      case 'trash':
        await changeEntry(db, e, (item) => item.trashed = true);
      case 'restore':
        await changeEntry(db, e, (item) {
          item.archived = false;
          item.trashed = false;
          item.completed = false;
          item.scheduledFor = null;
        });
      case 'edit':
        await quickCapture(context, ref, edit: e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final folder = widget.folder;
    final now = ref.watch(clockProvider).valueOrNull ?? DateTime.now();
    final data = ref.watch(entriesProvider);
    final entries = (data.valueOrNull ?? const <InboxEntry>[])
        .where((e) => folder.matches(e, now))
        .toList();
    entries.sort((a, b) => (a.scheduledFor ?? a.createdAt)
        .compareTo(b.scheduledFor ?? b.createdAt));
    final queue = review;
    final current = queue == null
        ? null
        : entries.where((e) => queue.contains(e.id)).firstOrNull;
    final actions = {
      if (folder != Folder.trash) 'edit': l.noteEdit,
      if (folder == Folder.inbox ||
          folder == Folder.today ||
          folder == Folder.scheduled) ...{
        'nine': l.homeNine,
        'date': l.planDate,
        'matrix': l.navMatrix,
        'board': l.navKanban,
        'list': l.navLists,
        'archive': l.ideasArchive
      },
      if (folder != Folder.inbox) 'restore': l.restoreNote,
      if (folder != Folder.trash) 'trash': l.commonDelete,
    };
    final wide = wideLayout(context);
    Widget entryRow(InboxEntry entry) {
      final date = Text(
          MaterialLocalizations.of(context)
              .formatMediumDate(entry.scheduledFor ?? entry.createdAt),
          style: const TextStyle(color: AppColors.grey, fontSize: 13));
      final menu = PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert),
          enabled: !busy,
          onSelected: (key) => apply(() => move(entry, key)),
          itemBuilder: (_) => [
                for (final item in actions.entries)
                  PopupMenuItem(value: item.key, child: Text(item.value))
              ]);
      final row = ListTile(
          leading:
              entry.scheduledFor != null && !entry.archived && !entry.trashed
                  ? Checkbox(
                      value: entry.completed,
                      onChanged: (v) => apply(() => changeEntry(
                          ref.read(isarProvider),
                          entry,
                          (item) => item.completed = v!)))
                  : null,
          title: Text(entry.text,
              style: TextStyle(
                  fontSize: wide ? 16 : 17,
                  color: entry.completed ? AppColors.grey : null,
                  decoration:
                      entry.completed ? TextDecoration.lineThrough : null)),
          subtitle: wide ? null : date,
          onTap: folder == Folder.trash
              ? null
              : () => apply(() => move(entry, 'edit')),
          trailing: wide
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [date, const SizedBox(width: 12), menu])
              : menu);
      return Column(children: [
        row,
        const Divider(
            height: 1, indent: 16, endIndent: 16, color: Colors.white10)
      ]);
    }

    final control = folder == Folder.inbox && entries.isNotEmpty
        ? FilledButton.tonalIcon(
            icon: Icon(
                current == null
                    ? Icons.play_arrow_rounded
                    : Icons.close_rounded,
                size: 18),
            label: Text(current == null ? l.review : l.commonCancel,
                style: const TextStyle(fontSize: 15)),
            onPressed: busy
                ? null
                : () => setState(() => review =
                    current == null ? entries.map((e) => e.id).toList() : null))
        : null;
    return MinderScaffold(
        header: wide
            ? Padding(
                padding: const EdgeInsets.fromLTRB(24, 22, 24, 16),
                child: Row(children: [
                  Expanded(
                      child: Text(folder.label(l),
                          style: context.text.titleScreen)),
                  if (control != null) control,
                ]))
            : DetailHeader(
                title: folder.label(l),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  PopupMenuButton<Folder>(
                    tooltip: l.commonMore,
                    icon: const Icon(Icons.folder_open_rounded),
                    initialValue: folder,
                    onSelected: (next) {
                      if (next != folder) context.replace('/${next.name}');
                    },
                    itemBuilder: (_) => [
                      for (final f in Folder.values)
                        PopupMenuItem(value: f, child: Text(f.label(l)))
                    ],
                  ),
                  IconButton(
                      icon: const Icon(Icons.add_rounded),
                      tooltip: l.quickNote,
                      onPressed: () => quickCapture(context, ref)),
                ])),
        body: CustomScrollView(slivers: [
          SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: wide ? 24 : 16),
              sliver: SliverList.list(children: [
                if (!wide && control != null)
                  Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: control),
                if (folder == Folder.today)
                  ListTile(
                      title: Text(l.homeNine),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.go('/home/nine')),
                if (data.hasError)
                  Text(l.noteError)
                else if (data.isLoading)
                  const LinearProgressIndicator()
                else if (entries.isEmpty)
                  Padding(
                      padding: const EdgeInsets.all(32),
                      child: Center(
                          child: Text(l.emptyNotes,
                              style: const TextStyle(
                                  fontSize: 16, color: AppColors.grey)))),
                if (current != null)
                  AnimatedSwitcher(
                      duration: motionTime(context, 200),
                      reverseDuration: Duration.zero,
                      switchInCurve: Curves.easeOutCubic,
                      transitionBuilder: (child, animation) => FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                              position: Tween(
                                      begin: const Offset(0, .035),
                                      end: Offset.zero)
                                  .animate(animation),
                              child: AnimatedBuilder(
                                  animation: animation,
                                  child: child,
                                  builder: (_, content) => IgnorePointer(
                                      ignoring: animation.status ==
                                          AnimationStatus.reverse,
                                      child: content)))),
                      child: Material(
                          key: ValueKey(current.id),
                          color: AppColors.block,
                          borderRadius: BorderRadius.circular(16),
                          child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    SelectableText(current.text,
                                        style: context.text.titleScreen
                                            .copyWith(fontSize: 21)),
                                    const SizedBox(height: 24),
                                    Wrap(spacing: 8, runSpacing: 8, children: [
                                      for (final a in actions.entries)
                                        OutlinedButton(
                                            style: OutlinedButton.styleFrom(
                                                side: const BorderSide(
                                                    color: Colors.white12),
                                                foregroundColor:
                                                    a.key == 'trash'
                                                        ? AppColors.stage2
                                                        : AppColors.white),
                                            onPressed: busy
                                                ? null
                                                : () => apply(
                                                    () => move(current, a.key)),
                                            child: Text(a.value,
                                                style: const TextStyle(
                                                    fontSize: 15))),
                                      TextButton(
                                          onPressed: busy
                                              ? null
                                              : () => setState(() =>
                                                  review!.remove(current.id)),
                                          child: Text(l.skipNote)),
                                    ]),
                                  ])))),
              ])),
          if (current == null)
            SliverPadding(
                padding:
                    EdgeInsets.fromLTRB(wide ? 24 : 20, 0, wide ? 24 : 20, 24),
                sliver: SliverList.builder(
                    itemCount: entries.length,
                    itemBuilder: (_, index) => entryRow(entries[index]))),
        ]));
  }
}
