<p align="right"><sub>🌐 <a href="../en/development.md">English</a> · <b>Українська</b></sub></p>

<sub>[← MixBar](../../README.uk.md) · [Посібник](guide.md) · [Встановлення](install.md) · [Проблеми](troubleshooting.md) · **Розробка**</sub>

# 🛠 Розробка

## Збирання з вихідного коду

Потрібен Xcode 16 або новіший. Збирайте в **Xcode 26**, як CI і релізи, щоб на macOS 26 перемикач вкладок був у Liquid Glass.

```bash
git clone https://github.com/nazarkhatsko/mixbar.app.git
cd mixbar.app
make install
```

| Команда | Що робить |
|---|---|
| `make install` | Зібрати, встановити в `~/Applications` і запустити |
| `make run` | Зібрати й запустити з `build/` |
| `make build` | Зібрати `build/MixBar.app` |
| `make test` | Запустити тести й перевірити переклади |
| `make package` | Релізні ZIP + DMG у `build/dist/` |
| `make uninstall` | Видалити застосунок (гучність застосунків зберігається) |
| `make clean` | Видалити кеш збірки; запускайте після переміщення папки проєкту |

Змінні середовища: `CONFIG=debug`, `VERSION=1.2.0`, `ARCHS="arm64 x86_64"`, `SIGN_IDENTITY="Developer ID Application: …"`, `DEST=/Applications`.

Застосунок підписаний із hardened runtime і дозволами на аудіовхід і камеру ([`MixBar.entitlements`](../../Resources/MixBar.entitlements)); без них macOS мовчки не дає ні звуку для перехоплення, ні камери.

## Архітектура

Swift-пакет із шарів; кожен модуль залежить лише від тих, що вище.

```
Core ─────────────┐
  ├── Platform    │
  └── UI          │
        └── Features/Mixer, Features/Settings
              └── MixBar (застосунок)
```

| Модуль | Що всередині |
|---|---|
| `Core` | Обчислення гучності, налаштування застосунків, параметри. Лише Foundation, покритий тестами |
| `Platform` | Core Audio й AVFoundation: аудіопроцеси, пристрої, мікрофон, камери, `ProcessTap` |
| `UI` | Рядки (`L10n`), палітра, спільні елементи |
| `Features/Mixer` | `MixerModel`, `MicrophoneModel`, `CameraModel` і мікшер із трьома вкладками |
| `Features/Settings` | Вікна налаштувань і «Про MixBar» |
| `MixBar` | `AppDelegate`, `AppEnvironment`, іконка в рядку меню, меню й вікна |

### Шлях звуку

```
застосунок ──▶ process tap (оригінал без звуку) ──▶ приватний aggregate device ──▶ IOProc × гучність ──▶ вивід
```

IOProc працює в потоці реального часу: жодних виділень пам'яті, блокувань чи викликів Swift runtime, що можуть заблокувати. Застосунок перехоплюється, лише коли цього вимагають його налаштування; решта звучить звичайним шляхом.

## 🌐 Переклад

Кожен рядок має сталий ключ у [`Strings.swift`](../../Sources/UI/Strings.swift), англійська — за замовчуванням. Щоб додати мову, наприклад іспанську:

1. Скопіюйте `Resources/en.lproj` у `Resources/es.lproj` і перекладіть `Localizable.strings` та `InfoPlist.strings`. `%@` лишайте як є.
2. Додайте `es` до `CFBundleLocalizations` в [`Info.plist`](../../Resources/Info.plist).
3. Запустіть `make strings`, щоб побачити пропущені ключі.

Після цього мова з'явиться в «Налаштування → Мова застосунку».

## Релізи

- [`ci.yml`](../../.github/workflows/ci.yml) запускає тести й збирання на кожен push у `main` і кожен pull request.
- [`release.yml`](../../.github/workflows/release.yml) запускається на тег `v*` і додає `MixBar.dmg`, `MixBar-<version>.dmg`, `MixBar-<version>.zip` і `SHA256SUMS.txt`.

```bash
git tag -a v1.2.0 -m "MixBar 1.2.0"
git push origin v1.2.0
```

## Повідомлення комітів

[Conventional Commits](https://www.conventionalcommits.org/): `<type>(<scope>): <subject>`, англійською, у наказовому способі, до 72 символів — `feat(mixer): pick an output device per app`, `fix(audio): …`, `docs: …`. Одна логічна зміна на коміт; `main` завжди має збиратися й проходити `make test`.
