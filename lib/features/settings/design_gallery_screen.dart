import 'package:flutter/material.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/shared/widgets/action_panel.dart';
import 'package:minder/shared/widgets/app_icon.dart';
import 'package:minder/shared/widgets/bottom_nav.dart';
import 'package:minder/shared/widgets/empty_state.dart';
import 'package:minder/shared/widgets/main_shell.dart';
import 'package:minder/shared/widgets/minder_block.dart';
import 'package:minder/shared/widgets/minder_buttons.dart';
import 'package:minder/shared/widgets/minder_dialog.dart';
import 'package:minder/shared/widgets/minder_scaffold.dart';
import 'package:minder/shared/widgets/progress_block.dart';
import 'package:minder/shared/widgets/screen_header.dart';
import 'package:minder/shared/widgets/task_row.dart';

/// Debug-only page with every base widget of the design system, used to
/// compare them with Figma on a real device. Uses sample data only.
class DesignGalleryScreen extends StatefulWidget {
  const DesignGalleryScreen({super.key});

  @override
  State<DesignGalleryScreen> createState() => _DesignGalleryScreenState();
}

class _DesignGalleryScreenState extends State<DesignGalleryScreen> {
  final _done = <int>{1};
  bool _panelOpen = false;
  NavTab _tab = NavTab.home;

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(8, 24, 8, 8),
        child: Text(
          text,
          style: context.text.caption.copyWith(color: AppColors.grey),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return MinderScaffold(
      header: const DetailHeader(title: 'Витрина'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenEdge,
          0,
          AppSpacing.screenEdge,
          48,
        ),
        children: [
          _label('Типографика'),
          Text('Display/Совет', style: text.display),
          Text('Title/Экран', style: text.titleScreen),
          Text('Title/Секция', style: text.titleSection),
          Text('Title/Объект', style: text.titleObject),
          Text('Body/Основной', style: text.body),
          Text('Body/Карточка', style: text.bodyCard),
          Text('Label/Акцент 7:00-11:00', style: text.labelAccent),
          Text('Label/Тег Высокий', style: text.labelTag),
          Text('Number 14', style: text.number),
          Text('Caption понедельник, 5 октября', style: text.caption),
          _label('Цвета'),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final color in [
                AppColors.primary,
                AppColors.darkened,
                AppColors.grey,
                AppColors.white,
                AppColors.block,
                AppColors.shadow,
                ...Urgency.values.map((u) => u.color),
              ])
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(AppRadius.card),
                    border: Border.all(color: AppColors.darkened),
                  ),
                ),
            ],
          ),
          _label('Иконки'),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final icon in AppIcons.values)
                SizedBox.square(
                  dimension: 40,
                  child: Center(
                    child: AppIcon(icon, size: 28, color: AppColors.primary),
                  ),
                ),
            ],
          ),
          _label('Блок с заголовком-вкладкой и плашкой'),
          MinderBlock(
            onTap: () {},
            child: const SizedBox(
              height: 162,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionTab(title: 'Девять дел', chevron: true),
                  Spacer(),
                  CornerBadge(label: '1/9 завершено'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: MinderBlock(
                  onTap: () {},
                  child: const SizedBox(
                    height: 120,
                    child: Column(
                      children: [
                        SectionTab(
                          title: 'Списки',
                          chevron: true,
                          fullWidth: true,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 27),
              Expanded(
                child: MinderBlock(
                  onTap: () {},
                  child: const SizedBox(
                    height: 120,
                    child: Column(
                      children: [
                        SectionTab(
                          title: 'Матрица',
                          chevron: true,
                          fullWidth: true,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          _label('Блок прогресса'),
          const ProgressBlock(
            headline: 'Осталось: 10 мин',
            countLabel: '8 из 13 выполнено',
            done: 8,
            total: 13,
          ),
          _label('Строки задач'),
          for (final (i, title, time) in [
            (0, 'Зарядка для тела', '5 мин'),
            (1, 'Выпить воды', '10 сек'),
            (2, 'Посмотреть видео с актёрскими упражнениями', '1 ч 30 мин'),
          ]) ...[
            TaskRow(
              title: title,
              duration: time,
              done: _done.contains(i),
              onToggle: (v) => setState(
                () => v ? _done.add(i) : _done.remove(i),
              ),
              trailing: _done.contains(i) ? null : const DragHandleBars(),
            ),
            const SizedBox(height: AppSpacing.rowGap),
          ],
          _label('Панель действий'),
          _panelOpen
              ? ActionPanel(
                  onClose: () => setState(() => _panelOpen = false),
                  actions: [
                    PanelAction(
                      icon: AppIcons.clock,
                      label: 'Время',
                      onTap: () {},
                    ),
                    PanelAction(
                      icon: AppIcons.edit,
                      label: 'Изменить',
                      onTap: () {},
                    ),
                    PanelAction(
                      icon: AppIcons.trash,
                      label: 'Удалить',
                      onTap: () {},
                    ),
                  ],
                )
              : MinderBlock(
                  radius: AppRadius.card,
                  child: SizedBox(
                    height: 54,
                    child: Row(
                      children: [
                        const SizedBox(width: 17),
                        const AppIcon(
                          AppIcons.listTimed,
                          size: 22,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: 'Утренний  ',
                                  style: text.titleObject,
                                ),
                                WidgetSpan(
                                  alignment: PlaceholderAlignment.middle,
                                  child: Text(
                                    '7:00-11:00',
                                    style: text.labelAccent.copyWith(
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        KebabButton(
                          onPressed: () => setState(() => _panelOpen = true),
                        ),
                      ],
                    ),
                  ),
                ),
          const SizedBox(height: AppSpacing.rowGap),
          ActionPanel(
            color: AppColors.stage1,
            bordered: true,
            onClose: () {},
            actions: [
              PanelAction(
                  icon: AppIcons.move, label: 'Переместить', onTap: () {}),
              PanelAction(icon: AppIcons.trash, label: 'Удалить', onTap: () {}),
            ],
          ),
          _label('Кнопки'),
          Wrap(
            spacing: 9,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SquareIconButton(
                icon: AppIcons.clock,
                primary: false,
                iconSize: 33,
                onPressed: () {},
              ),
              SquareIconButton(icon: AppIcons.plus, onPressed: () {}),
              WideButton(label: 'Сбросить список', onPressed: () {}),
            ],
          ),
          const SizedBox(height: 12),
          const Center(
            child: WideButton(label: 'Завершить день', onPressed: null),
          ),
          _label('Диалоги и шторка'),
          Wrap(
            spacing: 9,
            runSpacing: 9,
            children: [
              WideButton(
                label: 'Новый список',
                onPressed: () => showTextInputDialog(
                  context,
                  title: 'Новый список',
                  hint: 'Название списка...',
                  confirmLabel: 'Создать',
                ),
              ),
              WideButton(
                label: 'Удалить?',
                onPressed: () => showConfirmDialog(
                  context,
                  title: 'Удалить?',
                  message: 'Это действие нельзя отменить',
                  confirmLabel: 'Удалить',
                ),
              ),
              WideButton(
                label: 'Новый элемент',
                onPressed: () => showNewElementSheet(context),
              ),
            ],
          ),
          _label('Пустое состояние'),
          SizedBox(
            height: 380,
            child: EmptyState(
              icon: AppIcons.emptyLists,
              title: 'Нет списков',
              hint: 'Создай первый список',
              onAdd: () {},
            ),
          ),
          _label('Нижняя панель'),
          MinderBottomNav(
            current: _tab,
            onSelect: (tab) => setState(() => _tab = tab),
            onFab: () {},
          ),
        ],
      ),
    );
  }
}
