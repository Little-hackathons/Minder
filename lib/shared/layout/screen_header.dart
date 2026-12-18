import 'package:minder/shared/layout/minder_scaffold.dart';
import 'package:minder/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:minder/core/theme/app_theme.dart';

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
    return SafeArea(
        bottom: false,
        child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 10, 10, 10),
            child: Row(children: [
              Expanded(
                  child: Text(title,
                      style: context.text.titleScreen
                          .copyWith(fontWeight: FontWeight.w600))),
              const SettingsButton(),
            ])));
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
    return SafeArea(
        bottom: false,
        child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 8, 8),
            child: Row(children: [
              BackButton(onPressed: onBack ?? () => _defaultBack(context)),
              const SizedBox(width: 6),
              Expanded(
                  child: Text(title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleScreen.copyWith(
                          fontSize: 21, fontWeight: FontWeight.w600))),
              if (trailing != null) trailing!,
            ])));
  }

  static void _defaultBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }
}

class SettingsButton extends StatelessWidget {
  const SettingsButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: context.l10n.settingsTitle,
        onPressed: () => context.push('/settings'),
        icon: const Icon(Icons.settings_outlined),
      );
}
