import 'package:minder/shared/widgets/minder_scaffold.dart';
import 'package:minder/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/shared/widgets/app_icon.dart';
import 'package:minder/shared/widgets/settings_button.dart';

/// «Верхняя панель»: the dark plate under the status bar with rounded
/// bottom corners. Both header variants below are built on it.
class _HeaderPlate extends StatelessWidget {
  const _HeaderPlate({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.viewPaddingOf(context).top;
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.block,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(AppRadius.block),
        ),
      ),
      // 8 px of air under the status bar before the header's content.
      padding: EdgeInsets.only(top: top + 8),
      child: SizedBox(height: 63, child: child),
    );
  }
}

/// Header of a top-level screen: logo, title, optional subtitle (the date on
/// the home screen) and the settings button.
class TopLevelHeader extends StatelessWidget {
  const TopLevelHeader(
      {super.key, required this.title, this.subtitle, this.desktopAction});

  final String title;
  final String? subtitle;
  final Widget? desktopAction;

  @override
  Widget build(BuildContext context) {
    if (wideLayout(context)) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
        child: Row(children: [
          Expanded(
              child: Text(subtitle == null ? title : context.l10n.navHome,
                  style: context.text.titleScreen)),
          if (desktopAction != null) desktopAction!,
          if (subtitle != null)
            Text(subtitle!,
                style: context.text.body.copyWith(color: AppColors.grey)),
        ]),
      );
    }
    return _HeaderPlate(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(30, 0, 27, 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.button),
                boxShadow: AppShadows.logo,
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(
                'assets/images/minder_logo.png',
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleScreen,
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.caption.copyWith(
                        color: AppColors.grey,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            const SettingsButton(),
          ],
        ),
      ),
    );
  }
}

/// Header of a nested screen: lime back chevron, title and an optional
/// trailing action (trash icon, «Очистить готовые»).
class DetailHeader extends StatelessWidget {
  const DetailHeader({
    super.key,
    required this.title,
    this.trailing,
    this.onBack,
  });

  final String title;
  final Widget? trailing;

  /// Defaults to popping the route (or going home if there is nothing to pop).
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    if (wideLayout(context)) {
      return Padding(
          padding: const EdgeInsets.fromLTRB(16, 22, 24, 16),
          child: Row(children: [
            BackButton(onPressed: onBack ?? () => _defaultBack(context)),
            const SizedBox(width: 8),
            Expanded(
                child: Text(title,
                    style: context.text.titleScreen,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis)),
            if (trailing != null) trailing!,
          ]));
    }
    return _HeaderPlate(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 13, 14),
        child: Row(
          children: [
            SizedBox.square(
              dimension: 48,
              child: IconButton(
                padding: EdgeInsets.zero,
                onPressed: onBack ?? () => _defaultBack(context),
                icon: const AppIcon(
                  AppIcons.back,
                  size: 20,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 28),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleScreen,
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 8), trailing!],
          ],
        ),
      ),
    );
  }

  static void _defaultBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }
}
