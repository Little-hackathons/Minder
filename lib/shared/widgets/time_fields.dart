import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:minder/core/logic/time_window.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/l10n/l10n.dart';
import 'package:minder/shared/widgets/app_icon.dart';
import 'package:minder/shared/widgets/minder_buttons.dart';

/// Field with the lime outline and a clock icon on the right (Figma
/// 248:2382). Shows [value] or the grey [hint]; tapping calls [onTap].
class ClockField extends StatelessWidget {
  const ClockField({
    super.key,
    required this.value,
    required this.hint,
    required this.onTap,
    this.color = AppColors.primary,
  });

  final String? value;
  final String hint;
  final VoidCallback onTap;

  /// Outline and icon colour (deadlines use their urgency colour).
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(color: color, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 44,
          child: Row(
            children: [
              const SizedBox(width: 17),
              Expanded(
                child: Text(
                  value ?? hint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.body.copyWith(
                    color: value == null ? AppColors.grey : AppColors.white,
                  ),
                ),
              ),
              AppIcon(AppIcons.clock, size: 30, color: color),
              const SizedBox(width: 7),
            ],
          ),
        ),
      ),
    );
  }
}

/// Picker in a bottom sheet with «Отмена» / «Готово». Returns what
/// [read] gives for the wheel's state, or null when cancelled.
Future<T?> _showWheelSheet<T>(
  BuildContext context, {
  required Widget Function(ValueChanged<T> onChanged) wheel,
  required T initial,
  String? clearLabel,
  T? clearValue,
}) {
  var current = initial;
  final l10n = context.l10n;
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.grey,
                borderRadius: BorderRadius.circular(AppRadius.block),
              ),
            ),
            SizedBox(
              height: 216,
              child: CupertinoTheme(
                data: CupertinoThemeData(
                  brightness: Brightness.dark,
                  textTheme: CupertinoTextThemeData(
                    pickerTextStyle: context.text.titleObject,
                    dateTimePickerTextStyle: context.text.titleObject,
                  ),
                ),
                child: wheel((v) => current = v),
              ),
            ),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 16,
              children: [
                if (clearLabel != null)
                  DialogTextButton(
                    label: clearLabel,
                    color: AppColors.grey,
                    onPressed: () => Navigator.pop(context, clearValue),
                  ),
                DialogTextButton(
                  label: l10n.commonCancel,
                  color: AppColors.grey,
                  onPressed: () => Navigator.pop(context),
                ),
                DialogTextButton(
                  label: l10n.commonDone,
                  onPressed: () => Navigator.pop(context, current),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

/// Picks a duration with hour / minute / second wheels. Returns seconds,
/// 0 for «Без времени», or null when cancelled.
Future<int?> showDurationPicker(
  BuildContext context, {
  int? initialSeconds,
  bool allowClear = true,
}) {
  return _showWheelSheet<int>(
    context,
    initial: initialSeconds ?? 0,
    clearLabel: allowClear ? context.l10n.timeNone : null,
    clearValue: 0,
    wheel: (onChanged) => CupertinoTimerPicker(
      mode: CupertinoTimerPickerMode.hms,
      initialTimerDuration: Duration(seconds: initialSeconds ?? 0),
      onTimerDurationChanged: (d) => onChanged(d.inSeconds),
    ),
  );
}

/// Picks a time of day (24 h). Returns minutes from midnight or null.
Future<int?> showTimeOfDayPicker(
  BuildContext context, {
  required int initialMinutes,
}) {
  final now = DateTime.now();
  final initial = initialMinutes % TimeWindow.minutesPerDay;
  return _showWheelSheet<int>(
    context,
    initial: initial,
    wheel: (onChanged) => CupertinoDatePicker(
      mode: CupertinoDatePickerMode.time,
      use24hFormat: true,
      initialDateTime: DateTime(
        now.year,
        now.month,
        now.day,
        initial ~/ 60,
        initial % 60,
      ),
      onDateTimeChanged: (t) => onChanged(t.hour * 60 + t.minute),
    ),
  );
}
