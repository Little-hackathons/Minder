import 'package:flutter/material.dart';
import 'package:minder/core/logic/time_window.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/l10n/l10n.dart';
import 'package:minder/shared/widgets/app_icon.dart';
import 'package:minder/shared/widgets/minder_buttons.dart';
import 'package:minder/shared/widgets/minder_dialog.dart';
import 'package:minder/shared/widgets/time_fields.dart';

/// «Время пункта» (Figma 248:2372): a duration for the next new item.
/// Returns seconds (0 = no time) or null when cancelled.
Future<int?> showItemTimeDialog(BuildContext context, {int? initial}) {
  return showDialog<int>(
    context: context,
    builder: (context) => _ItemTimeDialog(initial: initial),
  );
}

class _ItemTimeDialog extends StatefulWidget {
  const _ItemTimeDialog({this.initial});

  final int? initial;

  @override
  State<_ItemTimeDialog> createState() => _ItemTimeDialogState();
}

class _ItemTimeDialogState extends State<_ItemTimeDialog> {
  late int? _seconds = widget.initial;

  Future<void> _pick() async {
    final picked = await showDurationPicker(context, initialSeconds: _seconds);
    if (picked != null) setState(() => _seconds = picked == 0 ? null : picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MinderDialog(
      title: l10n.listItemTimeTitle,
      layout: DialogLayout.itemTime,
      content: Center(
        child: SizedBox(
          width: 237,
          child: ClockField(
            value: _seconds == null ? null : l10n.duration(_seconds!),
            hint: l10n.listItemTimeHint,
            onTap: _pick,
          ),
        ),
      ),
      actions: [
        DialogTextButton(
          label: l10n.commonCancel,
          color: AppColors.grey,
          onPressed: () => Navigator.pop(context),
        ),
        DialogTextButton(
          label: l10n.commonAdd,
          onPressed: () => Navigator.pop(context, _seconds ?? 0),
        ),
      ],
    );
  }
}

/// Result of [showItemEditDialog].
sealed class ItemEditResult {
  const ItemEditResult();
}

class ItemEdited extends ItemEditResult {
  const ItemEdited(this.title, this.durationSeconds);
  final String title;
  final int? durationSeconds;
}

class ItemDeleted extends ItemEditResult {
  const ItemDeleted();
}

/// Edits an item's title and duration, with a trash icon in the corner
/// (same pattern as the «Девять дел» edit dialog, Figma 239:528).
Future<ItemEditResult?> showItemEditDialog(
  BuildContext context, {
  required String title,
  required int? durationSeconds,
}) {
  return showDialog<ItemEditResult>(
    context: context,
    builder: (context) =>
        _ItemEditDialog(title: title, durationSeconds: durationSeconds),
  );
}

class _ItemEditDialog extends StatefulWidget {
  const _ItemEditDialog({required this.title, required this.durationSeconds});

  final String title;
  final int? durationSeconds;

  @override
  State<_ItemEditDialog> createState() => _ItemEditDialogState();
}

class _ItemEditDialogState extends State<_ItemEditDialog> {
  late final _controller = TextEditingController(text: widget.title);
  late int? _seconds = widget.durationSeconds;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final picked = await showDurationPicker(context, initialSeconds: _seconds);
    if (picked != null) setState(() => _seconds = picked == 0 ? null : picked);
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    final ok = await showConfirmDialog(
      context,
      title: l10n.confirmDeleteTitle,
      message: l10n.confirmIrreversible,
      confirmLabel: l10n.commonDelete,
    );
    if (ok && mounted) Navigator.pop(context, const ItemDeleted());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = _controller.text.trim();
    return MinderDialog(
      title: l10n.listItemEditTitle,
      titleTrailing: IconButton(
        tooltip: l10n.commonDelete,
        onPressed: _delete,
        icon: const AppIcon(AppIcons.trash, height: 30, color: AppColors.grey),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MinderTextField(
            controller: _controller,
            hint: l10n.listItemTitleHint,
            maxLines: null,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 18),
          Align(
            alignment: Alignment.centerRight,
            child: SizedBox(
              width: 200,
              child: ClockField(
                value: _seconds == null ? null : l10n.duration(_seconds!),
                hint: l10n.listItemTimeHint,
                onTap: _pick,
              ),
            ),
          ),
        ],
      ),
      actions: [
        DialogTextButton(
          label: l10n.commonCancel,
          color: AppColors.grey,
          onPressed: () => Navigator.pop(context),
        ),
        DialogTextButton(
          label: l10n.commonChange,
          onPressed: title.isEmpty
              ? null
              : () => Navigator.pop(context, ItemEdited(title, _seconds)),
        ),
      ],
    );
  }
}

