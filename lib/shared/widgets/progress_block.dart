import 'package:flutter/material.dart';
import 'package:minder/core/theme/app_theme.dart';
import 'package:minder/shared/widgets/minder_block.dart';

/// «Блок прогресса»: header with the remaining time, «N из M …», percent
/// and a progress bar.
class ProgressBlock extends StatelessWidget {
  const ProgressBlock({
    super.key,
    required this.headline,
    required this.countLabel,
    required this.done,
    required this.total,
  });

  /// «Осталось: 3 ч 25 мин».
  final String headline;

  /// «8 из 13 выполнено».
  final String countLabel;
  final int done;
  final int total;

  double get _fraction => total == 0 ? 0 : (done / total).clamp(0, 1);

  @override
  Widget build(BuildContext context) {
    final lime = context.text.body.copyWith(color: AppColors.primary);
    final percent = (_fraction * 100).round();

    return MinderBlock(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            constraints: const BoxConstraints(minHeight: 54),
            color: AppColors.darkened,
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            alignment: Alignment.center,
            child: Text(headline, textAlign: TextAlign.center, style: lime),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(29, 8, 30, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    countLabel,
                    style: lime,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 12),
                Text('$percent%', style: lime),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(31, 8, 31, 13),
            child: _ProgressBar(fraction: _fraction),
          ),
        ],
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.fraction});

  final double fraction;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 4,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              color: AppColors.grey,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          TweenAnimationBuilder<double>(
            tween: Tween(end: fraction),
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => FractionallySizedBox(
              widthFactor: value,
              child: Container(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}
