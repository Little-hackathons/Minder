import 'package:flutter/widgets.dart';
import 'package:minder/core/logic/durations.dart';
import 'package:minder/l10n/app_localizations.dart';

export 'package:minder/l10n/app_localizations.dart';

extension L10nContext on BuildContext {
  /// The app strings for the current language: `context.l10n.homeNine`.
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// Language code for `intl` date formats.
  String get localeName => l10n.localeName;
}

extension DurationL10n on AppLocalizations {
  DurationUnits get durationUnits =>
      (hour: unitHour, minute: unitMinute, second: unitSecond);

  /// «3 ч 25 мин» in the current language.
  String duration(int seconds) => formatDuration(seconds, durationUnits);
}
