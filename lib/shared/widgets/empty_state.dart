import 'package:flutter/material.dart';
import 'package:minder/shared/widgets/minder_scaffold.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/shared/widgets/app_icon.dart';
import 'package:minder/shared/widgets/minder_buttons.dart';

/// «Пустое состояние»: big grey icon, title, hint and the lime «+» button.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.hint,
    required this.onAdd,
    this.addTooltip,
  });

  final AppIcons icon;
  final String title;
  final String hint;
  final VoidCallback onAdd;
  final String? addTooltip;

  @override
  Widget build(BuildContext context) {
    const grey = AppColors.grey;
    if (wideLayout(context)) {
      return Center(
          child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                AppIcon(icon, size: 46, color: grey),
                const SizedBox(height: 20),
                Text(title,
                    style: context.text.titleScreen.copyWith(fontSize: 21)),
                const SizedBox(height: 18),
                FilledButton.tonalIcon(
                    onPressed: onAdd,
                    icon: const Icon(Icons.add_rounded, size: 19),
                    label: Text(addTooltip ?? hint,
                        style: const TextStyle(fontSize: 15))),
              ])));
    }
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          24,
          24,
          24,
          MediaQuery.viewPaddingOf(context).bottom + 120,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIcon(icon, size: 99, color: grey),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: context.text.display.copyWith(color: grey),
            ),
            const SizedBox(height: 4),
            Text(
              hint,
              textAlign: TextAlign.center,
              style: context.text.body.copyWith(color: grey),
            ),
            const SizedBox(height: 24),
            AddButton(onPressed: onAdd, tooltip: addTooltip),
          ],
        ),
      ),
    );
  }
}
