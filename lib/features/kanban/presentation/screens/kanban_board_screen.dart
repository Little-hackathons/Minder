import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import 'package:vasion/core/database/database_service.dart';
import 'package:vasion/core/theme/app_theme.dart';
import 'package:vasion/shared/models/app_models.dart';

bool _isCompletedColumnTitle(String title) {
  final normalized = title.trim().toLowerCase();
  return normalized == 'готово' ||
      normalized == 'выполненные' ||
      normalized == 'выполнено' ||
      normalized == 'done' ||
      normalized == 'completed';
}

class KanbanBoardScreen extends ConsumerStatefulWidget {
  final String boardUid;
  const KanbanBoardScreen({super.key, required this.boardUid});

  @override
  ConsumerState<KanbanBoardScreen> createState() => _KanbanBoardScreenState();
}

class _KanbanBoardScreenState extends ConsumerState<KanbanBoardScreen> {
  KanbanBoard? _board;
  List<KanbanColumn> _columns = [];
  Map<String, List<KanbanCard>> _cards = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final db = DatabaseService.instance;
    final boards = await db.getBoards();
    final board = boards.firstWhere((b) => b.uid == widget.boardUid);
    final columns = await db.getColumns(widget.boardUid);

    final Map<String, List<KanbanCard>> cards = {};
    for (final col in columns) {
      cards[col.uid] = await db.getCards(col.uid);
    }

    if (mounted) {
      setState(() {
        _board = board;
        _columns = columns;
        _cards = cards;
        _loading = false;
      });
    }
  }

  Future<void> _addColumn() async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => _InputDialog(
        title: 'Новая колонка',
        hint: 'Название колонки',
        controller: controller,
      ),
    );
    if (result != null && result.isNotEmpty) {
      final col = KanbanColumn()
        ..uid = const Uuid().v4()
        ..boardUid = widget.boardUid
        ..title = result
        ..position = _columns.length
        ..colorValue = Colors.transparent.value
        ..createdAt = DateTime.now()
        ..updatedAt = DateTime.now()
        ..syncVersion = 1;
      await DatabaseService.instance.saveColumn(col);
      await _load();
    }
  }

  Future<void> _addCard(String columnUid) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => _InputDialog(
        title: 'Новая карточка',
        hint: 'Название задачи',
        controller: controller,
      ),
    );
    if (result != null && result.isNotEmpty) {
      final cards = _cards[columnUid] ?? [];
      final isCompleted = _isCompletedColumn(columnUid);
      final card = KanbanCard()
        ..uid = const Uuid().v4()
        ..columnUid = columnUid
        ..boardUid = widget.boardUid
        ..title = result
        ..description = ''
        ..position = cards.length
        ..priority = 0
        ..colorValue = Colors.transparent.value
        ..isCompleted = isCompleted
        ..createdAt = DateTime.now()
        ..updatedAt = DateTime.now()
        ..syncVersion = 1;
      await DatabaseService.instance.saveCard(card);
      await _load();
    }
  }

  Future<void> _moveCard(
    KanbanCard card,
    String targetColumnUid,
    int targetPosition,
  ) async {
    card.columnUid = targetColumnUid;
    card.position = targetPosition;
    card.isCompleted = _isCompletedColumn(targetColumnUid);
    card.updatedAt = DateTime.now();
    card.syncVersion++;
    await DatabaseService.instance.saveCard(card);
    await _load();
  }

  bool _isCompletedColumn(String columnUid) {
    for (final column in _columns) {
      if (column.uid == columnUid) {
        return _isCompletedColumnTitle(column.title);
      }
    }
    return false;
  }

  Future<void> _deleteBoard() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(ctx).colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        title: const Text('Удалить доску?'),
        content: const Text('Будут удалены все колонки и карточки внутри'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Удалить',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await DatabaseService.instance.deleteBoard(widget.boardUid);
      if (!mounted) return;

      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/kanban');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 700;

    return Scaffold(
      appBar: AppBar(
        title: Text(_board?.title ?? ''),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/kanban');
            }
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            color: AppColors.error,
            onPressed: _deleteBoard,
          ),
          TextButton.icon(
            onPressed: _addColumn,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Колонка'),
            style: TextButton.styleFrom(foregroundColor: AppColors.yellow),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _columns.isEmpty
              ? _EmptyBoard(onAddColumn: _addColumn)
              : ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  itemCount: _columns.length + 1,
                  itemBuilder: (ctx, i) {
                    if (i == _columns.length) {
                      return _AddColumnButton(onTap: _addColumn);
                    }
                    final col = _columns[i];
                    final cards = _cards[col.uid] ?? [];
                    return _KanbanColumn(
                      column: col,
                      cards: cards,
                      allColumns: _columns,
                      isDesktop: isDesktop,
                      onAddCard: () => _addCard(col.uid),
                      onMoveCard: _moveCard,
                      onCardTap: (card) async {
                        await context.push(
                            '/kanban/${widget.boardUid}/card/${card.uid}');
                        if (mounted) {
                          await _load();
                        }
                      },
                      onReload: _load,
                    );
                  },
                ),
    );
  }
}

