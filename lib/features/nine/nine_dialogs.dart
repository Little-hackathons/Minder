import 'package:flutter/material.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/l10n/l10n.dart';
import 'package:minder/shared/models/app_models.dart';
import 'package:minder/shared/widgets/app_icon.dart';
import 'package:minder/shared/widgets/minder_buttons.dart';
import 'package:minder/shared/widgets/minder_dialog.dart';
import 'package:minder/shared/widgets/time_fields.dart';

extension NineSizeL10n on NineSize {
  String label(AppLocalizations l10n) => switch (this) {
        NineSize.big => l10n.nineSizeBig,
        NineSize.medium => l10n.nineSizeMedium,
        NineSize.small => l10n.nineSizeSmall,
      };
}

/// What [showNineThingDialog] returns.
sealed class NineDialogResult {
  const NineDialogResult();
}

class NineSaved extends NineDialogResult {
  const NineSaved(this.title, this.size, this.durationSeconds);
  final String title;
  final NineSize size;
  final int durationSeconds;
}

class NineDeleted extends NineDialogResult {
  const NineDeleted();
}

/// «Девять дел» item dialog (Figma 239:509 for adding / moving a task in,
/// 239:528 for editing with the trash icon). Size and time are required;
/// sizes without a free slot are disabled. [freeSlots] counts free slots per
/// size, not counting the item being edited.
Future<NineDialogResult?> showNineThingDialog(
  BuildContext context, {
  String title = '',
  NineSize? size,
  int? durationSeconds,
  required Map<NineSize, int> freeSlots,
  bool editing = false,
  bool titleEditable = true,
}) {
  return showDialog<NineDialogResult>(
    context: context,
    builder: (context) => _NineThingDialog(
      title: title,
      size: size,
      durationSeconds: durationSeconds,
      freeSlots: freeSlots,
      editing: editing,
      titleEditable: titleEditable,
    ),
  );
}

class _NineThingDialog extends StatefulWidget {
  const _NineThingDialog({
    required this.title,
    required this.size,
    required this.durationSeconds,
    required this.freeSlots,
    required this.editing,
    required this.titleEditable,
  });

  final String title;
  final NineSize? size;
  final int? durationSeconds;
  final Map<NineSize, int> freeSlots;
  final bool editing;
  final bool titleEditable;

  @override
  State<_NineThingDialog> createState() => _NineThingDialogState();
}

class _NineThingDialogState extends State<_NineThingDialog> {
  late final _title = TextEditingController(text: widget.title);
  late NineSize? _size = widget.size;
  late int? _seconds = widget.durationSeconds;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  bool _available(NineSize size) =>
      size == widget.size || (widget.freeSlots[size] ?? 0) > 0;

  Future<void> _pickTime() async {
    final picked = await showDurationPicker(
      context,
      initialSeconds: _seconds,
      allowClear: false,
    );
    if (picked != null && picked > 0) setState(() => _seconds = picked);
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    final ok = await showConfirmDialog(
      context,
      title: l10n.confirmDeleteTitle,
      message: l10n.confirmIrreversible,
      confirmLabel: l10n.commonDelete,
    );
    if (ok && mounted) Navigator.pop(context, const NineDeleted());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = _title.text.trim();
    final canSave = title.isNotEmpty && _size != null && _seconds != null;

    return MinderDialog(
      title: l10n.nineTitle,
      titleTrailing: widget.editing
          ? IconButton(
              tooltip: l10n.commonDelete,
              onPressed: _delete,
              icon: const AppIcon(
                AppIcons.trash,
                height: 30,
                color: AppColors.grey,
              ),
            )
          : null,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MinderTextField(
            controller: _title,
            hint: l10n.nineTitleHint,
            maxLines: null,
            autofocus: widget.titleEditable && widget.title.isEmpty,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _sizeField(context)),
              const SizedBox(width: 27),
              Expanded(
                child: ClockField(
                  value: _seconds == null ? null : l10n.duration(_seconds!),
                  hint: l10n.nineTimeHint,
                  onTap: _pickTime,
                ),
              ),
            ],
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
          label: widget.editing ? l10n.commonChange : l10n.commonAdd,
          onPressed: canSave
              ? () => Navigator.pop(
                    context,
                    NineSaved(title, _size!, _seconds!),
                  )
              : null,
        ),
      ],
    );
  }

  /// «Выбрать ⌄»: a menu of sizes; full sizes are disabled.
  Widget _sizeField(BuildContext context) {
    final l10n = context.l10n;
    return PopupMenuButton<NineSize>(
      initialValue: _size,
      onSelected: (size) => setState(() => _size = size),
      color: AppColors.darkened,
      position: PopupMenuPosition.under,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      itemBuilder: (context) => [
        for (final size in NineSize.values)
          PopupMenuItem(
            value: size,
            enabled: _available(size),
            child: Text(
              _available(size)
                  ? size.label(l10n)
                  : l10n.nineSizeFull(size.label(l10n)),
              style: context.text.body.copyWith(
                color: _available(size) ? AppColors.white : AppColors.grey,
              ),
            ),
          ),
      ],
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: AppColors.primary, width: 2),
        ),
        padding: const EdgeInsets.only(left: 9, right: 12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                _size?.label(l10n) ?? l10n.nineSizeHint,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.body.copyWith(
                  color: _size == null ? AppColors.grey : AppColors.white,
                ),
              ),
            ),
            const AppIcon(AppIcons.chevronDown,
                size: 13, color: AppColors.grey),
          ],
        ),
      ),
    );
  }
}

/// «Все слоты заняты»: shown instead of the transfer dialog when all nine
/// slots are taken.
Future<void> showSlotsFullDialog(BuildContext context) {
  final l10n = context.l10n;
  return showDialog<void>(
    context: context,
    builder: (context) => MinderDialog(
      title: l10n.nineSlotsFullTitle,
      layout: DialogLayout.confirm,
      content: Text(l10n.nineSlotsFullMessage, style: context.text.body),
      actions: [
        DialogTextButton(
          label: l10n.commonOk,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    ),
  );
}
