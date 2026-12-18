import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:minder/data/inbox_repository.dart';
import 'package:minder/data/providers.dart';
import 'package:minder/l10n/l10n.dart';
import 'package:minder/shared/models/app_models.dart';
import 'package:minder/shared/ui/minder_dialog.dart';

Future<void> quickCapture(
  BuildContext context,
  WidgetRef ref, {
  InboxEntry? edit,
}) async {
  final l = context.l10n;
  final db = ref.read(isarProvider);
  String draft = edit?.text ?? '';
  while (context.mounted) {
    final value = await showTextInputDialog(
      context,
      title: edit == null ? l.quickNote : l.noteEdit,
      hint: l.noteHint,
      confirmLabel: l.commonSave,
      initialValue: draft,
    );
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
