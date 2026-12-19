<sub>[← MixBar](../../README.uk.md) · [Посібник](guide.md) · **Встановлення** · [Проблеми](troubleshooting.md) · [Розробка](development.md) · [English](../en/install.md)</sub>

# 🚀 Встановлення

MixBar потребує **macOS 14.2** або новішої.

## Образ диска

1. Завантажте [**MixBar.dmg**](https://github.com/nazarkhatsko/mixbar.app/releases/latest/download/MixBar.dmg).
2. Відкрийте його і перетягніть MixBar у *Програми*.
3. Застосунок не нотаризований. Якщо macOS його блокує, клацніть MixBar правою кнопкою → **Відкрити** або виконайте:

```bash
xattr -dr com.apple.quarantine /Applications/MixBar.app
```

## Термінал

```bash
curl -fsSL https://raw.githubusercontent.com/nazarkhatsko/mixbar.app/main/scripts/remote-install.sh | bash
```

Щоб оновити, виконайте ту саму команду ще раз. Параметри: `MIXBAR_VERSION=v1.2.0`, `MIXBAR_DEST=/Applications`.

## З вихідного коду

```bash
git clone https://github.com/nazarkhatsko/mixbar.app.git
cd mixbar.app
make install
```

## Дозвіл

Коли ви вперше зсунете повзунок, macOS попросить дозволити **запис аудіо**. Він потрібен MixBar, щоб перехопити звук застосунку. Нічого не записується і не зберігається.

## Видалення

```bash
make uninstall
```

або просто видаліть `MixBar.app`. Гучність застосунків лишається в налаштуваннях `local.mixbar.app`: їх видаляє `defaults delete local.mixbar.app`.
