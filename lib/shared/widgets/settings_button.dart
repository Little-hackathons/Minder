import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:minder/l10n/l10n.dart';

class SettingsButton extends StatelessWidget {
  const SettingsButton({super.key});
  @override
  Widget build(BuildContext context) => IconButton(
      tooltip: context.l10n.settingsTitle,
      onPressed: () => context.push('/settings'),
      icon: const Icon(Icons.settings_outlined));
}
