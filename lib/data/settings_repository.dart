import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:minder/data/providers.dart';
import 'package:minder/shared/models/app_models.dart';

final settingsRepositoryProvider =
    Provider((ref) => SettingsRepository(ref.watch(isarProvider)));

/// Languages the app ships with, in the order they are offered.
const supportedLanguages = ['ru', 'en'];

class SettingsRepository {
  SettingsRepository(this._isar);

  final Isar _isar;

  Future<void> setLanguage(String code) async {
    assert(supportedLanguages.contains(code));
    await _isar.writeTxn(() async {
      final settings =
          await _isar.appSettings.get(AppSettings.singletonId) ?? AppSettings();
      settings.languageCode = code;
      await _isar.appSettings.put(settings);
    });
  }
}
