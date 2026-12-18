import 'package:minder/core/logic/matrix_logic.dart';
import 'package:minder/features/eisenhower/matrix_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:minder/core/logic/kanban_logic.dart';
import 'package:minder/core/logic/time_window.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/data/create_flows.dart';
import 'package:minder/data/matrix_repository.dart';
import 'package:minder/data/providers.dart';
import 'package:minder/features/home/day_landscape.dart';
import 'package:minder/features/inbox/inbox_screen.dart';
import 'package:minder/features/nine/nine_screen.dart';
import 'package:minder/l10n/l10n.dart';
import 'package:minder/shared/models/app_models.dart';
import 'package:minder/shared/layout/minder_scaffold.dart';

const _secondary = TextStyle(color: AppColors.grey, fontSize: 14);

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider).valueOrNull ?? DateTime.now();
    final phone = !wideLayout(context);
    final date =
        DateFormat(phone ? 'd MMMM' : 'EEEE, d MMMM', context.localeName)
            .format(now);
    final weekday = DateFormat.EEEE(context.localeName).format(now);
    final l = context.l10n;
    final tasks =
        ref.watch(nineThingsProvider).valueOrNull ?? const <NineThing>[];
    final done = tasks.where((t) => t.isCompleted).length;
    final notes =
        ref.watch(entriesProvider).valueOrNull ?? const <InboxEntry>[];
    final entries = notes.where(pending).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final lists = ref.watch(checklistsProvider).valueOrNull;
    final active = lists
        ?.where((list) =>
            list.hasWindow &&
            TimeWindow(list.windowStart!, list.windowEnd!)
                .contains(minuteOfDay(now)))
        .firstOrNull;
    final due = dashboardCards(
        ref.watch(allCardsProvider).valueOrNull ?? const [], now);
    final boards = ref.watch(boardsProvider).valueOrNull;
    final matrix = ref
            .watch(matrixTasksProvider)
            .valueOrNull
            ?.where((task) => !task.isCompleted)
            .toList() ??
        const [];
    final today =
        notes.where((e) => Folder.today.matches(e, now) && !e.completed);
    final groups = {
      NineSize.big: l.homeNineBig,
      NineSize.medium: l.homeNineMedium,
      NineSize.small: l.homeNineSmall
    };
    final compact = MediaQuery.sizeOf(context).width < 1040;
    final plan = _Panel(title: l.homeNine, path: '/home/nine', children: [
      if (tasks.isEmpty) _Link(label: l.nineEmptyHint),
      for (final group in groups.entries)
        if (tasks.any((t) => t.size == group.key)) ...[
          Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 16, 4),
              child:
                  Text(group.value, style: _secondary.copyWith(fontSize: 13))),
          for (final t
              in tasks.where((t) => t.size == group.key).toList()
                ..sort((a, b) => a.position.compareTo(b.position)))
            CheckboxListTile(
                key: ValueKey(t.uid),
                dense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                controlAffinity: ListTileControlAffinity.leading,
                checkboxShape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6)),
                value: t.isCompleted,
                onChanged: (v) =>
                    ref.read(nineRepositoryProvider).setDone(t.uid, v!),
                title: AnimatedDefaultTextStyle(
                    duration: motionTime(context, 170),
                    style: context.text.body.copyWith(
                        fontSize: 16,
                        color: t.isCompleted ? AppColors.grey : AppColors.white,
                        decoration: t.isCompleted
                            ? TextDecoration.lineThrough
                            : TextDecoration.none),
                    child: Text(t.title)),
                secondary:
                    Text(l.duration(t.durationSeconds), style: _secondary)),
        ],
      if (tasks.length < NineSize.totalSlots)
        _Link(
            icon: Icons.add_rounded,
            label: l.nineAdd,
            accent: true,
            onTap: () => addNineThing(
                context,
                ref,
                tasks,
                groups.keys.firstWhere((size) =>
                    tasks.where((t) => t.size == size).length < size.slots))),
    ]);
    final inbox = _Panel(title: l.inbox, path: '/inbox', children: [
      for (final entry in entries.take(phone ? 2 : 3))
        _Link(
            icon: Icons.notes_rounded,
            label: entry.text,
            onTap: () => quickCapture(context, ref, edit: entry)),
      _Link(
          icon: Icons.edit_outlined,
          label: l.noteHint,
          accent: true,
          onTap: () => quickCapture(context, ref),
          suffix: phone ? null : 'Ctrl+N'),
    ]);
    final schedule = Column(children: [
      if (today.isNotEmpty) ...[
        _Panel(title: l.noteToday, path: '/today', children: [
          for (final e in today.take(3))
            _Link(
                icon: Icons.today_outlined,
                label: e.text,
                onTap: () =>
                    phone ? context.push('/today') : context.go('/today')),
        ]),
        const SizedBox(height: 16),
      ],
    ]);
    final tools = Column(children: [
      if (active != null ||
          lists?.isEmpty == true ||
          (phone && lists != null)) ...[
        _Panel(title: l.homeLists, path: '/checklists', children: [
          if (active != null)
            _Link(
                icon: Icons.checklist_rounded,
                label: active.title,
                suffix: phone
                    ? TimeWindow(active.windowStart!, active.windowEnd!)
                        .format()
                    : null,
                onTap: () => context.push('/checklists/${active.uid}'))
          else if (lists?.isNotEmpty == true)
            _Link(
                label: l.homeListsFree,
                icon: Icons.schedule_outlined,
                onTap: () => context.go('/checklists'))
          else
            _Link(
                icon: Icons.add_rounded,
                label: l.homeListsCreateFirst,
                onTap: () => CreateFlows.list(context, ref)),
        ]),
        const SizedBox(height: 16),
      ],
      if (due.isNotEmpty || boards?.isEmpty == true) ...[
        _Panel(title: l.homeKanban, path: '/kanban', children: [
          for (final c in due.take(3))
            _Link(
                icon: Icons.event_outlined,
                label: c.title,
                suffix: DateFormat.MMMd(context.localeName).format(c.dueDate!),
                onTap: () =>
                    context.push('/kanban/${c.boardUid}/card/${c.uid}')),
          if (boards?.isEmpty == true)
            _Link(
                icon: Icons.add_rounded,
                label: l.homeKanbanAddFirst,
                onTap: () => CreateFlows.board(context, ref)),
        ]),
        const SizedBox(height: 16),
      ],
      if (phone && matrix.isNotEmpty)
        _Panel(title: l.homeMatrix, path: '/eisenhower', children: [
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(children: [
                for (final q in Quadrant.values)
                  Expanded(
                      child: TextButton.icon(
                          style: TextButton.styleFrom(
                              minimumSize: const Size(44, 52),
                              padding: EdgeInsets.zero),
                          onPressed: () =>
                              context.push('/eisenhower/q/${q.id}'),
                          icon: MiniMatrixIcon(highlight: q, size: 18),
                          label: Text(
                              '${matrix.where((t) => t.quadrant == q.id).length}',
                              semanticsLabel:
                                  '${q.title(l)} ${matrix.where((t) => t.quadrant == q.id).length}',
                              style: const TextStyle(
                                  color: AppColors.white, fontSize: 16))))
              ]))
        ])
      else if (matrix.isNotEmpty)
        _Panel(title: l.homeMatrix, path: '/eisenhower', children: [
          for (final t in (matrix.toList()
                ..sort((a, b) => a.quadrant.compareTo(b.quadrant)))
              .take(3))
            _Link(
                icon: Icons.grid_view_rounded,
                label: t.title,
                onTap: () => context.push('/eisenhower/q/${t.quadrant}')),
        ]),
    ]);
    return MinderScaffold(
        background: false,
        header: !phone
            ? const SizedBox.shrink()
            : SafeArea(
                bottom: false,
                child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 10, 8),
                    child: Row(children: [
                      ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset('assets/images/minder_logo.png',
                              width: 30)),
                      const SizedBox(width: 10),
                      Expanded(
                          child: Text(l.appTitle,
                              style: context.text.titleScreen.copyWith(
                                  fontSize: 22, fontWeight: FontWeight.w600))),
                      IconButton(
                          tooltip: l.inbox,
                          onPressed: () => context.push('/inbox'),
                          icon: Badge.count(
                              count: entries.length,
                              isLabelVisible: entries.isNotEmpty,
                              backgroundColor: AppColors.primary,
                              textColor: AppColors.backgroundTop,
                              child: const Icon(Icons.inbox_outlined))),
                      IconButton(
                          tooltip: l.settingsTitle,
                          onPressed: () => context.push('/settings'),
                          icon: const Icon(Icons.settings_outlined)),
                    ]))),
        body: Padding(
            padding: EdgeInsets.only(
                bottom: phone ? MinderScaffold.navInset(context) - 16 : 0),
            child: ListView(
                padding: phone
                    ? const EdgeInsets.fromLTRB(16, 6, 16, 14)
                    : EdgeInsets.all(compact ? 20 : 32),
                children: [
                  DayLandscape(
                      child: Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: compact ? 24 : 34,
                              vertical: phone ? 22 : 36),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                    phone
                                        ? weekday[0].toUpperCase() +
                                            weekday.substring(1)
                                        : l.noteToday,
                                    style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xffd1dbb1))),
                                const SizedBox(height: 6),
                                Text(date[0].toUpperCase() + date.substring(1),
                                    style: context.text.titleScreen.copyWith(
                                        fontSize: phone
                                            ? 28
                                            : compact
                                                ? 24
                                                : 31,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white)),
                                const SizedBox(height: 18),
                                if (tasks.isNotEmpty)
                                  Row(children: [
                                    SizedBox(
                                        width: phone
                                            ? 80
                                            : compact
                                                ? 110
                                                : 156,
                                        child: TweenAnimationBuilder<double>(
                                            duration: motionTime(context, 320),
                                            curve: Curves.easeOutCubic,
                                            tween:
                                                Tween(end: done / tasks.length),
                                            builder: (_, value, child) =>
                                                LinearProgressIndicator(
                                                    value: value,
                                                    minHeight: 5,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            4),
                                                    backgroundColor:
                                                        Colors.white24))),
                                    const SizedBox(width: 14),
                                    Flexible(
                                        child: Text(
                                            l.homeNineCompleted(
                                                done, tasks.length),
                                            style: const TextStyle(
                                                color: AppColors.white,
                                                fontSize: 14))),
                                  ])
                                else
                                  Text(l.homeListsFreeHint,
                                      style: const TextStyle(
                                          color: AppColors.white,
                                          fontSize: 14)),
                              ]))),
                  const SizedBox(height: 22),
                  if (compact) ...[
                    plan,
                    const SizedBox(height: 16),
                    inbox,
                    const SizedBox(height: 16),
                    schedule,
                    tools
                  ] else
                    Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                              flex: 6,
                              child: Column(children: [
                                plan,
                                const SizedBox(height: 16),
                                schedule
                              ])),
                          const SizedBox(width: 20),
                          Expanded(
                              flex: 5,
                              child: Column(children: [
                                inbox,
                                const SizedBox(height: 16),
                                tools
                              ])),
                        ]),
                ])));
  }
}

