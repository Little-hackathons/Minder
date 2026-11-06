import 'package:flutter/material.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/l10n/l10n.dart';
import 'package:minder/shared/widgets/minder_scaffold.dart';
import 'package:minder/shared/widgets/screen_header.dart';

/// «Девять дел» (1-3-5). Placeholder until its step of phase 4.
class NineScreen extends StatelessWidget {
  const NineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MinderScaffold(
      header: DetailHeader(title: context.l10n.homeNine),
      body: Center(
        child: Text(
          context.l10n.commonComingSoon,
          style: context.text.body.copyWith(color: AppColors.grey),
        ),
      ),
    );
  }
}
