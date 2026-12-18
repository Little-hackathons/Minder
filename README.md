# Minder

![Minder](screenshots/desktop-home.png)

Личный офлайн-планировщик для Windows и Android, в котором собраны ключевые инструменты для организации дня: «Входящие» с быстрой записью, план дня «Девять дел» (1-3-5), списки с таймингами, матрица Эйзенхауэра и канбан-доски. Все данные хранятся локально на устройстве — без аккаунтов, подписок и интернета.

**Скачать (Windows и Android):** [Релиз 1.2.0](https://github.com/Little-hackathons/Minder/releases/tag/v1.2.0)

**Авторы:** исходный Minder — [VasinAlexander](https://github.com/VasinAlexander) · версия для Windows и обновление 1.2.0 — [DatskiDa](https://github.com/DatskiDa)

---

## Скриншоты

### Windows (десктоп)

| Главная | Входящие |
| :---: | :---: |
| ![Главная](screenshots/desktop-home.png) | ![Входящие](screenshots/desktop-inbox.png) |
| **Девять дел (1-3-5)** | **Матрица Эйзенхауэра** |
| ![Девять дел](screenshots/desktop-nine.png) | ![Матрица Эйзенхауэра](screenshots/desktop-matrix.png) |

### Android (телефон)

| Главная | Матрица | Канбан |
| :---: | :---: | :---: |
| <img src="screenshots/mobile-home.png" width="230" alt="Главная на Android"> | <img src="screenshots/mobile-matrix.png" width="230" alt="Матрица на Android"> | <img src="screenshots/mobile-kanban.png" width="230" alt="Канбан на Android"> |

---

## Что внутри

| Раздел | Назначение |
| --- | --- |
| **Главная** | Сводка дня с пейзажем, плавным восходом и прогрессом: «Девять дел», последние входящие, активный список, мини-матрица и ближайшие дедлайны канбана. |
| **Входящие** | Быстрая запись мыслей и задач, пошаговый разбор с переносом в списки, канбан, матрицу и план дня без дублирования, календарь, архив идей и корзина. |
| **Девять дел** | План дня по правилу 1-3-5: одно большое, три средних и пять маленьких дел с оценкой времени и плавным индикатором выполнения. |
| **Списки** | Чек-листы с длительностью пунктов, временными окнами (например, утро и вечер) и перетаскиванием порядка. |
| **Матрица Эйзенхауэра** | Четыре квадранта приоритетов с просмотром задач прямо на карточках и отправкой дел в «Девять дел». |
| **Канбан** | Доски с тремя колонками статусов, перетаскиванием карточек, приоритетами, дедлайнами и индикатором «горящих» задач. |

- **Полностью локально:** база работает на Isar прямо на устройстве, с автоматической резервной копией при обновлении схемы.
- **Язык и тема:** русский и английский интерфейс, спокойная тёмная тема и шрифт **Onest**.
- **Адаптивный интерфейс:** боковая панель и оконные меню на ПК, компактная нижняя навигация с подписями вкладок на телефоне.

---

## Управление и горячие клавиши

- **Windows:** `Ctrl+Shift+M` — глобальная быстрая запись из любого окна, `Ctrl+N` — новая запись внутри приложения, перетаскивание карточек канбана и пунктов списков мышью.
- **Android:** нижняя панель с быстрым переключением разделов и центральной кнопкой `+`; окно быстрой записи автоматически поднимается над клавиатурой.

---

## Установка и сборка

### Готовые сборки

Скачайте архив или APK со страницы [Releases](https://github.com/Little-hackathons/Minder/releases/latest):

- **Windows (x64):** распакуйте `Minder-1.2.0-windows-x64.zip` целиком и запустите `minder.exe` (рядом должны оставаться DLL и папка `data`).
- **Android:** установите `Minder-1.2.0-android-preview-arm64.apk` для современных 64-битных телефонов (или `armv7` для старых 32-битных; Android 7.0+, ставится как **Minder Preview** рядом с основным приложением и не затрагивает его базу).

### Сборка из исходников (Windows)

Требуется Flutter 3.41 и Visual Studio с компонентом «Разработка классических приложений на C++».

```powershell
flutter pub get
flutter run -d windows
flutter build windows --release
```

Готовая x64-сборка находится в `build/windows/x64/runner/Release`.

### Сборка из исходников (Android)

```bash
flutter pub get
dart run build_runner build                  # модели Isar
flutter gen-l10n
flutter run                                  # отладка на устройстве
flutter build apk --release --split-per-abi  # нужен android/key.properties
flutter test
```

Для подписанной release-сборки положите рядом `android/key.properties` (файл и ключ не коммитятся):

```properties
storeFile=C:/путь/к/minder-release.jks
storePassword=...
keyAlias=minder
keyPassword=...
```

---

## Стек и структура проекта

- **Технологии:** Flutter 3.41, Dart 3.11, Riverpod, go_router, Isar, gen-l10n.
- [lib/main.dart](lib/main.dart) — точка входа и инициализация локальной базы.
- [lib/app/](lib/app/) — корневой виджет `MinderApp` и маршрутизация (`go_router`).
- [lib/core/](lib/core/) — база Isar и миграции, чистая доменная логика и тема оформления.
- [lib/data/](lib/data/) — провайдеры Riverpod и репозитории по разделам (`inbox`, `nine`, `lists`, `matrix`, `kanban`, `settings`).
- [lib/features/](lib/features/) — экраны и диалоги разделов в единой плоской структуре.
- [lib/shared/](lib/shared/) — модели Isar (`models/`), каркас и навигация (`layout/`), дизайн-система (`ui/`).
- [lib/l10n/](lib/l10n/) — локализация интерфейса (русский и английский).
- [assets/](assets/) — иконки SVG, шрифт Onest и Lottie-анимация заставки.
- [test/](test/) — модульные, виджетные и интеграционные тесты (`flutter test`).
- [CONTRIBUTING.md](CONTRIBUTING.md) — памятка по архитектуре, миграциям Isar и локализации.
- [.github/workflows/ci.yml](.github/workflows/ci.yml) — CI в GitHub Actions (`flutter analyze`, `flutter test`, сборка Windows).

---

## Лицензия и авторы

- Код проекта распространяется под лицензией [MIT](LICENSE).
- Исходный проект Minder — [VasinAlexander](https://github.com/VasinAlexander).
- Версия для Windows, раздел «Входящие» и обновление 1.2.0 — [DatskiDa](https://github.com/DatskiDa).
- В оформлении используется свободный шрифт **Onest** (лицензия SIL OFL 1.1, см. [assets/fonts/OFL.txt](assets/fonts/OFL.txt)).
- Приложение работает полностью офлайн и не отправляет пользовательские данные в сеть.