class _Panel extends StatelessWidget {
  const _Panel(
      {required this.title, required this.path, required this.children});
  final String title, path;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Material(
      color: AppColors.block,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        InkWell(
            onTap: () {
              if (!wideLayout(context) && path == '/inbox') {
                context.push(path);
              } else {
                context.go(path);
              }
            },
            child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 17, 16, 10),
                child: Row(children: [
                  Expanded(
                      child: Text(title,
                          style: context.text.titleScreen.copyWith(
                              fontSize: 18, fontWeight: FontWeight.w600))),
                  const Icon(Icons.chevron_right_rounded,
                      color: AppColors.grey, size: 20)
                ]))),
        ...children,
        const SizedBox(height: 10),
      ]));
}

class _Link extends StatelessWidget {
  const _Link(
      {required this.label,
      this.icon,
      this.onTap,
      this.accent = false,
      this.suffix});
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool accent;
  final String? suffix;
  @override
  Widget build(BuildContext context) => InkWell(
      onTap: onTap,
      child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Row(children: [
            if (icon != null) ...[
              Icon(icon,
                  size: 18, color: accent ? AppColors.primary : AppColors.grey),
              const SizedBox(width: 12)
            ],
            Expanded(
                child: Text(label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 16,
                        color: accent
                            ? AppColors.primary
                            : onTap == null
                                ? AppColors.grey
                                : AppColors.white))),
            if (suffix != null) ...[
              const SizedBox(width: 8),
              Text(suffix!, style: _secondary.copyWith(fontSize: 12))
            ],
          ])));
}
