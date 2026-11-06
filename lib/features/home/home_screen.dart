import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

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
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: const Center(child: Text('Главная в разработке')),
    );
  }
}
