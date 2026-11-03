import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:vasion/core/database/database_service.dart';
import 'package:vasion/core/theme/app_theme.dart';
import 'package:vasion/shared/models/app_models.dart';
import 'package:vasion/shared/widgets/global_search.dart';

class ChecklistsScreen extends ConsumerStatefulWidget {
  const ChecklistsScreen({super.key});

  @override
  ConsumerState<ChecklistsScreen> createState() => _ChecklistsScreenState();
}

class _ChecklistsScreenState extends ConsumerState<ChecklistsScreen> {
  List<Checklist> _checklists = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await DatabaseService.instance.getChecklists();
    if (mounted) {
      setState(() {
        _checklists = data;
        _loading = false;
      });
    }
  }

  Future<void> _createChecklist() async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(ctx).colorScheme.surface,
        title: const Text('Новый список'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Название списка'),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Создать',
                style: TextStyle(color: AppColors.yellow)),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      final checklist = Checklist()
        ..uid = const Uuid().v4()
        ..title = result
        ..colorValue = Colors.transparent.toARGB32()
        ..isTemplate = false
        ..isPinned = false
        ..createdAt = DateTime.now()
        ..updatedAt = DateTime.now()
        ..syncVersion = 1;

      await DatabaseService.instance.saveChecklist(checklist);
      await _load();
    }
  }

  Future<void> _deleteChecklist(Checklist checklist) async {
    await DatabaseService.instance.deleteChecklist(checklist.uid);
    await _load();
  }

  Future<void> _togglePin(Checklist checklist) async {
    checklist.isPinned = !checklist.isPinned;
    checklist.updatedAt = DateTime.now();
    checklist.syncVersion++;
    await DatabaseService.instance.saveChecklist(checklist);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Списки'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => showGlobalSearchDialog(context),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _checklists.isEmpty
              ? _EmptyChecklists(onCreate: _createChecklist)
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _checklists.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (ctx, i) {
                    final cl = _checklists[i];
                    return _ChecklistCard(
                      checklist: cl,
                      onTap: () async {
                        await context.push('/checklists/${cl.uid}');
                        if (mounted) {
                          await _load();
                        }
                      },
                      onPin: () => _togglePin(cl),
                      onDelete: () => _deleteChecklist(cl),
                    );
                  },
                ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 100),
        child: FloatingActionButton(
          onPressed: _createChecklist,
          child: const Icon(Icons.add),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}

class _ChecklistCard extends StatefulWidget {
  final Checklist checklist;
  final VoidCallback onTap;
  final VoidCallback onPin;
  final VoidCallback onDelete;

  const _ChecklistCard({
    required this.checklist,
    required this.onTap,
    required this.onPin,
    required this.onDelete,
  });

  @override
  State<_ChecklistCard> createState() => _ChecklistCardState();
}

class _ChecklistCardState extends State<_ChecklistCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: Dismissible(
        key: Key(widget.checklist.uid),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
            color: AppColors.errorDim,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: const Icon(
            Icons.delete_outline_rounded,
            color: AppColors.error,
          ),
        ),
        onDismissed: (_) => widget.onDelete(),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            decoration: BoxDecoration(
              color: isDark
                  ? (_hovered ? AppColors.darkCardHover : AppColors.darkCard)
                  : AppColors.lightCard,
              borderRadius: BorderRadius.circular(AppRadius.lg),
                boxShadow: _hovered
                    ? [
                        BoxShadow(
                          color: AppColors.yellow.withValues(alpha: 0.12),
                          blurRadius: 18,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : [],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: widget.checklist.isPinned
                        ? AppColors.yellowDim
                        : isDark
                            ? AppColors.darkBorder
                            : AppColors.lightBorder,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Icon(
                    widget.checklist.isPinned
                        ? Icons.push_pin_rounded
                        : Icons.checklist_rounded,
                    size: 16,
                    color: widget.checklist.isPinned
                        ? AppColors.yellow
                        : theme.colorScheme.onSurface.withValues(alpha: 0.4),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    widget.checklist.title,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                GestureDetector(
                  onTap: widget.onPin,
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      widget.checklist.isPinned
                          ? Icons.push_pin_rounded
                          : Icons.push_pin_outlined,
                      size: 16,
                      color: widget.checklist.isPinned
                          ? AppColors.yellow
                          : theme.colorScheme.onSurface.withValues(alpha: 0.25),
                    ),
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

class _EmptyChecklists extends StatelessWidget {
  final VoidCallback onCreate;
  const _EmptyChecklists({required this.onCreate});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.checklist_outlined,
              size: 64, color: AppColors.yellow.withValues(alpha: 0.3)),
          const SizedBox(height: 16),
          Text('Нет списков',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
              )),
          const SizedBox(height: 8),
          Text('Создай первый список для задач или рутины',
              style: theme.textTheme.bodySmall),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: onCreate,
            icon: const Icon(Icons.add),
            label: const Text('Создать список'),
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
