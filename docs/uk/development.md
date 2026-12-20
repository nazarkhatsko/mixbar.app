<sub>[← MixBar](../../README.uk.md) · [Посібник](guide.md) · [Встановлення](install.md) · [Проблеми](troubleshooting.md) · **Розробка** · [English](../en/development.md)</sub>

# 🛠 Розробка

## Збирання з вихідного коду

Потрібен Xcode 16 або новіший для Swift Testing; MixBar працює на macOS 14.2 і новіших. Збирайте в Xcode 26, як CI і релізи, щоб на macOS 26 перемикач вкладок був у Liquid Glass; старіший Xcode малює звичайну капсулу.

```bash
git clone https://github.com/nazarkhatsko/mixbar.app.git
cd mixbar.app
make install
```

| Команда | Що робить |
|---|---|
| `make install` | Збирає, встановлює в `~/Applications` і запускає |
| `make build` | Збирає `build/MixBar.app` |
| `make run` | Збирає і запускає з `build/` |
| `make test` | Запускає юніт-тести |
| `make package` | Релізні ZIP + DMG у `build/dist/` |
| `make uninstall` | Видаляє застосунок (гучність застосунків зберігається) |
| `make clean` | Видаляє кеші збирання. Запустіть після переміщення теки проєкту |

Змінні середовища: `CONFIG=debug`, `VERSION=1.2.0`, `ARCHS="arm64 x86_64"`, `SIGN_IDENTITY="Developer ID Application: …"`, `DEST=/Applications`.

## Релізи

- **CI:** [`ci.yml`](../../.github/workflows/ci.yml) запускає тести і збирає кожен push у `main` і кожен pull request.
- **Реліз:** [`release.yml`](../../.github/workflows/release.yml) спрацьовує на тег `v*` або публікацію релізу. Збирає універсальний застосунок і додає `MixBar.dmg`, `MixBar-<версія>.dmg`, `MixBar-<версія>.zip` і `SHA256SUMS.txt`.

```bash
git tag v0.1.0
git push origin v0.1.0
```

## 🌐 Переклад MixBar

Кожен рядок має сталий ключ у [`Strings.swift`](../../Sources/UI/Strings.swift); англійський текст є типовим. Щоб додати мову інтерфейсу, наприклад іспанську:

1. Скопіюйте `Resources/en.lproj` у `Resources/es.lproj`.
2. Перекладіть значення в `Localizable.strings` і `InfoPlist.strings`. `%@` лишіть як є.
3. Додайте `es` у `CFBundleLocalizations` у [`Resources/Info.plist`](../../Resources/Info.plist).
4. Запустіть `make strings`: він покаже пропущені ключі й `%@`, що не збігаються з англійською.

Нова мова сама з'явиться в *Налаштування → Мова застосунку*.

## Архітектура

MixBar — це Swift-пакет, поділений на шари. Кожен модуль залежить лише від шарів вище, тож модель нічого не знає про AppKit, а екран нічого не знає про вікна.

```
Core ─────────────┐
  ├── Platform    │
  └── UI          │
        └── Features/Mixer, Features/Settings
              └── MixBar (застосунок)
```

| Модуль | Що всередині |
|---|---|
| `Core` | Розрахунок гучності, налаштування застосунків і тема (`Preferences`), назви мов, групування допоміжних процесів під їхнім застосунком. Лише Foundation, покрито тестами |
| `Platform` | Core Audio: аудіопроцеси, пристрої виводу та вводу (`AudioInput`: мікрофон за замовчуванням, гучність, вимкнення), камери та прев'ю камери (`Cameras`, `CameraPreview`), `ProcessTap` (tap → aggregate device → гучність → вивід), назви та іконки застосунків, вибір мови інтерфейсу (`InterfaceLanguage`) |
| `UI` | Рядки (`L10n`), палітра, індикатор рівня, кнопки, значення середовища |
| `Features/Mixer` | `MixerModel` (які застосунки грають, перехоплення їхнього звуку), `MicrophoneModel` (пристрій вводу, вимкнення, хто слухає), `CameraModel` (камери та прев'ю) і екран мікшера з вкладками «Звук», «Мікрофон» і «Камера» |
| `Features/Settings` | Вікно налаштувань (тема й мова застосунку) і вікно «Про MixBar» |
| `MixBar` | `main.swift`, `AppDelegate`, композиційний корінь (`AppEnvironment`), іконка в рядку меню, меню, вікна налаштувань і «Про MixBar» |

### Шлях звуку

```
застосунок ──▶ process tap (оригінал заглушено) ──▶ приватний aggregate device ──▶ IOProc × гучність ──▶ вивід
```

IOProc працює в потоці реального часу: без виділення пам'яті та блокувань. Гучність і пікове значення передаються через звичайні вказівники на `Float`.
