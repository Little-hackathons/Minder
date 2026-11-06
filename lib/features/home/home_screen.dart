import 'package:flutter/material.dart';
import 'package:minder/shared/widgets/settings_button.dart';

/// Temporary home screen. Phase 4 replaces it with the dashboard
/// (nine things, lists, matrix and kanban widgets).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Minder'),
        actions: [
          const SettingsButton(),
          SizedBox(width: 16),
        ],
      ),
      body: const Center(child: Text('Главная в разработке')),
    );
  }
}
