import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lottie/lottie.dart';
import 'package:minder/core/database/database_service.dart';
import 'package:minder/app/router.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/data/providers.dart';
import 'package:minder/l10n/app_localizations.dart';
import 'package:minder/l10n/l10n.dart';
import 'package:minder/shared/widgets/design_scale.dart';
import 'package:minder/shared/widgets/scroll_behavior.dart';
import 'package:minder/shared/widgets/splash_animation.dart';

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

class MinderApp extends StatefulWidget {
  const MinderApp({super.key, required this.startup, this.splash});

  final Future<void> startup;

  /// Parsed splash animation; null skips the splash.
  final LottieComposition? splash;

  @override
  State<MinderApp> createState() => _MinderAppState();
}

class _MinderAppState extends State<MinderApp> {
  static const _splashFadeDuration = Duration(milliseconds: 300);

  bool _ready = false;
  String? _startupError;

  // Splash plays only on a cold start: this state lives as long as the process.
  late bool _splashAnimationDone = widget.splash == null;
  late bool _splashVisible = widget.splash != null;
  bool _splashFadingOut = false;

  // The app is mounted only after the animation ends, so its heavy first
  // build doesn't steal frames from the splash.
  bool _appMounted = false;

  @override
  void initState() {
    super.initState();
    widget.startup.then(
      (_) {
        if (!mounted) return;
        setState(() => _ready = true);
        _maybeRevealApp();
      },
      onError: (Object e) {
        debugPrint('Startup bootstrap failed: $e');
        if (!mounted) return;
        setState(() => _startupError = e.toString());
        _maybeRevealApp();
      },
    );
  }

  void _onSplashAnimationFinished() {
    if (!mounted) return;
    _splashAnimationDone = true;
    _maybeRevealApp();
  }

  /// Once the animation has ended and startup is done, mounts the app under
  /// the held last splash frame and fades the splash out after the app's
  /// first frame is drawn. If the database is slower, the last frame waits.
  Future<void> _maybeRevealApp() async {
    if (!mounted || _appMounted) return;
    if (!_splashAnimationDone || (!_ready && _startupError == null)) return;

    setState(() => _appMounted = true);
    if (!_splashVisible) return;

    await SchedulerBinding.instance.endOfFrame;
    await SchedulerBinding.instance.endOfFrame;
    if (mounted) setState(() => _splashFadingOut = true);
  }

  @override
  Widget build(BuildContext context) {
    // The app always stays the first Stack child so removing the splash
    // overlay doesn't rebuild the router.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _buildApp(),
          if (_splashVisible)
            AbsorbPointer(
              child: AnimatedOpacity(
                opacity: _splashFadingOut ? 0 : 1,
                duration: _splashFadeDuration,
                curve: Curves.easeOut,
                onEnd: () {
                  if (_splashFadingOut) setState(() => _splashVisible = false);
                },
                child: SplashAnimation(
                  composition: widget.splash!,
                  onFinished: _onSplashAnimationFinished,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildApp() {
    if (!_appMounted) return const ColoredBox(color: kSplashBackground);

    if (!_ready) {
      if (_startupError == null) {
        return const ColoredBox(color: kSplashBackground);
      }
      return MaterialApp(
        title: 'Minder',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark(),
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    // Shown before settings load, so in both languages.
                    'Не удалось запустить приложение\nThe app failed to start',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _startupError!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // The language comes from the settings stored in the database.
    return Consumer(
      builder: (context, ref, _) {
        final language =
            ref.watch(settingsProvider).valueOrNull?.languageCode ?? 'ru';
        return MaterialApp.router(
          onGenerateTitle: (context) => context.l10n.appTitle,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark(),
          routerConfig: router,
          scrollBehavior: const MinderScrollBehavior(),
          locale: Locale(language),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
        );
      },
    );
  }
}
