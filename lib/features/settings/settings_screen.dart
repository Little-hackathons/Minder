import 'package:flutter/material.dart';

/// Temporary settings screen. Phase 4 adds the language switch.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Настройки')),
      body: const Center(child: Text('Скоро здесь будет выбор языка')),
    );
  }
}
