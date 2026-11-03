import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:vasion/core/database/database_service.dart';
import 'package:vasion/core/theme/app_theme.dart';
import 'package:vasion/shared/models/app_models.dart';
import 'package:vasion/shared/widgets/global_search.dart';

class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  Map<String, List<dynamic>> _todayData = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await DatabaseService.instance.getTodayData();
    if (mounted) {
      setState(() {
        _todayData = data;
        _loading = false;
      });
    }
  }

  List<T> _items<T>(String key) {
    final value = _todayData[key];
    if (value is List) {
      return value.cast<T>();
    }
    return <T>[];
  }

  bool _hasItems(String key) => _todayData[key]?.isNotEmpty == true;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dateStr = DateFormat('EEEE, d MMMM', 'ru').format(now);
    final isDesktop = MediaQuery.of(context).size.width > 700;

    return Scaffold(
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              color: AppColors.yellow,
              child: CustomScrollView(
                slivers: [
                  // Шапка — на мобильном с логотипом, на десктопе просто заголовок
                  SliverToBoxAdapter(
                    child: isDesktop
                        ? _DesktopHeader(dateStr: dateStr)
                        : _MobileHeader(dateStr: dateStr),
                  ),

                  // Просроченные
                  if (_hasItems('overdue'))
                    _buildSection(
                      context,
                      icon: Icons.warning_amber_rounded,
                      iconColor: AppColors.error,
                      title: 'Просрочено',
                      count: _items<KanbanCard>('overdue').length,
                      child: _buildOverdueCards(context, _items<KanbanCard>('overdue')),
                    ),

                  // События сегодня
                  if (_hasItems('due_soon'))
                    _buildSection(
                      context,
                      icon: Icons.flag_rounded,
                      iconColor: AppColors.warning,
                      title: 'Ближайшие дедлайны',
                      count: _items<KanbanCard>('due_soon').length,
                      child: _buildDueSoonCards(context, _items<KanbanCard>('due_soon')),
                    ),

                  // Важно и срочно
                  if (_hasItems('urgent_tasks'))
                    _buildSection(
                      context,
                      icon: Icons.bolt_rounded,
                      iconColor: AppColors.yellow,
                      title: 'Важно и срочно',
                      count: _items<EisenhowerTask>('urgent_tasks').length,
                      child: _buildUrgentTasks(context, _items<EisenhowerTask>('urgent_tasks')),
                    ),

                  // Чеклисты
                  if (_hasItems('checklists'))
                    _buildSection(
                      context,
                      icon: Icons.checklist_rounded,
                      iconColor: AppColors.success,
                      title: 'Мои списки',
                      count: _items<Checklist>('checklists').length,
                      child: _buildChecklists(context, _items<Checklist>('checklists')),
                    ),

                  // Пустое состояние
                  if (_todayData.isEmpty ||
                      _todayData.values.every((value) => value.isEmpty))
                    const SliverFillRemaining(
                      child: _EmptyToday(),
                    ),

                  // Нижний отступ под плавающую панель
                  const SliverToBoxAdapter(child: SizedBox(height: 120)),
                ],
              ),
            ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 100),
        child: FloatingActionButton(
          onPressed: () => _showQuickAdd(context),
          child: const Icon(Icons.add),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  void _showQuickAdd(BuildContext context) {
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
            Text(
              'Быстрое добавление',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 12),
            _QuickAddOption(
              icon: Icons.checklist_rounded,
              label: 'Новый список',
              color: AppColors.success,
              onTap: () {
                Navigator.pop(ctx);
                context.go('/checklists');
              },
            ),
            _QuickAddOption(
              icon: Icons.view_kanban_rounded,
              label: 'Новая карточка',
              color: AppColors.yellow,
              onTap: () {
                Navigator.pop(ctx);
                context.go('/kanban');
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  SliverToBoxAdapter _buildSection(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required int count,
    required Widget child,
  }) {
    final theme = Theme.of(context);
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Icon(icon, size: 14, color: iconColor),
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Text(
                    '$count',
                    style: TextStyle(
                      fontSize: 11,
                      color: iconColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildOverdueCards(BuildContext context, List<KanbanCard> cards) {
    return Column(
      children: cards
          .take(3)
          .map(
            (card) => _OverdueCardTile(
              card: card,
              onTap: () =>
                  context.go('/kanban/${card.boardUid}/card/${card.uid}'),
            ),
          )
          .toList(),
    );
  }

  Widget _buildDueSoonCards(BuildContext context, List<KanbanCard> cards) {
    return Column(
      children: cards
          .map(
            (card) => _DueTodayTile(
              card: card,
              onTap: () =>
                  context.go('/kanban/${card.boardUid}/card/${card.uid}'),
            ),
          )
          .toList(),
    );
  }

  Widget _buildUrgentTasks(
    BuildContext context,
    List<EisenhowerTask> tasks,
  ) {
    return Column(
      children: tasks
          .take(4)
          .map(
            (task) => _TaskTile(
              task: task,
              onTap: () => context.go('/eisenhower'),
            ),
          )
          .toList(),
    );
  }

  Widget _buildChecklists(BuildContext context, List<Checklist> checklists) {
    return Column(
      children: checklists
          .map(
            (cl) => _ChecklistTile(
              checklist: cl,
              onTap: () => context.go('/checklists/${cl.uid}'),
            ),
          )
          .toList(),
    );
  }
}

// ─── ШАПКИ ───────────────────────────────────────────────────────────────────

class _MobileHeader extends StatelessWidget {
  final String dateStr;
  const _MobileHeader({required this.dateStr});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 12,
        left: 20,
        right: 20,
        bottom: 16,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(AppRadius.xl),
        ),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: Image.asset(
              'assets/images/minder_logo.png',
              width: 32,
              height: 32,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Minder',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              Text(
                dateStr,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => showGlobalSearchDialog(context),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : AppColors.lightBorder,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(
                Icons.search_rounded,
                size: 18,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DesktopHeader extends StatelessWidget {
  final String dateStr;
  const _DesktopHeader({required this.dateStr});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 36, 28, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Сегодня',
            style: theme.textTheme.headlineLarge,
          ),
          const SizedBox(height: 4),
          Text(
            dateStr,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.45),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── ТАЙЛЫ ───────────────────────────────────────────────────────────────────

class _OverdueCardTile extends StatelessWidget {
  final KanbanCard card;
  final VoidCallback onTap;
  const _OverdueCardTile({required this.card, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final overdueLabel = card.dueDate != null
        ? 'Просрочено: ${DateFormat('d MMM', 'ru').format(card.dueDate!)}'
        : 'Просрочено';
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.errorDim,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          children: [
            Container(
              width: 3,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.error,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(card.title, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 2),
                  Text(
                    overdueLabel,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.error,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}

class _DueTodayTile extends StatelessWidget {
  final KanbanCard card;
  final VoidCallback onTap;
  const _DueTodayTile({required this.card, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          children: [
            Icon(
              Icons.flag_rounded,
              size: 16,
              color: _priorityColor(card.priority),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(card.title, style: theme.textTheme.bodyMedium),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  Color _priorityColor(int priority) {
    switch (priority) {
      case 3:
        return AppColors.priorityHigh;
      case 2:
        return AppColors.priorityMedium;
      case 1:
        return AppColors.priorityLow;
      default:
        return AppColors.priorityNone;
    }
  }
}

class _TaskTile extends StatelessWidget {
  final EisenhowerTask task;
  final VoidCallback onTap;
  const _TaskTile({required this.task, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          children: [
            const Icon(Icons.bolt_rounded, size: 16, color: AppColors.yellow),
            const SizedBox(width: 10),
            Expanded(
              child: Text(task.title, style: theme.textTheme.bodyMedium),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChecklistTile extends StatelessWidget {
  final Checklist checklist;
  final VoidCallback onTap;
  const _ChecklistTile({required this.checklist, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.checklist_rounded,
              size: 16,
              color: AppColors.success,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(checklist.title, style: theme.textTheme.bodyMedium),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyToday extends StatelessWidget {
  const _EmptyToday();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.wb_sunny_outlined,
            size: 64,
            color: AppColors.yellow.withValues(alpha: 0.25),
          ),
          const SizedBox(height: 16),
          Text(
            'День свободен',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.35),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Нет задач, событий и просрочек',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _QuickAddOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAddOption({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 14),
            Text(label, style: theme.textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}