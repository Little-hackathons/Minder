import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:minder/core/database/database_service.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/shared/models/app_models.dart';

class KanbanScreen extends ConsumerStatefulWidget {
  const KanbanScreen({super.key});

  @override
  ConsumerState<KanbanScreen> createState() => _KanbanScreenState();
}

class _KanbanScreenState extends ConsumerState<KanbanScreen> {
  List<KanbanBoard> _boards = [];
  bool _loading = true;

  static const _boardColors = [
    Color(0xFF1C1C1C),
    Color(0xFF1A1A2E),
    Color(0xFF1C1A0A),
    Color(0xFF0A1C0A),
    Color(0xFF1C0A0A),
    Color(0xFF0A0A1C),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final boards = await DatabaseService.instance.getBoards();
    if (!mounted) return;

    setState(() {
      _boards = boards;
      _loading = false;
    });
  }

  Future<void> _createBoard() async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(ctx).colorScheme.surface,
        title: const Text('Новая доска'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Название доски'),
          onSubmitted: (value) => Navigator.pop(ctx, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text(
              'Создать',
              style: TextStyle(color: AppColors.yellow),
            ),
          ),
        ],
      ),
    );

    if (result == null || result.isEmpty) return;

    final board = KanbanBoard()
      ..uid = const Uuid().v4()
      ..title = result
      ..colorValue =
          _boardColors[_boards.length % _boardColors.length].toARGB32()
      ..position = _boards.length
      ..createdAt = DateTime.now()
      ..updatedAt = DateTime.now()
      ..syncVersion = 1;

    await DatabaseService.instance.saveBoard(board);

    const columns = ['К выполнению', 'В процессе', 'Готово'];
    for (var index = 0; index < columns.length; index++) {
      final column = KanbanColumn()
        ..uid = const Uuid().v4()
        ..boardUid = board.uid
        ..title = columns[index]
        ..position = index
        ..colorValue = Colors.transparent.toARGB32()
        ..createdAt = DateTime.now()
        ..updatedAt = DateTime.now()
        ..syncVersion = 1;
      await DatabaseService.instance.saveColumn(column);
    }

    await _load();
  }

  Future<void> _deleteBoard(KanbanBoard board) async {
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
            child:
                const Text('Удалить', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await DatabaseService.instance.deleteBoard(board.uid);
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Доски')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _boards.isEmpty
              ? _EmptyBoards(onCreate: _createBoard)
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.3,
                  ),
                  itemCount: _boards.length,
                  itemBuilder: (ctx, index) => _BoardCard(
                    board: _boards[index],
                    onTap: () async {
                      await context.push('/kanban/${_boards[index].uid}');
                      if (mounted) {
                        await _load();
                      }
                    },
                    onDelete: () => _deleteBoard(_boards[index]),
                  ),
                ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 100),
        child: FloatingActionButton(
          onPressed: _createBoard,
          child: const Icon(Icons.add),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}

class _BoardCard extends StatefulWidget {
  final KanbanBoard board;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _BoardCard(
      {required this.board, required this.onTap, required this.onDelete});

  @override
  State<_BoardCard> createState() => _BoardCardState();
}

class _BoardCardState extends State<_BoardCard> {
  bool _hovered = false;

  static const _accents = [
    AppColors.yellow,
    AppColors.success,
    AppColors.error,
    Color(0xFF7B68EE),
    Color(0xFF00BCD4),
    Color(0xFFFF7043),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent =
        _accents[widget.board.title.hashCode.abs() % _accents.length];

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        onLongPress: widget.onDelete,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(
            color: isDark
                ? (_hovered ? AppColors.darkCardHover : AppColors.darkCard)
                : AppColors.lightCard,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            boxShadow: _hovered
                ? [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.15),
                      blurRadius: 20,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(height: 4, color: accent),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Icon(
                          Icons.view_kanban_rounded,
                          size: 18,
                          color: accent,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        widget.board.title,
                        style: theme.textTheme.titleMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Открыть',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: accent.withValues(alpha: 0.7),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyBoards extends StatelessWidget {
  final VoidCallback onCreate;

  const _EmptyBoards({required this.onCreate});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.view_kanban_outlined,
            size: 64,
            color: AppColors.yellow.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'Нет досок',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Создай доску для учёбы, проекта или быта',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: onCreate,
            icon: const Icon(Icons.add),
            label: const Text('Создать доску'),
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
