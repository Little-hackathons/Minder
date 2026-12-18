import 'package:flutter/material.dart';
import 'package:minder/core/theme/app_theme.dart';

bool wideLayout(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= 860;

Duration motionTime(BuildContext context, int milliseconds) =>
    MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Duration(milliseconds: milliseconds);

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
    this.resizeForKeyboard = false,
    this.background = true,
  });

  final Widget header;
  final Widget body;

  /// Shrinks the body above the keyboard. Only for screens with a text
  /// field in the body: otherwise a dialog's keyboard would relayout the
  /// whole screen under it on every frame of the keyboard animation.
  final bool resizeForKeyboard;

  /// Paints the gradient. Tab screens pass false: the shell paints one
  /// fixed background behind them, so it doesn't move when tabs slide.
  final bool background;

  /// Space to leave under scrollable content so the floating navigation
  /// does not cover the last item.
  static double navInset(BuildContext context) => wideLayout(context)
      ? 24
      : MediaQuery.viewPaddingOf(context).bottom +
          AppSpacing.bottomNavHeight +
          32;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        Expanded(child: SafeArea(top: false, bottom: false, child: body)),
      ],
    );
    return Scaffold(
      resizeToAvoidBottomInset: resizeForKeyboard,
      backgroundColor: background ? null : Colors.transparent,
      body: background ? MinderBackground(child: content) : content,
    );
  }
}
