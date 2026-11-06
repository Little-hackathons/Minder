import 'package:minder/core/theme/app_colors.dart';

/// The four Eisenhower quadrants. [id] is what [EisenhowerTask.quadrant]
/// stores.
enum Quadrant {
  importantUrgent(1, Urgency.stage1),
  importantNotUrgent(2, Urgency.stage3),
  notImportantUrgent(3, Urgency.stage2),
  notImportantNotUrgent(4, Urgency.stage4);

  const Quadrant(this.id, this.urgency);

  final int id;
  final Urgency urgency;

  static Quadrant of(int id) => Quadrant.values
      .firstWhere((q) => q.id == id, orElse: () => importantUrgent);
}