/// Result of [showWindowDialog]: a new window, or [cleared].
class WindowDialogResult {
  const WindowDialogResult(this.window) : cleared = false;
  const WindowDialogResult.cleared()
      : window = null,
        cleared = true;

  final TimeWindow? window;
  final bool cleared;
}

/// «Время списка»: start and end of the daily window. Not drawn in Figma;
/// built from the dialog and clock-field patterns. [validate] returns an
/// error message for a window that cannot be saved (overlap), or null.
Future<WindowDialogResult?> showWindowDialog(
  BuildContext context, {
  required TimeWindow? initial,
  required String? Function(TimeWindow window) validate,
}) {
  return showDialog<WindowDialogResult>(
    context: context,
    builder: (context) => _WindowDialog(initial: initial, validate: validate),
  );
}

class _WindowDialog extends StatefulWidget {
  const _WindowDialog({required this.initial, required this.validate});

  final TimeWindow? initial;
  final String? Function(TimeWindow window) validate;

  @override
  State<_WindowDialog> createState() => _WindowDialogState();
}

class _WindowDialogState extends State<_WindowDialog> {
  late int? _start = widget.initial?.start;
  late int? _end = widget.initial?.end;
  String? _error;

  Future<void> _pickStart() async {
    final picked =
        await showTimeOfDayPicker(context, initialMinutes: _start ?? 7 * 60);
    if (picked != null) setState(() => _start = picked);
  }

  Future<void> _pickEnd() async {
    final picked = await showTimeOfDayPicker(
      context,
      initialMinutes: _end ?? ((_start ?? 7 * 60) + 60),
    );
    // Midnight as an end means the end of the day.
    if (picked != null) setState(() => _end = picked == 0 ? 1440 : picked);
  }

  void _save() {
    final l10n = context.l10n;
    final start = _start, end = _end;
    if (start == null || end == null) return;
    if (start == end % TimeWindow.minutesPerDay) {
      setState(() => _error = l10n.listWindowSame);
      return;
    }
    final window = TimeWindow(start, end);
    final error = widget.validate(window);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.pop(context, WindowDialogResult(window));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String? fmt(int? m) => m == null ? null : TimeWindow.formatMinutes(m);
    return MinderDialog(
      title: l10n.listWindowTitle,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: ClockField(
                  value: fmt(_start),
                  hint: l10n.listWindowStart,
                  onTap: _pickStart,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text('–', style: context.text.body),
              ),
              Expanded(
                child: ClockField(
                  value: fmt(_end),
                  hint: l10n.listWindowEnd,
                  onTap: _pickEnd,
                ),
              ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: context.text.caption.copyWith(color: AppColors.stage1),
            ),
          ],
        ],
      ),
      actions: [
        if (widget.initial != null)
          DialogTextButton(
            label: l10n.listWindowClear,
            color: AppColors.stage1,
            onPressed: () =>
                Navigator.pop(context, const WindowDialogResult.cleared()),
          ),
        DialogTextButton(
          label: l10n.commonCancel,
          color: AppColors.grey,
          onPressed: () => Navigator.pop(context),
        ),
        DialogTextButton(
          label: l10n.commonSave,
          onPressed: _start == null || _end == null ? null : _save,
        ),
      ],
    );
  }
}
