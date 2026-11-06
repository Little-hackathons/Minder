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
class AppIcon extends StatelessWidget {
  const AppIcon(this.icon, {super.key, this.size, this.height, this.color});

  final AppIcons icon;
  final double? size;
  final double? height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      icon.asset,
      width: size,
      height: height,
      colorFilter:
          color == null ? null : ColorFilter.mode(color!, BlendMode.srcIn),
    );
  }
}
