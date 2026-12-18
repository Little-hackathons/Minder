import 'package:flutter/material.dart';
import 'package:minder/shared/widgets/minder_scaffold.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/l10n/l10n.dart';
import 'package:minder/shared/widgets/minder_buttons.dart';

/// Spacing of a [MinderDialog], measured on its Figma frame. Action buttons
/// carry 16 px of side padding, so the gaps here are the design's gaps
/// between the labels minus 32, and the right padding minus 16.
class DialogLayout {
  const DialogLayout({
    required this.contentPadding,
    required this.actionsPadding,
    required this.actionsSpacing,
  });

  /// From the dialog's edges and the title tab.
  final EdgeInsets contentPadding;
  final EdgeInsets actionsPadding;
  final double actionsSpacing;

  /// «Новый список» / «Новая доска» (118:200, 122:384): a narrow field and
  /// more air.
  static const textInput = DialogLayout(
    contentPadding: EdgeInsets.fromLTRB(67, 45, 66, 0),
    actionsPadding: EdgeInsets.fromLTRB(30, 27, 55, 25),
    actionsSpacing: 17,
  );

  /// «Удалить?» / «Завершить?» (234:242, 234:252).
  static const confirm = DialogLayout(
    contentPadding: EdgeInsets.fromLTRB(30, 14, 30, 0),
    actionsPadding: EdgeInsets.fromLTRB(30, 26, 84, 13),
    actionsSpacing: 28,
  );

  /// «Девять дел» add / edit (239:509, 239:528), and the dialogs built on
  /// the same pattern.
  static const form = DialogLayout(
    contentPadding: EdgeInsets.fromLTRB(42, 17, 42, 0),
    actionsPadding: EdgeInsets.fromLTRB(30, 28, 52, 12),
    actionsSpacing: 21,
  );

  /// «Время пункта» (248:2372): the 237 px field sits right of centre.
  static const itemTime = DialogLayout(
    contentPadding: EdgeInsets.fromLTRB(108, 17, 78, 0),
    actionsPadding: EdgeInsets.fromLTRB(30, 20, 52, 21),
    actionsSpacing: 21,
  );
}

/// Dialog shell from the design: dark card with radius 30 spanning the
/// screen width, a tab-like title in the top-left corner, content and a row
/// of text actions at the bottom right.
class MinderDialog extends StatelessWidget {
  const MinderDialog({
    super.key,
    required this.title,
    required this.content,
    required this.actions,
    this.titleTrailing,
    this.layout = DialogLayout.form,
  });

  final String title;
  final Widget content;
  final List<Widget> actions;
  final DialogLayout layout;

  /// Shown in the top-right corner (the trash icon of edit dialogs).
  final Widget? titleTrailing;

  @override
  Widget build(BuildContext context) {
    if (wideLayout(context) || layout == DialogLayout.textInput) {
      return Dialog(
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          constraints: const BoxConstraints(maxWidth: 480),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 22, 24, 16),
              child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(children: [
                      Expanded(
                          child: Text(title,
                              style: context.text.titleScreen
                                  .copyWith(fontSize: 20))),
                      if (titleTrailing != null) titleTrailing!,
                    ]),
                    const SizedBox(height: 20),
                    content,
                    const SizedBox(height: 16),
                    Wrap(
                        alignment: WrapAlignment.end,
                        spacing: 8,
                        children: actions),
                  ])));
    }
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Loose Flexible: the tab hugs the title and only wraps when
              // the title is wider than the dialog.
              Flexible(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(25, 11, 25, 12),
                  decoration: const BoxDecoration(
                    color: AppColors.darkened,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(AppRadius.dialog),
                      bottomRight: Radius.circular(AppRadius.block),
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
              if (titleTrailing != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4, right: 12),
                  child: titleTrailing,
                ),
            ],
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: layout.contentPadding,
              child: content,
            ),
          ),
          Padding(
            padding: layout.actionsPadding,
            child: Wrap(
              alignment: WrapAlignment.end,
              spacing: layout.actionsSpacing,
              children: actions,
            ),
          ),
        ],
      ),
    );
  }
}

