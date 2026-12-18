import 'package:isar/isar.dart';

part 'app_models.g.dart';

// Isar adapts the stored data to this schema when the database opens:
// added fields read as their defaults, removed fields and collections are
// dropped. Bump DatabaseService.layout whenever this file changes so the
// raw database file is backed up before that happens.

// ─── КАНБАН ──────────────────────────────────────────────────────────────────

/// The three fixed kanban statuses (columns of a board).
enum CardStatus {
  notStarted(0),
  inProgress(1),
  done(2);

  const CardStatus(this.value);

  /// Stored value; never reorder or reuse.
  final int value;
}

@collection
class KanbanBoard {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String uid;
  late String title;
  late int position;
  late DateTime createdAt;
  late DateTime updatedAt;
}

@collection
class KanbanCard {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String uid;
  @Index()
  late String boardUid;
  late String title;
  late String description;

  /// Position inside its status.
  late int position;
  late int priority; // 0=none 1=low 2=medium 3=high
  DateTime? dueDate;
  late DateTime createdAt;
  late DateTime updatedAt;

  @Enumerated(EnumType.value, 'value')
  CardStatus status = CardStatus.notStarted;

  @ignore
  bool get isDone => status == CardStatus.done;
}

// ─── ЧЕКЛИСТЫ ────────────────────────────────────────────────────────────────

@collection
class Checklist {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String uid;
  late String title;
  late DateTime createdAt;
  late DateTime updatedAt;

  /// Daily time window in minutes from midnight; both null for a plain list.
  /// The end may be 1440 (midnight at the end of the day) and may be smaller
  /// than the start for a window that crosses midnight.
  int? windowStart;
  int? windowEnd;

  /// Position on the lists screen.
  int position = 0;

  @ignore
  bool get hasWindow => windowStart != null && windowEnd != null;
}

@collection
class ChecklistItem {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String uid;
  @Index()
  late String checklistUid;
  late String title;
  late bool isCompleted;
  late int position;
  late DateTime createdAt;
  late DateTime updatedAt;

  /// Optional duration, used for «Осталось: …».
  int? durationSeconds;
}

// ─── МАТРИЦА ЭЙЗЕНХАУЭРА ─────────────────────────────────────────────────────

@collection
class EisenhowerTask {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String uid;
  late String title;
  late int quadrant; // 1=важно+срочно 2=важно+несрочно
  // 3=неважно+срочно 4=неважно+несрочно
  late bool isCompleted;
  late int position; // position inside the quadrant
  late DateTime createdAt;
  late DateTime updatedAt;

  // «В работе» is not stored here: a task is in work while a NineThing
  // points at it (NineThing.eisenhowerTaskUid). One link, no drift.
}

// ─── ДЕВЯТЬ ДЕЛ (1-3-5) ──────────────────────────────────────────────────────

/// Size of a «Девять дел» item and how many slots each size has.
enum NineSize {
  big(0, 1),
  medium(1, 3),
  small(2, 5);

  const NineSize(this.value, this.slots);

  /// Stored value; never reorder or reuse.
  final int value;
  final int slots;

  static const totalSlots = 9;
}

@collection
class NineThing {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String uid;
  late String title;

  @Enumerated(EnumType.value, 'value')
  NineSize size = NineSize.small;

  /// Required duration.
  late int durationSeconds;
  bool isCompleted = false;

  /// Position inside its size group.
  int position = 0;

  /// The matrix task this item was sent from, if any.
  @Index()
  String? eisenhowerTaskUid;

  late DateTime createdAt;
  late DateTime updatedAt;
}

// ─── НАСТРОЙКИ ───────────────────────────────────────────────────────────────

/// Single settings record (id 0).
@collection
class AppSettings {
  static const singletonId = 0;

  Id id = singletonId;

  /// Version of the data layout; migrations run once when it is behind.
  int schemaVersion = 0;

  /// 'ru' or 'en'.
  String languageCode = 'ru';
}

@collection
class InboxEntry {
  Id id = Isar.autoIncrement;
  late String text;
  late DateTime createdAt;
  DateTime? scheduledFor;
  bool completed = false;
  bool archived = false;
  bool trashed = false;
}
