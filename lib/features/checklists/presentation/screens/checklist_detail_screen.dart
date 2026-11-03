import 'package:animated_reorderable_list/animated_reorderable_list.dart';
// ReorderableGridDragStartListener не экспортирован из барреля пакета
// в опубликованной версии 1.3.0, поэтому берём его напрямую из src.
// ignore: implementation_imports
import 'package:animated_reorderable_list/src/component/drag_listener.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:vasion/core/database/database_service.dart';
import 'package:vasion/core/theme/app_theme.dart';
import 'package:vasion/shared/models/app_models.dart';

/// Строка списка пунктов: сам пункт или разделитель секции "Выполнено".
sealed class _ChecklistRow {
  const _ChecklistRow();
}

class _ItemRow extends _ChecklistRow {
  final ChecklistItem item;
  const _ItemRow(this.item);
}

class _DividerRow extends _ChecklistRow {
  const _DividerRow();
}

class ChecklistDetailScreen extends ConsumerStatefulWidget {
  final String uid;
  const ChecklistDetailScreen({super.key, required this.uid});

  @override
  ConsumerState<ChecklistDetailScreen> createState() =>
      _ChecklistDetailScreenState();
}

class _ChecklistDetailScreenState extends ConsumerState<ChecklistDetailScreen> {
  Checklist? _checklist;
  List<ChecklistItem> _items = [];
  bool _loading = true;
  final _newItemController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _newItemController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final db = DatabaseService.instance;
    final checklists = await db.getChecklists();
    final checklist = checklists.firstWhere((c) => c.uid == widget.uid);
    final items = await db.getChecklistItems(widget.uid);
    if (mounted) {
      setState(() {
        _checklist = checklist;
        _items = items;
        _loading = false;
      });
    }
  }

  // Прогресс выполнения
  double get _progress {
    if (_items.isEmpty) return 0;
    final completed = _items.where((i) => i.isCompleted).length;
    return completed / _items.length;
  }

  int get _completedCount => _items.where((i) => i.isCompleted).length;

  Future<void> _addItem(String title) async {
    if (title.isEmpty) return;
    final item = ChecklistItem()
      ..uid = const Uuid().v4()
      ..checklistUid = widget.uid
      ..title = title
      ..isCompleted = false
      ..position = _items.length
      ..createdAt = DateTime.now()
      ..updatedAt = DateTime.now()
      ..syncVersion = 1;

    await DatabaseService.instance.saveChecklistItem(item);
    _newItemController.clear();
    await _load();
  }

  Future<void> _toggleItem(ChecklistItem item) async {
    item.isCompleted = !item.isCompleted;
    item.updatedAt = DateTime.now();
    item.syncVersion++;
    await DatabaseService.instance.saveChecklistItem(item);
    await _load();
  }

  Future<void> _uncheckCompletedItems() async {
    final completed = _items.where((item) => item.isCompleted).toList();
    if (completed.isEmpty) return;

    for (final item in completed) {
      item.isCompleted = false;
      item.updatedAt = DateTime.now();
      item.syncVersion++;
      await DatabaseService.instance.saveChecklistItem(item);
    }

    await _load();
  }

  Future<void> _deleteItem(ChecklistItem item) async {
    await DatabaseService.instance.deleteChecklistItem(item.uid);
    await _load();
  }

  Future<void> _deleteChecklist() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(ctx).colorScheme.surface,
        title: const Text('Удалить список'),
        content: const Text(
            'Вы уверены? Это действие удалит весь список и все его пункты.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child:
                const Text('Удалить', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await DatabaseService.instance.deleteChecklist(widget.uid);
    if (mounted) context.pop();
  }

  List<_ChecklistRow> _buildRows() {
    final pending = _items.where((i) => !i.isCompleted).toList();
    final completed = _items.where((i) => i.isCompleted).toList();
    return [
      ...pending.map(_ItemRow.new),
      if (completed.isNotEmpty) const _DividerRow(),
      ...completed.map(_ItemRow.new),
    ];
  }

  Future<void> _reorderRows(int oldIndex, int newIndex) async {
    final rows = _buildRows();
    if (newIndex > oldIndex) newIndex--;

    final movedRow = rows[oldIndex];
    if (movedRow is! _ItemRow) return;

    rows.removeAt(oldIndex);
    rows.insert(newIndex.clamp(0, rows.length), movedRow);

    final reordered = rows.whereType<_ItemRow>().map((r) => r.item).toList();
    for (int i = 0; i < reordered.length; i++) {
      reordered[i].position = i;
      reordered[i].syncVersion++;
      await DatabaseService.instance.saveChecklistItem(reordered[i]);
    }
    _items = reordered;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final completed = _items.where((i) => i.isCompleted).toList();
    final rows = _buildRows();

    return Scaffold(
      appBar: AppBar(
        title: Text(_checklist?.title ?? ''),
        actions: [
          IconButton(
            tooltip: 'Удалить список',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () async {
              await _deleteChecklist();
            },
          ),
          if (_items.isNotEmpty)
            TextButton(
              onPressed: () async {
                // Очистить выполненные
                for (final item in completed) {
                  await _deleteItem(item);
                }
              },
              child: Text(
                'Очистить выполненные',
                style: TextStyle(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  fontSize: 13,
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // Прогресс-бар
          if (_items.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '$_completedCount из ${_items.length} выполнено',
                        style: theme.textTheme.bodySmall,
                      ),
                      Text(
                        '${(_progress * 100).toInt()}%',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.yellow,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: _progress,
                      backgroundColor:
                          theme.colorScheme.outline.withValues(alpha: 0.3),
                      valueColor:
                          const AlwaysStoppedAnimation(AppColors.yellow),
                      minHeight: 4,
                    ),
                  ),
                ],
              ),
            ),

          // Кнопка завершения дня (снимает галочки, не удаляя пункты)
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, -0.15),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
              child: _completedCount > 0
                  ? Padding(
                      key: const ValueKey('finish-today-button'),
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                      child:
                          _FinishTodayButton(onPressed: _uncheckCompletedItems),
                    )
                  : const SizedBox(
                      width: double.infinity,
                      key: ValueKey('finish-today-empty'),
                    ),
            ),
          ),

          // Поле ввода нового пункта
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _newItemController,
                    decoration: const InputDecoration(
                      hintText: 'Добавить пункт...',
                      prefixIcon: Icon(Icons.add, size: 20),
                    ),
                    onSubmitted: _addItem,
                    textInputAction: TextInputAction.done,
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => _addItem(_newItemController.text),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.yellow,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.arrow_upward,
                        color: Colors.black, size: 20),
                  ),
                ),
              ],
            ),
          ),

          // Список пунктов
          Expanded(
            child: AnimatedReorderableListView<_ChecklistRow>(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              items: rows,
              isSameItem: (a, b) => switch ((a, b)) {
                (_ItemRow a, _ItemRow b) => a.item.uid == b.item.uid,
                (_DividerRow _, _DividerRow _) => true,
                _ => false,
              },
              buildDefaultDragHandles: false,
              enterTransition: [
                FadeIn(duration: const Duration(milliseconds: 250)),
                SlideInUp(duration: const Duration(milliseconds: 250)),
              ],
              exitTransition: [
                FadeIn(duration: const Duration(milliseconds: 250)),
                SlideInDown(duration: const Duration(milliseconds: 250)),
              ],
              insertDuration: const Duration(milliseconds: 250),
              removeDuration: const Duration(milliseconds: 250),
              onReorder: _reorderRows,
              itemBuilder: (ctx, index) {
                final row = rows[index];
                if (row is _DividerRow) {
                  return const _SectionDivider(
                    key: ValueKey('divider'),
                    label: 'Выполнено',
                  );
                }
                final item = (row as _ItemRow).item;
                return _ItemTile(
                  key: ValueKey(item.uid),
                  index: index,
                  item: item,
                  onToggle: () => _toggleItem(item),
                  onDelete: () => _deleteItem(item),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FinishTodayButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _FinishTodayButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Material(
        color: AppColors.yellow,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onPressed,
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle_rounded, color: Colors.black, size: 20),
                SizedBox(width: 8),
                Text(
                  'Завершить на сегодня',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ItemTile extends StatelessWidget {
  final int index;
  final ChecklistItem item;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const _ItemTile({
    super.key,
    required this.index,
    required this.item,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: item.isCompleted
            ? theme.colorScheme.outline.withValues(alpha: 0.05)
            : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: item.isCompleted
              ? theme.colorScheme.outline.withValues(alpha: 0.3)
              : theme.colorScheme.outline,
        ),
      ),
      child: ListTile(
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
        leading: GestureDetector(
          onTap: onToggle,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: item.isCompleted ? AppColors.yellow : Colors.transparent,
              border: Border.all(
                color: item.isCompleted
                    ? AppColors.yellow
                    : theme.colorScheme.outline,
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(6),
            ),
            child: item.isCompleted
                ? const Icon(Icons.check, size: 14, color: Colors.black)
                : null,
          ),
        ),
        title: Text(
          item.title,
          style: theme.textTheme.bodyMedium?.copyWith(
            decoration: item.isCompleted ? TextDecoration.lineThrough : null,
            color: item.isCompleted
                ? theme.colorScheme.onSurface.withValues(alpha: 0.4)
                : null,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: onDelete,
              tooltip: 'Удалить пункт',
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.delete_outline_rounded, size: 18),
            ),
            ReorderableGridDragStartListener(
              index: index,
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(Icons.drag_handle, size: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionDivider extends StatelessWidget {
  final String label;
  const _SectionDivider({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(child: Divider(color: theme.colorScheme.outline)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(label, style: theme.textTheme.bodySmall),
          ),
          Expanded(child: Divider(color: theme.colorScheme.outline)),
        ],
      ),
    );
  }
}