/// Text field with the lime outline used in dialogs and the «Новый пункт…»
/// row.
class MinderTextField extends StatelessWidget {
  const MinderTextField({
    super.key,
    required this.controller,
    this.hint,
    this.autofocus = false,
    this.onSubmitted,
    this.onChanged,
    this.maxLines = 1,
    this.keyboardType,
    this.textInputAction,
    this.radius = AppRadius.block,
    this.focusNode,
    this.contentPaddingRight = 20,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;

  /// Right inner padding; larger when something sits over the field's end.
  final double contentPaddingRight;
  final String? hint;
  final bool autofocus;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;

  /// null lets the field grow with long text.
  final int? maxLines;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final double radius;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border() => OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        );
    return TextField(
      controller: controller,
      focusNode: focusNode,
      autofocus: autofocus,
      onSubmitted: onSubmitted,
      onChanged: onChanged,
      minLines: 1,
      maxLines: maxLines,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      textCapitalization: TextCapitalization.sentences,
      style: context.text.body,
      decoration: InputDecoration(
        hintText: hint,
        contentPadding: EdgeInsets.fromLTRB(20, 14, contentPaddingRight, 14),
        border: border(),
        enabledBorder: border(),
        focusedBorder: border(),
      ),
    );
  }
}

/// «Удалить? Это действие нельзя отменить»-style confirmation.
/// Returns true when the user confirms.
///
/// A [destructive] action is red and «Отмена» turns lime, as in the design.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String? cancelLabel,
  bool destructive = true,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => MinderDialog(
      title: title,
      layout: DialogLayout.confirm,
      content: Text(message, style: context.text.body),
      actions: [
        DialogTextButton(
          label: cancelLabel ?? context.l10n.commonCancel,
          color: destructive ? AppColors.primary : AppColors.grey,
          onPressed: () => Navigator.pop(context, false),
        ),
        DialogTextButton(
          label: confirmLabel,
          color: destructive ? AppColors.stage1 : AppColors.primary,
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// One-field dialog («Новый список», «Новая доска»). Returns the trimmed
/// text, or null when cancelled. The confirm button is disabled while the
/// field is empty.
Future<String?> showTextInputDialog(
  BuildContext context, {
  required String title,
  required String hint,
  required String confirmLabel,
  String? cancelLabel,
  String initialValue = '',
}) {
  return showDialog<String>(
    context: context,
    builder: (context) => _TextInputDialog(
      title: title,
      hint: hint,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      initialValue: initialValue,
    ),
  );
}

class _TextInputDialog extends StatefulWidget {
  const _TextInputDialog({
    required this.title,
    required this.hint,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.initialValue,
  });

  final String title;
  final String hint;
  final String confirmLabel;
  final String? cancelLabel;
  final String initialValue;

  @override
  State<_TextInputDialog> createState() => _TextInputDialogState();
}

class _TextInputDialogState extends State<_TextInputDialog> {
  late final _controller = TextEditingController(text: widget.initialValue);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final value = _controller.text.trim();
    if (value.isNotEmpty) Navigator.pop(context, value);
  }

  @override
  Widget build(BuildContext context) {
    return MinderDialog(
      title: widget.title,
      layout: DialogLayout.textInput,
      content: MinderTextField(
        controller: _controller,
        hint: widget.hint,
        autofocus: true,
        maxLines: null,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _submit(),
        onChanged: (_) => setState(() {}),
      ),
      actions: [
        DialogTextButton(
          label: widget.cancelLabel ?? context.l10n.commonCancel,
          color: AppColors.grey,
          onPressed: () => Navigator.pop(context),
        ),
        DialogTextButton(
          label: widget.confirmLabel,
          onPressed: _controller.text.trim().isEmpty ? null : _submit,
        ),
      ],
    );
  }
}
