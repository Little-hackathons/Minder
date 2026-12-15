import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minder/core/logic/matrix_logic.dart';
import 'package:minder/data/matrix_repository.dart';
import 'package:minder/features/checklists/presentation/screens/checklists_screen.dart';
import 'package:minder/features/eisenhower/presentation/screens/eisenhower_screen.dart';
import 'package:minder/features/eisenhower/presentation/screens/quadrant_screen.dart';
import 'package:minder/features/home/home_screen.dart';
import 'package:minder/features/kanban/presentation/screens/kanban_screen.dart';
import 'package:minder/features/nine/nine_screen.dart';
import 'package:minder/features/settings/settings_screen.dart';

import 'helpers.dart';

/// English strings are longer: every main screen must still fit a 360 dp
/// phone without overflow.
void main() {
  setUpAll(loadAppFonts);

  final screens = <String, Widget>{
    'home': const HomeScreen(),
    'lists': const ChecklistsScreen(),
    'matrix': const EisenhowerScreen(),
    'quadrant': const QuadrantScreen(quadrant: Quadrant.notImportantNotUrgent),
    'kanban': const KanbanScreen(),
    'nine': const NineScreen(),
    'settings': const SettingsScreen(),
  };

  for (final MapEntry(key: name, value: screen) in screens.entries) {
    testWidgets('$name in English at 360 dp', (tester) async {
      final isar = (await tester.runAsync(openTestIsar))!;
      await tester.runAsync(() async {
        final m = MatrixRepository(isar);
        for (final q in Quadrant.values) {
          await m.add(q, 'A rather long task name to check wrapping');
        }
      });
      setViewport(tester, 360, height: 640);
      await tester.pumpWidget(
        ProviderScope(
          overrides: testOverrides(isar, DateTime(2026, 12, 15, 9)),
          child: testApp(screen, locale: const Locale('en')),
        ),
      );
      await settleIsar(tester);
      expect(tester.takeException(), isNull);
    });
  }
}
