import 'package:flutter/material.dart';
import 'package:minder/core/theme/app_theme.dart';

/// «Фон»: the screen gradient #212121 → #121212 (CSS angle ≈ 200°).
class MinderBackground extends StatelessWidget {
  const MinderBackground({super.key, this.child});

  final Widget? child;

  static const gradient = LinearGradient(
    begin: Alignment(0.35, -0.94),
    end: Alignment(-0.35, 0.94),
    colors: [AppColors.backgroundTop, AppColors.backgroundBottom],
  );

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: gradient),
      child: child,
    );
  }
}

/// A screen: gradient background, a header fixed at the top and a body.
///
/// The bottom navigation floats above the body (it lives in the shell), so
/// scrollable bodies add [MinderScaffold.navInset] as bottom padding.
class MinderScaffold extends StatelessWidget {
  const MinderScaffold({
    super.key,
    required this.header,
    required this.body,
  });

  final Widget header;
  final Widget body;

  /// Space to leave under scrollable content so the floating navigation
  /// does not cover the last item.
  static double navInset(BuildContext context) =>
      MediaQuery.viewPaddingOf(context).bottom +
      AppSpacing.bottomNavHeight +
      32;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: MinderBackground(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}
