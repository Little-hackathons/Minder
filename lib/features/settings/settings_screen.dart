import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/l10n/l10n.dart';
import 'package:minder/shared/widgets/minder_block.dart';
import 'package:minder/shared/widgets/minder_scaffold.dart';
import 'package:minder/shared/widgets/screen_header.dart';

/// Temporary settings screen. Phase 4 adds the language switch.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MinderScaffold(
      header: DetailHeader(title: context.l10n.settingsTitle),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenEdge),
        children: [
          const SizedBox(height: 18),
          Text(
            context.l10n.settingsLanguageSoon,
            textAlign: TextAlign.center,
            style: context.text.body.copyWith(color: AppColors.grey),
          ),
          // Developer-only page with every base widget, to compare them
          // with Figma on the phone. Not shown in release builds.
          if (kDebugMode) ...[
            const SizedBox(height: 24),
            MinderBlock(
              radius: AppRadius.card,
              onTap: () => context.push('/settings/gallery'),
              padding: const EdgeInsets.all(18),
              child: Text(
                context.l10n.settingsGallery,
                style: context.text.body.copyWith(color: AppColors.primary),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
