# Minder

Личный планировщик для Android и Windows: всё, что помогает держать день в руках, в одном месте.

- **Главная** — сводка дня с пейзажем и прогрессом: «Девять дел», входящие, активный список, мини-матрица и ближайшие дедлайны канбана.
- **Входящие** — быстрая запись мыслей и задач (в Windows — глобальная клавиша `Ctrl+Shift+M`), пошаговый разбор с переносом в списки, канбан, матрицу и план дня, календарь, архив и корзина.
- **Списки** — чек-листы с длительностью пунктов и временными окнами (например, утро и вечер).
- **Матрица Эйзенхауэра** — четыре квадранта; задачи можно отправлять в работу в «Девять дел».
- **Канбан** — доски с тремя статусами, перетаскивание карточек, приоритеты и дедлайны; ярлык доски сам показывает, где горит.
- **Девять дел** — правило 1-3-5: одно большое, три средних, пять маленьких дел на день.
- Русский и английский интерфейс, тёмная тема.

## Стек

Flutter 3.41, Dart 3.11, Riverpod, go_router, Isar (локальная база), gen-l10n.

## Windows

- Исходный Minder — [VasinAlexander](https://github.com/VasinAlexander).
- Версия для Windows — [DatskiDa](https://github.com/DatskiDa).

Для сборки нужен Flutter 3.41 и Visual Studio с компонентом «Разработка классических приложений на C++».

~~~powershell
flutter pub get
flutter run -d windows
flutter build windows --release
~~~

Готовая x64-сборка находится в `build/windows/x64/runner/Release`. Для запуска нужна вся папка сборки вместе с `minder.exe`, DLL и каталогом `data`.

## Сборка Android

```bash
flutter pub get
dart run build_runner build   # модели Isar
flutter gen-l10n
flutter run                   # отладка на устройстве
flutter build apk --release   # нужен android/key.properties с ключом подписи
flutter test
```

Для release-сборки положите рядом `android/key.properties`:

```properties
storeFile=C:/путь/к/minder-release.jks
storePassword=...
keyAlias=minder
keyPassword=...
```

Файл и ключ не коммитятся.
