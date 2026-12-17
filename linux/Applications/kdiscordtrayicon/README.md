# KDiscordTrayIcon

Keeps the Discord tray icon readable on KDE Plasma 6.

Discord's tray icon is white, so it's hard to see on light panels. This runs in the background and watches the color scheme:

- **Light scheme:** replaces Discord's tray icons with dark versions.
- **Dark scheme:** puts the original icons back.

Colored parts (like the red unread dot) are kept as they are.

## How it works

Discord loads its Linux tray icons from:

```
~/.config/discord/app-<version>/modules/discord_desktop_core-1/discord_desktop_core/app/images/systemtray/linux/
```

The Linux icons are tiny and look blurry, so the dark versions are made from Discord's larger Windows icons (`../win32/*@5x.png`).
The originals are saved once in a `linux-original` folder next to them.

Also checks the Flatpak location (`~/.var/app/com.discordapp.Discord/`).

## Limits

- **Restart Discord** after the scheme changes. Closing the window isn't enough, quit it from the tray menu or run `pkill -f discord`.
- When Discord updates, it gets a new `app-<version>` folder with white icons. They are replaced on the next scheme change or when the service restarts.

## Requirements

- KDE Plasma 6
- [`uv`](https://docs.astral.sh/uv/)
- `dbus-fast`, `pillow` (installed automatically by uv)

## Install

```bash
uv tool install .
mkdir -p ~/.config/systemd/user
cp kdiscordtrayicon.service ~/.config/systemd/user/
systemctl --user enable --now kdiscordtrayicon.service
```

## Uninstall

Switch to a dark scheme first, so the original icons are back. Then:

```bash
systemctl --user disable --now kdiscordtrayicon.service
rm ~/.config/systemd/user/kdiscordtrayicon.service
uv tool uninstall kdiscordtrayicon
```

## Logs

```bash
journalctl --user -u kdiscordtrayicon -f
```
