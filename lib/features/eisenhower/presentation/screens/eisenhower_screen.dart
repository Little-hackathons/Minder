import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:vasion/core/database/database_service.dart';
import 'package:vasion/core/theme/app_theme.dart';
import 'package:vasion/shared/models/app_models.dart';

class EisenhowerScreen extends ConsumerStatefulWidget {
  const EisenhowerScreen({super.key});

  @override
  ConsumerState<EisenhowerScreen> createState() => _EisenhowerScreenState();
}

class _EisenhowerScreenState extends ConsumerState<EisenhowerScreen> {
  Map<int, List<EisenhowerTask>> _tasksByQuadrant = {
    1: [],
    2: [],
    3: [],
    4: [],
  };
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final db = DatabaseService.instance;
    final Map<int, List<EisenhowerTask>> result = {};
    for (int q = 1; q <= 4; q++) {
      result[q] = await db.getTasksByQuadrant(q);
    }

    if (mounted) {
      setState(() {
        _tasksByQuadrant = result;
        _loading = false;
      });
    }
  }

  Future<void> _addTask(int quadrant) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(ctx).colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        title: Text(_quadrantTitle(quadrant)),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Название задачи'),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Отмена',
                style: TextStyle(
                  color: Theme.of(ctx).colorScheme.onSurface.withOpacity(0.5),
                )),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Добавить',
                style: TextStyle(color: AppColors.yellow)),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      final task = EisenhowerTask()
        ..uid = const Uuid().v4()
        ..title = result
        ..description = ''
        ..quadrant = quadrant
        ..isCompleted = false
        ..position = _tasksByQuadrant[quadrant]!.length
        ..createdAt = DateTime.now()
        ..updatedAt = DateTime.now()
        ..syncVersion = 1;
      await DatabaseService.instance.saveTask(task);
      await _load();
    }
  }

  Future<void> _moveTask(EisenhowerTask task, int newQuadrant) async {
    task.quadrant = newQuadrant;
    task.updatedAt = DateTime.now();
    task.syncVersion++;
    await DatabaseService.instance.saveTask(task);
    await _load();
  }

  Future<void> _toggleTask(EisenhowerTask task) async {
    task.isCompleted = !task.isCompleted;
    task.updatedAt = DateTime.now();
    task.syncVersion++;
    await DatabaseService.instance.saveTask(task);
    await _load();
  }

  Future<void> _deleteTask(EisenhowerTask task) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(ctx).colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        title: const Text('Удалить задачу?'),
        content: const Text('Это действие нельзя отменить'),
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

    if (confirm == true) {
      await DatabaseService.instance.deleteTask(task.uid);
      await _load();
    }
  }

  Future<void> _convertToKanban(EisenhowerTask task) async {
    // Получаем первую доску или создаём
    final boards = await DatabaseService.instance.getBoards();
    if (boards.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Сначала создай хотя бы одну доску')),
      );
      return;
    }

    // Показываем выбор доски
    final board = await showDialog<KanbanBoard>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(ctx).colorScheme.surface,
        title: const Text('Выбери доску'),
        content: SizedBox(
          width: 300,
          child: ListView(
            shrinkWrap: true,
            children: boards
                .map((b) => ListTile(
                      title: Text(b.title),
                      onTap: () => Navigator.pop(ctx, b),
                    ))
                .toList(),
          ),
        ),
      ),
    );

    if (board == null) return;
    final columns = await DatabaseService.instance.getColumns(board.uid);
    if (columns.isEmpty) return;

    final card = KanbanCard()
      ..uid = const Uuid().v4()
      ..columnUid = columns.first.uid
      ..boardUid = board.uid
      ..title = task.title
      ..description = task.description
      ..position = 0
      ..priority = task.quadrant == 1
          ? 3
          : task.quadrant == 2
              ? 2
              : 1
      ..colorValue = Colors.transparent.value
      ..isCompleted = false
      ..createdAt = DateTime.now()
      ..updatedAt = DateTime.now()
      ..syncVersion = 1;

    await DatabaseService.instance.saveCard(card);
    task.linkedEntityUid = card.uid;
    await DatabaseService.instance.saveTask(task);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Перенесено в "${board.title}"'),
          action: SnackBarAction(
            label: 'Открыть',
            textColor: AppColors.yellow,
            onPressed: () => context.go('/kanban/${board.uid}'),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 700;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Матрица'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline_rounded),
            onPressed: _showInfo,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: isDesktop
                      ? _DesktopMatrix(
                          tasksByQuadrant: _tasksByQuadrant,
                          onAdd: _addTask,
                          onMove: _moveTask,
                          onToggle: _toggleTask,
                          onConvert: _convertToKanban,
                          onDelete: _deleteTask,
                        )
                      : _MobileMatrix(
                          tasksByQuadrant: _tasksByQuadrant,
                          onAdd: _addTask,
                          onMove: _moveTask,
                          onToggle: _toggleTask,
                          onConvert: _convertToKanban,
                          onDelete: _deleteTask,
                        ),
                ),
              ],
            ),
    );
  }

  void _showInfo() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(ctx).colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        title: const Text('Матрица Эйзенхауэра'),
        content: const Text(
          'Инструмент приоритизации задач по двум осям:\n\n'
          '⚡ Важно + Срочно — делай сейчас\n'
          '📅 Важно + Несрочно — планируй\n'
          '📬 Неважно + Срочно — делегируй\n'
          '🗑 Неважно + Несрочно — удали\n\n'
          'Долгое нажатие на задачу — переместить в другой квадрант или конвертировать в карточку канбана.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child:
                const Text('Понял', style: TextStyle(color: AppColors.yellow)),
          ),
        ],
      ),
    );
  }

  String _quadrantTitle(int q) {
    switch (q) {
      case 1:
        return '⚡ Важно + Срочно';
      case 2:
        return '📅 Важно + Несрочно';
      case 3:
        return '📬 Неважно + Срочно';
      case 4:
        return '🗑 Неважно + Несрочно';
      default:
        return '';
    }
  }
}

