import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Icons exported 1:1 from the Figma design (Page 2) into assets/icons.
/// Every icon is single-coloured, so [AppIcon.color] can recolour it.
enum AppIcons {
  settings('settings'),
  navHome('nav_home'),
  navLists('nav_lists'),
  navKanban('nav_kanban'),
  navMatrix('nav_matrix'),
  plus('plus'),
  chevronRight('chevron_right'),
  back('back'),
  sheetList('sheet_list'),
  sheetKanban('sheet_kanban'),
  sheetMatrix('sheet_matrix'),
  clock('clock'),
  edit('edit'),
  trash('trash'),
  kebab('kebab'),
  move('move'),
  listTimed('list_timed'),
  listPlain('list_plain'),
  checkbox('checkbox'),
  checkboxChecked('checkbox_checked'),
  emptyLists('empty_lists'),
  emptyKanban('empty_kanban'),
  axisUp('axis_up'),
  axisLeft('axis_left'),
  lightning('lightning'),
  nineGlyph('nine_glyph'),
  chevronDown('chevron_down'),
  close('close');

  const AppIcons(this.file);
  final String file;

  String get asset => 'assets/icons/$file.svg';
}

/// Draws a Figma icon. [size] sets the width; the height follows the
/// icon's own aspect ratio unless [height] is given.
///
/// [color] is baked into the vector picture through a [ColorMapper]
/// instead of a `colorFilter`: vector_graphics paints a colour filter
/// with a `saveLayer`, an extra offscreen render pass per icon per frame.
class AppIcon extends StatelessWidget {
  const AppIcon(this.icon, {super.key, this.size, this.height, this.color});

  final AppIcons icon;
  final double? size;
  final double? height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SvgPicture(
      SvgAssetLoader(
        icon.asset,
        colorMapper: color == null ? null : _Tint(color!),
      ),
      width: size,
      height: height,
    );
  }
}

/// Recolours a single-coloured icon: every paint takes [color], keeping
/// its own alpha. White is left alone: in these exports it only appears
/// as mask content (edit.svg), where it means "show", not a colour.
@immutable
class _Tint extends ColorMapper {
  const _Tint(this.color);

  final Color color;

  static const _white = Color(0xFFFFFFFF);

  @override
  Color substitute(
    String? id,
    String elementName,
    String attributeName,
    Color color,
  ) {
    if (color.toARGB32() == _white.toARGB32()) return color;
    return this.color.withValues(alpha: this.color.a * color.a);
  }

  // Part of the picture cache key: equal tints share one parsed picture.
  @override
  bool operator ==(Object other) => other is _Tint && other.color == color;

  @override
  int get hashCode => color.hashCode;
}
