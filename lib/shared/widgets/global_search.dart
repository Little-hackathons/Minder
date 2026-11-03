import 'package:flutter/material.dart';
import 'package:vasion/core/database/database_service.dart';

Future<void> showGlobalSearchDialog(BuildContext context) async {
  final controller = TextEditingController();
  final query = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Theme.of(ctx).colorScheme.surface,
      title: const Text('Поиск'),
      content: TextField(
        controller: controller,
        autofocus: true,
        decoration: const InputDecoration(hintText: 'Введите запрос'),
        onSubmitted: (v) => Navigator.pop(ctx, v),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
        TextButton(onPressed: () => Navigator.pop(ctx, controller.text), child: const Text('Искать')),
      ],
    ),
  );

  if (query == null || query.trim().isEmpty) return;

  final results = await DatabaseService.instance.globalSearch(query.trim());
  final summary = results.entries.map((e) => '${e.key}: ${e.value.length}').join('\n');

  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Theme.of(ctx).colorScheme.surface,
      title: const Text('Результаты поиска'),
      content: Text(summary.isEmpty ? 'Ничего не найдено' : summary),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Ок')),
      ],
    ),
  );
}