// ─── ДЕСКТОП — 2x2 сетка ─────────────────────────────────────────────────────

class _DesktopMatrix extends StatelessWidget {
  final Map<int, List<EisenhowerTask>> tasksByQuadrant;
  final Function(int) onAdd;
  final Function(EisenhowerTask, int) onMove;
  final Function(EisenhowerTask) onToggle;
  final Function(EisenhowerTask) onConvert;
  final Function(EisenhowerTask) onDelete;

  const _DesktopMatrix({
    required this.tasksByQuadrant,
    required this.onAdd,
    required this.onMove,
    required this.onToggle,
    required this.onConvert,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Оси
          const Row(
            children: [
              SizedBox(width: 80),
              Expanded(
                child: Center(
                  child: Text('СРОЧНО',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.error,
                        letterSpacing: 1.5,
                      )),
                ),
              ),
              Expanded(
                child: Center(
                  child: Text('НЕ СРОЧНО',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkTextSecondary,
                        letterSpacing: 1.5,
                      )),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Row(
              children: [
                // Ось Y
                const SizedBox(
                  width: 80,
                  child: Column(
                    children: [
                      Expanded(
                        child: Center(
                          child: RotatedBox(
                            quarterTurns: 3,
                            child: Text('ВАЖНО',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.error,
                                  letterSpacing: 1.5,
                                )),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: RotatedBox(
                            quarterTurns: 3,
                            child: Text('НЕ ВАЖНО',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.darkTextSecondary,
                                  letterSpacing: 1.5,
                                )),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Квадранты
                Expanded(
                  child: Column(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Expanded(
                              child: _Quadrant(
                                quadrant: 1,
                                tasks: tasksByQuadrant[1]!,
                                onAdd: onAdd,
                                onMove: onMove,
                                onToggle: onToggle,
                                onConvert: onConvert,
                                onDelete: onDelete,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _Quadrant(
                                quadrant: 2,
                                tasks: tasksByQuadrant[2]!,
                                onAdd: onAdd,
                                onMove: onMove,
                                onToggle: onToggle,
                                onConvert: onConvert,
                                onDelete: onDelete,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: Row(
                          children: [
                            Expanded(
                              child: _Quadrant(
                                quadrant: 3,
                                tasks: tasksByQuadrant[3]!,
                                onAdd: onAdd,
                                onMove: onMove,
                                onToggle: onToggle,
                                onConvert: onConvert,
                                onDelete: onDelete,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _Quadrant(
                                quadrant: 4,
                                tasks: tasksByQuadrant[4]!,
                                onAdd: onAdd,
                                onMove: onMove,
                                onToggle: onToggle,
                                onConvert: onConvert,
                                onDelete: onDelete,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── МОБИЛЬНЫЙ — прокрутка ───────────────────────────────────────────────────

class _MobileMatrix extends StatelessWidget {
  final Map<int, List<EisenhowerTask>> tasksByQuadrant;
  final Function(int) onAdd;
  final Function(EisenhowerTask, int) onMove;
  final Function(EisenhowerTask) onToggle;
  final Function(EisenhowerTask) onConvert;
  final Function(EisenhowerTask) onDelete;

  const _MobileMatrix({
    required this.tasksByQuadrant,
    required this.onAdd,
    required this.onMove,
    required this.onToggle,
    required this.onConvert,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
      children: [
        for (int q = 1; q <= 4; q++) ...[
          _Quadrant(
            quadrant: q,
            tasks: tasksByQuadrant[q]!,
            onAdd: onAdd,
            onMove: onMove,
            onToggle: onToggle,
            onConvert: onConvert,
            onDelete: onDelete,
            compact: true,
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

// ─── КВАДРАНТ ────────────────────────────────────────────────────────────────

class _Quadrant extends StatelessWidget {
  final int quadrant;
  final List<EisenhowerTask> tasks;
  final Function(int) onAdd;
  final Function(EisenhowerTask, int) onMove;
  final Function(EisenhowerTask) onToggle;
  final Function(EisenhowerTask) onConvert;
  final Function(EisenhowerTask) onDelete;
  final bool compact;

  const _Quadrant({
    required this.quadrant,
    required this.tasks,
    required this.onAdd,
    required this.onMove,
    required this.onToggle,
    required this.onConvert,
    required this.onDelete,
    this.compact = false,
  });

  Color get _color {
    switch (quadrant) {
      case 1:
        return AppColors.error;
      case 2:
        return AppColors.yellow;
      case 3:
        return AppColors.warning;
      case 4:
        return AppColors.darkTextSecondary;
      default:
        return AppColors.darkTextSecondary;
    }
  }

  String get _title {
    switch (quadrant) {
      case 1:
        return '⚡ Важно + Срочно';
      case 2:
        return '📅 Важно + Несрочно';
      case 3:
        return '📬 Неважно + Срочно';
      case 4:
        return '🗑 Неважно + Несрочно';
      default:
        return '';
    }
  }

  String get _hint {
    switch (quadrant) {
      case 1:
        return 'Делай сейчас';
      case 2:
        return 'Запланируй';
      case 3:
        return 'Делегируй';
      case 4:
        return 'Удали или отложи';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return DragTarget<EisenhowerTask>(
      onAcceptWithDetails: (details) => onMove(details.data, quadrant),
      builder: (ctx, candidateData, _) {
        final isHighlighted = candidateData.isNotEmpty;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: isHighlighted
                ? _color.withOpacity(0.08)
                : isDark
                    ? AppColors.darkCard
                    : AppColors.lightCard,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: isHighlighted
                  ? _color.withOpacity(0.4)
                  : _color.withOpacity(0.15),
              width: isHighlighted ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
            children: [
              // Заголовок квадранта
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            _hint,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: _color.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => onAdd(quadrant),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: _color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Icon(Icons.add_rounded, size: 16, color: _color),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              // Задачи
              if (compact)
                ..._buildTaskList(context, theme)
              else
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.zero,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: _buildTaskList(context, theme),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildTaskList(BuildContext context, ThemeData theme) {
    if (tasks.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Нет задач',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.25),
            ),
          ),
        ),
        const SizedBox(height: 4),
      ];
    }

    return [
      ...tasks.map(
        (task) => _TaskItem(
          task: task,
          color: _color,
          onToggle: () => onToggle(task),
          onMove: (q) => onMove(task, q),
          onConvert: () => onConvert(task),
          onDelete: () => onDelete(task),
        ),
      ),
      const SizedBox(height: 4),
    ];
  }
}

class _TaskItem extends StatelessWidget {
  final EisenhowerTask task;
  final Color color;
  final VoidCallback onToggle;
  final Function(int) onMove;
  final VoidCallback onConvert;
  final VoidCallback onDelete;

  const _TaskItem({
    required this.task,
    required this.color,
    required this.onToggle,
    required this.onMove,
    required this.onConvert,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Draggable<EisenhowerTask>(
      data: task,
      feedback: Material(
        color: Colors.transparent,
        child: Container(
          width: 200,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Text(task.title, style: theme.textTheme.bodySmall),
        ),
      ),
      childWhenDragging: Opacity(
        opacity: 0.3,
        child: _buildContent(context, theme),
      ),
      child: GestureDetector(
        onLongPress: () => _showOptions(context),
        child: _buildContent(context, theme),
      ),
    );
  }

  Widget _buildContent(BuildContext context, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Row(
        children: [
          GestureDetector(
            onTap: onToggle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: task.isCompleted ? color : Colors.transparent,
                border: Border.all(
                  color: task.isCompleted ? color : color.withOpacity(0.4),
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(5),
              ),
              child: task.isCompleted
                  ? const Icon(Icons.check, size: 13, color: Colors.black)
                  : null,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              task.title,
              style: theme.textTheme.bodySmall?.copyWith(
                decoration:
                    task.isCompleted ? TextDecoration.lineThrough : null,
                color: task.isCompleted
                    ? theme.colorScheme.onSurface.withOpacity(0.3)
                    : null,
              ),
            ),
          ),
          GestureDetector(
            onTap: onDelete,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Icon(Icons.delete_outline_rounded,
                  size: 18,
                  color: theme.colorScheme.onSurface.withOpacity(0.4)),
            ),
          ),
        ],
      ),
    );
  }

  void _showOptions(BuildContext context) {
    final otherQuadrants =
        [1, 2, 3, 4].where((q) => q != task.quadrant).toList();

    showModalBottomSheet(
      context: context,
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
            Text(task.title,
                style: Theme.of(ctx).textTheme.titleMedium, maxLines: 2),
            const SizedBox(height: 16),
            Text('Переместить в:', style: Theme.of(ctx).textTheme.bodySmall),
            const SizedBox(height: 8),
            ...otherQuadrants.map((q) {
              final labels = {
                1: '⚡ Важно + Срочно',
                2: '📅 Важно + Несрочно',
                3: '📬 Неважно + Срочно',
                4: '🗑 Неважно + Несрочно',
              };
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(labels[q]!),
                onTap: () {
                  Navigator.pop(ctx);
                  onMove(q);
                },
              );
            }),
            const Divider(),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.view_kanban_rounded,
                  color: AppColors.yellow),
              title: const Text('Создать карточку канбана'),
              onTap: () {
                Navigator.pop(ctx);
                onConvert();
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.delete_outline_rounded,
                  color: AppColors.error),
              title: const Text('Удалить'),
              onTap: () {
                Navigator.pop(ctx);
                onDelete();
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
