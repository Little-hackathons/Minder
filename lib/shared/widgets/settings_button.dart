import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/shared/widgets/app_icon.dart';

/// Settings button from the screen header (Figma 37:1219).
class SettingsButton extends StatelessWidget {
  const SettingsButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.darkened,
      borderRadius: BorderRadius.circular(AppRadius.button),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/settings'),
        child: const SizedBox.square(
          dimension: 45,
          child: Center(
            child: AppIcon(AppIcons.settings, size: 32, color: AppColors.grey),
          ),
        ),
      ),
    );
  }
}
