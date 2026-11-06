import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/shared/widgets/minder_scaffold.dart';
import 'package:minder/shared/widgets/screen_header.dart';

/// Temporary home screen. Phase 4 replaces the body with the dashboard
/// (nine things, lists, matrix and kanban widgets).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final date = DateFormat('EEEE, d MMMM', 'ru').format(DateTime.now());
    return MinderScaffold(
      header: TopLevelHeader(title: 'Minder', subtitle: date),
      body: Center(
        child: Text(
          'Главная в разработке',
          style: context.text.body.copyWith(color: AppColors.grey),
        ),
      ),
    );
  }
}
