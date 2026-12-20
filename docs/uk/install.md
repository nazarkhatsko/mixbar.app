<p align="right"><sub>🌐 <a href="../en/install.md">English</a> · <b>Українська</b></sub></p>

<sub>[← MixBar](../../README.uk.md) · [Посібник](guide.md) · **Встановлення** · [Проблеми](troubleshooting.md) · [Розробка](development.md)</sub>

# 🚀 Встановлення

**Потрібно:** macOS 14.2 або новіша, Apple silicon чи Intel.

## Завантаження

1. Завантажте **[MixBar.dmg](https://github.com/nazarkhatsko/mixbar.app/releases/latest/download/MixBar.dmg)** з останнього релізу.
2. Відкрийте його й перетягніть **MixBar** у *Програми*.
3. Застосунок не нотаризований, тож уперше відкрийте його правим кліком → **Відкрити**.

Якщо macOS однаково блокує його, виконайте:

```bash
xattr -dr com.apple.quarantine /Applications/MixBar.app
```

Усі версії — на сторінці [Releases](https://github.com/nazarkhatsko/mixbar.app/releases).

## Одним рядком

```bash
curl -fsSL https://raw.githubusercontent.com/nazarkhatsko/mixbar.app/main/scripts/remote-install.sh | bash
```

Встановлює останній реліз у `~/Applications` і запускає його. Щоб оновитися, просто виконайте ще раз.

## З вихідного коду

Див. [Розробка](development.md).

## Дозволи

macOS питає один раз, коли функції вперше потрібен дозвіл:

| Дозвіл | Коли | Навіщо |
|---|---|---|
| **Запис аудіо** | Ви вперше рухаєте повзунок | Щоб керувати звуком застосунку. Нічого не записується й не зберігається |
| **Камера** | Ви вперше натискаєте «Показати прев'ю» | Для прев'ю. Нічого не покидає ваш Mac |

## Видалення

```bash
rm -rf ~/Applications/MixBar.app /Applications/MixBar.app   # застосунок
defaults delete local.mixbar.app                            # гучність застосунків (за бажанням)
```
