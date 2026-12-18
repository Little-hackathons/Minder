import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:minder/app/app.dart';
import 'package:minder/core/database/database_service.dart';
import 'package:minder/shared/layout/splash_animation.dart';
import 'package:minder/shared/ui/design_scale.dart';

export 'package:minder/app/app.dart' show MinderApp;

Future<void> main() async {
  // Scales the whole UI to the Figma frame width (see DesignScale).
  MinderBinding.ensureInitialized();
  // Onest is under the SIL OFL, which must travel with the font.
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(const ['Onest'], text);
  });
  // Both start while the native launch screen is still shown: the database
  // opens in the background, the splash is parsed before the first frame.
  // A startup error is handled by MinderApp; ignore() only stops it from
  // being reported as uncaught if it fails before the app subscribes.
  final startup = _bootstrap()..ignore();
  final splash = defaultTargetPlatform == TargetPlatform.windows ||
          WidgetsBinding.instance.platformDispatcher.accessibilityFeatures
              .disableAnimations
      ? null
      : await loadSplashComposition();
  runApp(
    DesignScaleMediaQuery(
      child: ProviderScope(
        child: MinderApp(startup: startup, splash: splash),
      ),
    ),
  );
}

Future<void> _bootstrap() async {
  await initializeDateFormatting();
  await DatabaseService.instance.init();
}
