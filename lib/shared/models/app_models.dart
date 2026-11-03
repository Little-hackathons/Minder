import 'package:isar/isar.dart';

part 'app_models.g.dart';

// ─── ТЕГИ ───────────────────────────────────────────────────────────────────

@collection
class Tag {
  Id id = Isar.autoIncrement;
  
  @Index(unique: true)
  late String uid;
  late String name;
  late int colorValue;
  late DateTime createdAt;
}

// ─── КАНБАН ──────────────────────────────────────────────────────────────────

@collection
class KanbanBoard {
  Id id = Isar.autoIncrement;
  
  @Index(unique: true)
  late String uid;
  late String title;
  late int colorValue;
  late int position;
  late DateTime createdAt;
  late DateTime updatedAt;
  late int syncVersion;
}

@collection
class KanbanColumn {
  Id id = Isar.autoIncrement;
  
  @Index(unique: true)
  late String uid;
  late String boardUid;
  late String title;
  late int position;
  late int colorValue;
  late DateTime createdAt;
  late DateTime updatedAt;
  late int syncVersion;
}

@collection
class KanbanCard {
  Id id = Isar.autoIncrement;
  
  @Index(unique: true)
  late String uid;
  late String columnUid;
  late String boardUid;
  late String title;
  late String description;
  late int position;
  late int priority;          // 0=none 1=low 2=medium 3=high
  late int colorValue;
  DateTime? dueDate;
  late bool isCompleted;
  late DateTime createdAt;
  late DateTime updatedAt;
  late int syncVersion;
  
  List<String> tags = [];
  List<String> checklistItemUids = [];
  List<String> linkedEntityUids = [];
  String? notificationId;
}

// ─── ЧЕКЛИСТЫ ────────────────────────────────────────────────────────────────

@collection
class Checklist {
  Id id = Isar.autoIncrement;
  
  @Index(unique: true)
  late String uid;
  late String title;
  late int colorValue;
  late bool isTemplate;
  late bool isPinned;
  DateTime? dueDate;
  late DateTime createdAt;
  late DateTime updatedAt;
  late int syncVersion;
  
  List<String> tags = [];
  String? linkedEntityUid;
}

@collection
class ChecklistItem {
  Id id = Isar.autoIncrement;
  
  @Index(unique: true)
  late String uid;
  late String checklistUid;
  String? parentItemUid;      // для вложенных подпунктов
  late String title;
  late bool isCompleted;
  late int position;
  DateTime? dueDate;
  DateTime? reminderAt;
  late DateTime createdAt;
  late DateTime updatedAt;
  late int syncVersion;
}

// ─── МАТРИЦА ЭЙЗЕНХАУЭРА ─────────────────────────────────────────────────────

@collection
class EisenhowerTask {
  Id id = Isar.autoIncrement;
  
  @Index(unique: true)
  late String uid;
  late String title;
  late String description;
  late int quadrant;          // 1=важно+срочно 2=важно+несрочно 
                               // 3=неважно+срочно 4=неважно+несрочно
  late bool isCompleted;
  DateTime? dueDate;
  DateTime? reminderAt;
  late int position;          // позиция внутри квадранта
  late DateTime createdAt;
  late DateTime updatedAt;
  late int syncVersion;
  
  List<String> tags = [];
  String? linkedEntityUid;    // связь с карточкой канбана, событием и т.д.
}
