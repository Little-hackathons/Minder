import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Icons exported 1:1 from the Figma design (Page 2) into assets/icons.
enum AppIcons {
  settings('settings');

  const AppIcons(this.file);
  final String file;

  String get asset => 'assets/icons/$file.svg';
}

/// Draws a Figma icon. With [color] a single-colour icon is recoloured;
/// without it the icon keeps the colours it has in the design.
class AppIcon extends StatelessWidget {
  const AppIcon(this.icon, {super.key, this.size, this.color});

  final AppIcons icon;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      icon.asset,
      width: size,
      height: size,
      colorFilter:
          color == null ? null : ColorFilter.mode(color!, BlendMode.srcIn),
    );
  }
}
