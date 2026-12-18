import 'package:flutter/material.dart';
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
      if (context.mounted && edit == null)
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(l.noteSaved),
            action: SnackBarAction(
                label: l.inbox,
                onPressed: () {
                  if (context.mounted) context.go('/inbox');
                })));
      return;
    } catch (_) {
      if (context.mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.noteError)));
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
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(context.l10n.noteError)));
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
        if (slots.values.every((n) => n <= 0))
          return showSlotsFullDialog(context);
        final result = await showNineThingDialog(context,
            title: e.text,
            freeSlots: slots,
            size: slots.keys.firstWhere((s) => slots[s]! > 0));
        if (result is NineSaved && mounted)
          await ref.read(nineRepositoryProvider).add(
              title: result.title,
              size: result.size,
              durationSeconds: result.durationSeconds,
              entryId: e.id);
      case 'matrix':
        final q = await choose(l.navMatrix, {
          Quadrant.importantUrgent: l.quadrantImportantUrgent,
          Quadrant.importantNotUrgent: l.quadrantImportantNotUrgent,
          Quadrant.notImportantUrgent: l.quadrantNotImportantUrgent,
          Quadrant.notImportantNotUrgent: l.quadrantNotImportantNotUrgent
        });
        if (q != null && mounted)
          await ref
              .read(matrixRepositoryProvider)
              .add(q, e.text, entryId: e.id);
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
        if (date != null)
          await changeEntry(db, e, (item) => item.scheduledFor = date);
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
    return MinderScaffold(
        header: DetailHeader(
            title: folder.label(l),
            trailing: IconButton(
                icon: const Icon(Icons.add),
                tooltip: l.quickNote,
                onPressed: () => quickCapture(context, ref))),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          if (!wideLayout(context))
            Wrap(children: [
              for (final f in Folder.values)
                TextButton(
                    onPressed: () => context.go('/${f.name}'),
                    child: Text(f.label(l)))
            ]),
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
                child: Center(child: Text(l.emptyNotes))),
          if (folder == Folder.inbox && entries.isNotEmpty)
            Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.icon(
                    icon:
                        Icon(current == null ? Icons.play_arrow : Icons.close),
                    label: Text(current == null ? l.review : l.commonCancel),
                    onPressed: busy
                        ? null
                        : () => setState(() => review = current == null
                            ? entries.map((e) => e.id).toList()
                            : null))),
          if (current != null)
            Card(
                child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(current.text,
                              style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: 24),
                          Wrap(spacing: 10, runSpacing: 10, children: [
                            for (final a in actions.entries)
                              OutlinedButton(
                                  onPressed: busy
                                      ? null
                                      : () => apply(() => move(current, a.key)),
                                  child: Text(a.value)),
                            TextButton(
                                onPressed: busy
                                    ? null
                                    : () => setState(
                                        () => review!.remove(current.id)),
                                child: Text(l.skipNote))
                          ]),
                        ])))
          else
            for (final e in entries)
              Card(
                  child: ListTile(
                leading: e.scheduledFor != null && !e.archived && !e.trashed
                    ? Checkbox(
                        value: e.completed,
                        onChanged: (v) => apply(() => changeEntry(
                            ref.read(isarProvider),
                            e,
                            (item) => item.completed = v!)))
                    : null,
                title: Text(e.text,
                    style: TextStyle(
                        decoration:
                            e.completed ? TextDecoration.lineThrough : null)),
                subtitle: Text(MaterialLocalizations.of(context)
                    .formatMediumDate(e.scheduledFor ?? e.createdAt)),
                onTap: folder == Folder.trash
                    ? null
                    : () => apply(() => move(e, 'edit')),
                trailing: PopupMenuButton<String>(
                    enabled: !busy,
                    onSelected: (key) => apply(() => move(e, key)),
                    itemBuilder: (_) => [
                          for (final a in actions.entries)
                            PopupMenuItem(value: a.key, child: Text(a.value))
                        ]),
              )),
        ]));
  }
}
