# Разработка Minder

Короткая памятка по архитектуре и правилам работы с проектом.

## Архитектура и поток данных

```text
UI (lib/features/*) ──► Riverpod StreamProvider (lib/data/providers.dart) ──► Isar
        │                                                                      ▲
        └──────────────► Repositories (lib/data/*_repository.dart) ────────────┘
```

- **Чтение:** экраны подписываются на реактивные `StreamProvider` из [lib/data/providers.dart](lib/data/providers.dart).
- **Запись:** все изменения идут через репозитории в [lib/data/](lib/data/) внутри `isar.writeTxn(...)`.
- **Чистая логика:** расчёт длительностей, окон времени, статусов канбана и квадрантов матрицы вынесен в [lib/core/logic/](lib/core/logic/) без зависимостей от Flutter UI.

## Структура `lib/`

```text
lib/
├── main.dart               Точка входа, инициализация базы и шрифта
├── app/                    MinderApp (app.dart) и маршрутизация (router.dart)
├── core/
│   ├── database/           Открытие Isar, миграции и автобэкап схемы
│   ├── logic/              Чистая доменная логика (канбан, матрица, время)
│   └── theme/              Цвета, типографика, отступы, тема
├── data/                   Провайдеры Riverpod и репозитории по разделам
├── features/               Экраны и диалоги (плоско: home, inbox, nine, checklists, eisenhower, kanban, settings)
├── shared/
│   ├── layout/             Каркас приложения, навигация, шапки, заставка
│   ├── models/             Модели Isar и сгенерированный app_models.g.dart
│   └── ui/                 Компоненты дизайн-системы (кнопки, карточки, диалоги)
└── l10n/                   Файлы переводов ARB и сгенерированные локализации
```

## Частые задачи

### Изменение моделей Isar
1. Обновите модели в [lib/shared/models/app_models.dart](lib/shared/models/app_models.dart).
2. Перегенерируйте адаптеры:
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```
3. При изменении схемы добавьте проверку миграции в [lib/core/database/migrations.dart](lib/core/database/migrations.dart) и тест в [test/migrations_test.dart](test/migrations_test.dart).

### Добавление строк локализации
1. Добавьте ключ в оба файла: [lib/l10n/app_ru.arb](lib/l10n/app_ru.arb) и [lib/l10n/app_en.arb](lib/l10n/app_en.arb).
2. Перегенерируйте классы локализации:
   ```bash
   flutter gen-l10n
   ```

## Важные ограничения
- **Не меняйте `applicationId`** (`com.vasin.vasion`) в [android/app/build.gradle.kts](android/app/build.gradle.kts): Android привязывает установленное приложение и его локальную базу к этому идентификатору.
- **Не коммитьте** `android/key.properties`, `*.jks`, `*.keystore` и `.env`.

## Проверка перед коммитом

```bash
flutter analyze
flutter test
```
