import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:minder/shared/widgets/app_icon.dart';

/// Settings button from the screen header (Figma 37:1219).
class SettingsButton extends StatelessWidget {
  const SettingsButton({super.key});

  // Temporary local values; phase 2 moves them into the design tokens.
  static const _background = Color(0xFF272818);
  static const _iconColor = Color(0xFF7A7A7A);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _background,
      borderRadius: BorderRadius.circular(10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/settings'),
        child: const SizedBox.square(
          dimension: 45,
          child: Center(
            child: AppIcon(AppIcons.settings, size: 32, color: _iconColor),
          ),
        ),
      ),
    );
  }
}