// ─── КОЛОНКА ─────────────────────────────────────────────────────────────────

class _KanbanColumn extends StatelessWidget {
  final KanbanColumn column;
  final List<KanbanCard> cards;
  final List<KanbanColumn> allColumns;
  final bool isDesktop;
  final VoidCallback onAddCard;
  final Function(KanbanCard, String, int) onMoveCard;
  final Function(KanbanCard) onCardTap;
  final VoidCallback onReload;

  const _KanbanColumn({
    required this.column,
    required this.cards,
    required this.allColumns,
    required this.isDesktop,
    required this.onAddCard,
    required this.onMoveCard,
    required this.onCardTap,
    required this.onReload,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colWidth = isDesktop ? 300.0 : 260.0;

    return Container(
      width: colWidth,
      margin: const EdgeInsets.only(right: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Заголовок колонки
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.lightCard,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.yellow,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    column.title,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.darkBorder,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Text(
                    '${cards.length}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Карточки + кнопка добавления
          Expanded(
            child: DragTarget<Map<String, dynamic>>(
              onAcceptWithDetails: (details) {
                final data = details.data;
                final card = data['card'] as KanbanCard;
                onMoveCard(card, column.uid, cards.length);
              },
              builder: (ctx, candidateData, rejectedData) {
                final isHighlighted = candidateData.isNotEmpty;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: isHighlighted
                        ? AppColors.yellowDim
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: cards.length + 1, // +1 для кнопки
                    itemBuilder: (ctx, i) {
                      // Последний элемент - кнопка добавления
                      if (i == cards.length) {
                        return GestureDetector(
                          onTap: onAddCard,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: isDark ? AppColors.darkCard : AppColors.lightCard,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_rounded,
                                  size: 16,
                                  color: theme.colorScheme.onSurface.withOpacity(0.4),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Добавить карточку',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurface.withOpacity(0.4),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }
                      // Элементы с карточками
                      return _KanbanCardWidget(
                        card: cards[i],
                        onTap: () => onCardTap(cards[i]),
                        onMoveToColumn: (targetColUid) =>
                            onMoveCard(cards[i], targetColUid, 0),
                        allColumns: allColumns,
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ─── КАРТОЧКА ────────────────────────────────────────────────────────────────

class _KanbanCardWidget extends StatelessWidget {
  final KanbanCard card;
  final VoidCallback onTap;
  final Function(String) onMoveToColumn;
  final List<KanbanColumn> allColumns;

  const _KanbanCardWidget({
    required this.card,
    required this.onTap,
    required this.onMoveToColumn,
    required this.allColumns,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Draggable<Map<String, dynamic>>(
      data: {'card': card},
      feedback: Material(
        color: Colors.transparent,
        child: SizedBox(
          width: 260,
          child: _CardContent(
            card: card,
            isDark: isDark,
            theme: theme,
            opacity: 0.85,
          ),
        ),
      ),
      childWhenDragging: Opacity(
          opacity: 0.3,
          child: _CardContent(card: card, isDark: isDark, theme: theme)),
      child: GestureDetector(
        onTap: onTap,
        onLongPress: () => _showMoveMenu(context),
        child: _CardContent(card: card, isDark: isDark, theme: theme),
      ),
    );
  }

  void _showMoveMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.darkBorder,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Переместить в колонку',
                style: Theme.of(ctx).textTheme.titleMedium),
            const SizedBox(height: 12),
            ...allColumns
                .where((col) => col.uid != card.columnUid)
                .map((col) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.arrow_forward_rounded,
                          color: AppColors.yellow),
                      title: Text(col.title),
                      onTap: () {
                        Navigator.pop(ctx);
                        onMoveToColumn(col.uid);
                      },
                    )),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _CardContent extends StatelessWidget {
  final KanbanCard card;
  final bool isDark;
  final ThemeData theme;
  final double opacity;

  const _CardContent({
    required this.card,
    required this.isDark,
    required this.theme,
    this.opacity = 1.0,
  });

  Color _priorityColor(int p) {
    switch (p) {
      case 3:
        return AppColors.priorityHigh;
      case 2:
        return AppColors.priorityMedium;
      case 1:
        return AppColors.priorityLow;
      default:
        return Colors.transparent;
    }
  }

  String _priorityLabel(int p) {
    switch (p) {
      case 3:
        return 'Высокий';
      case 2:
        return 'Средний';
      case 1:
        return 'Низкий';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasPriority = card.priority > 0;
    final hasDue = card.dueDate != null;
    final isOverdue = hasDue && card.dueDate!.isBefore(DateTime.now());
    final priorityColor = _priorityColor(card.priority);

    return Opacity(
      opacity: opacity,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : AppColors.lightCard,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: hasPriority
                ? Border.all(
                    color: priorityColor.withOpacity(0.3),
                    width: 1,
                  )
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Цветная полоска приоритета сверху
              if (hasPriority)
                Container(
                  width: double.infinity,
                  height: 3,
                  decoration: BoxDecoration(
                    color: priorityColor,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(AppRadius.md),
                    ),
                  ),
                ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    card.title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      decoration:
                          card.isCompleted ? TextDecoration.lineThrough : null,
                      color: card.isCompleted
                          ? theme.colorScheme.onSurface.withOpacity(0.4)
                          : null,
                    ),
                  ),
                  if (card.description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      card.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                  const SizedBox(height: 8),
                  // Теги приоритета и дедлайна
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      if (hasPriority)
                        _Tag(
                          label: _priorityLabel(card.priority),
                          color: priorityColor,
                        ),
                      if (hasDue)
                        _Tag(
                          label:
                              DateFormat('d MMM', 'ru').format(card.dueDate!),
                          color: isOverdue
                              ? AppColors.error
                              : AppColors.darkTextSecondary,
                          icon: isOverdue
                              ? Icons.warning_rounded
                              : Icons.calendar_today_rounded,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;

  const _Tag({required this.label, required this.color, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 10, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _AddColumnButton extends StatelessWidget {
  final VoidCallback onTap;
  const _AddColumnButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 200,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: AppColors.darkBorder,
            style: BorderStyle.solid,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.add_rounded, color: AppColors.yellow, size: 28),
            const SizedBox(height: 8),
            Text(
              'Новая колонка',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.yellow,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyBoard extends StatelessWidget {
  final VoidCallback onAddColumn;
  const _EmptyBoard({required this.onAddColumn});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.view_kanban_outlined,
              size: 64, color: AppColors.yellow.withOpacity(0.25)),
          const SizedBox(height: 16),
          Text('Доска пуста',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.35),
              )),
          const SizedBox(height: 8),
          Text('Создай первую колонку', style: theme.textTheme.bodySmall),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: onAddColumn,
            icon: const Icon(Icons.add),
            label: const Text('Создать колонку'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.yellow,
              foregroundColor: Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}

class _InputDialog extends StatelessWidget {
  final String title;
  final String hint;
  final TextEditingController controller;

  const _InputDialog({
    required this.title,
    required this.hint,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      backgroundColor: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      title: Text(title),
      content: TextField(
        controller: controller,
        autofocus: true,
        decoration: InputDecoration(hintText: hint),
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Отмена',
              style: TextStyle(
                color: theme.colorScheme.onSurface.withOpacity(0.5),
              )),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, controller.text),
          child:
              const Text('Создать', style: TextStyle(color: AppColors.yellow)),
        ),
      ],
    );
  }
}
