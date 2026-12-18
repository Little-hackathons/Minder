import 'package:minder/shared/widgets/minder_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/shared/widgets/minder_block.dart';

/// Closes a sheet opened with [showMinderSheet] and returns [result].
///
/// Sheets live on the root navigator (above the bottom navigation), while a
/// screen's own context points at the tab navigator. Popping with the
/// screen's context would close the screen instead of the sheet, so always
/// close sheets through this.
void popSheet<T>(BuildContext context, [T? result]) =>
    Navigator.of(context, rootNavigator: true).pop<T>(result);

/// Bottom sheet from the design: radius 46 at the top, a grey handle, a
/// tab-like title and [children] (usually [SheetOption]s).
Future<T?> showMinderSheet<T>(
  BuildContext context, {
  required String title,
  required List<Widget> children,
  Color tabColor = AppColors.darkened,
  Color tabTextColor = AppColors.primary,
}) {
  if (wideLayout(context)) {
    return showDialog<T>(
      context: context,
      builder: (context) => Dialog(
        child: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Row(children: [
                  Expanded(
                      child: Text(title, style: context.text.titleSection)),
                  IconButton(
                      onPressed: () => popSheet<T>(context),
                      icon: const Icon(Icons.close)),
                ]),
                const Divider(),
                ...children,
              ]),
            )),
      ),
    );
  }
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (context) => _MinderSheet(
      title: title,
      tabColor: tabColor,
      tabTextColor: tabTextColor,
      children: children,
    ),
  );
}

class _MinderSheet extends StatelessWidget {
  const _MinderSheet({
    required this.title,
    required this.children,
    required this.tabColor,
    required this.tabTextColor,
  });

  final String title;
  final List<Widget> children;
  final Color tabColor;
  final Color tabTextColor;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    return SafeArea(
      top: false,
      bottom: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: bottom + 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),
            Center(
              child: Container(
                width: 60,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.grey,
                  borderRadius: BorderRadius.circular(AppRadius.block),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SectionTab(
              title: title,
              color: tabColor,
              textColor: tabTextColor,
              outerRadius: 0,
            ),
            for (var i = 0; i < children.length; i++) ...[
              children[i],
              if (i < children.length - 1) const Divider(),
            ],
          ],
        ),
      ),
    );
  }
}

/// A row of a bottom sheet: icon and label, the whole row is tappable.
class SheetOption extends StatelessWidget {
  const SheetOption({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = AppColors.primary,
  });

  final Widget icon;
  final String label;
  final VoidCallback? onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
          child: Row(
            children: [
              SizedBox.square(dimension: 31, child: Center(child: icon)),
              const SizedBox(width: 20),
              Expanded(
                child: Text(
                  label,
                  style: context.text.body.copyWith(color: color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
