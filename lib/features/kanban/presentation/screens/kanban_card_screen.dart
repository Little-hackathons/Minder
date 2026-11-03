import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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

class KanbanCardScreen extends ConsumerStatefulWidget {
  final String cardUid;
  const KanbanCardScreen({super.key, required this.cardUid});

  @override
  ConsumerState<KanbanCardScreen> createState() => _KanbanCardScreenState();
}

class _KanbanCardScreenState extends ConsumerState<KanbanCardScreen> {
  KanbanCard? _card;
  KanbanColumn? _column;
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  bool _loading = true;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final db = DatabaseService.instance;
    final boards = await db.getBoards();
    KanbanCard? found;
    KanbanColumn? foundColumn;
    for (final board in boards) {
      final columns = await db.getColumns(board.uid);
      for (final col in columns) {
        final cards = await db.getCards(col.uid);
        for (final card in cards) {
          if (card.uid == widget.cardUid) {
            found = card;
            foundColumn = col;
            break;
          }
        }
        if (found != null) break;
      }
      if (found != null) break;
    }
    if (mounted && found != null) {
      setState(() {
        _card = found;
        _column = foundColumn;
        _titleController.text = found!.title;
        _descController.text = found.description;
        _loading = false;
      });
    }
  }

  Future<void> _save() async {
    if (_card == null) return;
    _card!.title = _titleController.text;
    _card!.description = _descController.text;
    _card!.isCompleted = _isCompletedColumnTitle(_column?.title ?? '');
    _card!.updatedAt = DateTime.now();
    _card!.syncVersion++;
    await DatabaseService.instance.saveCard(_card!);
    setState(() => _hasChanges = false);
  }

  Future<void> _pickDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _card?.dueDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: Theme.of(ctx).colorScheme.copyWith(
                primary: AppColors.yellow,
                onPrimary: Colors.black,
              ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        _card!.dueDate = picked;
        _hasChanges = true;
      });
    }
  }

  Future<void> _delete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(ctx).colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        title: const Text('Удалить карточку?'),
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
    if (confirm == true && _card != null) {
      await DatabaseService.instance.deleteCard(_card!.uid);
      if (!mounted) return;

      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/kanban/${_card!.boardUid}');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () async {
            if (_hasChanges) await _save();
            if (!mounted) return;

            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/kanban/${_card!.boardUid}');
            }
          },
        ),
        actions: [
          if (_hasChanges)
            TextButton(
              onPressed: _save,
              child: const Text('Сохранить',
                  style: TextStyle(color: AppColors.yellow)),
            ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            color: AppColors.error,
            onPressed: _delete,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: _titleController,
                    style: theme.textTheme.headlineMedium,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Название задачи',
                      contentPadding: EdgeInsets.zero,
                      fillColor: Colors.transparent,
                    ),
                    maxLines: null,
                    onChanged: (_) => setState(() => _hasChanges = true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 16),
            const _FieldLabel(label: 'Приоритет'),
            const SizedBox(height: 8),
            _PrioritySelector(
              value: _card!.priority,
              onChange: (p) => setState(() {
                _card!.priority = p;
                _hasChanges = true;
              }),
            ),
            const SizedBox(height: 20),
            const _FieldLabel(label: 'Дедлайн'),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _pickDueDate,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCard : AppColors.lightCard,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 16,
                      color: _card!.dueDate != null
                          ? AppColors.yellow
                          : theme.colorScheme.onSurface.withOpacity(0.4),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      _card!.dueDate != null
                          ? DateFormat('d MMMM yyyy', 'ru')
                              .format(_card!.dueDate!)
                          : 'Установить дедлайн',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: _card!.dueDate != null
                            ? null
                            : theme.colorScheme.onSurface.withOpacity(0.4),
                      ),
                    ),
                    const Spacer(),
                    if (_card!.dueDate != null)
                      GestureDetector(
                        onTap: () => setState(() {
                          _card!.dueDate = null;
                          _hasChanges = true;
                        }),
                        child: Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: theme.colorScheme.onSurface.withOpacity(0.3),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const _FieldLabel(label: 'Описание'),
            const SizedBox(height: 8),
            TextField(
              controller: _descController,
              maxLines: 6,
              decoration: const InputDecoration(
                hintText: 'Добавь описание или заметки...',
              ),
              onChanged: (_) => setState(() => _hasChanges = true),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String label;
  const _FieldLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
          ),
    );
  }
}

class _PrioritySelector extends StatelessWidget {
  final int value;
  final Function(int) onChange;

  const _PrioritySelector({required this.value, required this.onChange});

  @override
  Widget build(BuildContext context) {
    final options = [
      {'label': 'Нет', 'value': 0, 'color': AppColors.priorityNone},
      {'label': 'Низкий', 'value': 1, 'color': AppColors.priorityLow},
      {'label': 'Средний', 'value': 2, 'color': AppColors.priorityMedium},
      {'label': 'Высокий', 'value': 3, 'color': AppColors.priorityHigh},
    ];

    return Row(
      children: options.map((opt) {
        final isSelected = value == opt['value'] as int;
        final color = opt['color'] as Color;
        return Expanded(
          child: GestureDetector(
            onTap: () => onChange(opt['value'] as int),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color:
                    isSelected ? color.withOpacity(0.15) : Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: Border.all(
                  color: isSelected ? color : AppColors.darkBorder,
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Center(
                child: Text(
                  opt['label'] as String,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                    color: isSelected ? color : AppColors.darkTextSecondary,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
