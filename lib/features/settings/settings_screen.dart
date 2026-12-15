import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/data/providers.dart';
import 'package:minder/data/settings_repository.dart';
import 'package:minder/l10n/l10n.dart';
import 'package:minder/shared/widgets/minder_block.dart';
import 'package:minder/shared/widgets/minder_buttons.dart';
import 'package:minder/shared/widgets/minder_scaffold.dart';
import 'package:minder/shared/widgets/screen_header.dart';

/// Settings: the interface language. Not drawn in Figma; built from the
/// section tab and segmented control of the card screen.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  /// Language names are shown in their own language, so they stay readable
  /// whichever one is active.
  static const _languageNames = {'ru': 'Русский', 'en': 'English'};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final current =
        ref.watch(settingsProvider).valueOrNull?.languageCode ?? 'ru';

    return MinderScaffold(
      header: DetailHeader(title: l10n.settingsTitle),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screenEdge,
          AppSpacing.blockGap,
          AppSpacing.screenEdge,
          MediaQuery.viewPaddingOf(context).bottom + 24,
        ),
        children: [
          MinderBlock(
            child: Padding(
              padding: const EdgeInsets.only(top: 18, bottom: 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LineSectionTab(title: l10n.settingsLanguage, indent: 18),
                  const SizedBox(height: 21),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 17),
                    child: MinderSegmented<String>(
                      value: current,
                      onChanged: (code) => ref
                          .read(settingsRepositoryProvider)
                          .setLanguage(code),
                      segments: [
                        for (final code in supportedLanguages)
                          Segment(
                            value: code,
                            label: _languageNames[code]!,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Developer-only page with every base widget, to compare them
          // with Figma on the phone. Not shown in release builds.
          if (kDebugMode) ...[
            const SizedBox(height: AppSpacing.blockGap),
            MinderBlock(
              radius: AppRadius.card,
              onTap: () => context.push('/settings/gallery'),
              padding: const EdgeInsets.all(18),
              child: Text(
                l10n.settingsGallery,
                style: context.text.body.copyWith(color: AppColors.primary),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
