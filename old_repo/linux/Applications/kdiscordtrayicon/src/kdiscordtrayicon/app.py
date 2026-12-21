"""Keep the Discord tray icon readable on light and dark KDE Plasma color schemes.

Discord loads its Linux tray icons from .../app/images/systemtray/linux/*.png.
On a light scheme we replace them with dark versions, made from the sharper
Windows icons (win32/*@5x.png). On a dark scheme we put the originals back.
The originals are saved once in a "linux-original" folder next to them.
"""

import asyncio
import glob
import os
import shutil

from dbus_fast.aio import MessageBus
from PIL import Image

PORTAL_NAME = "org.freedesktop.portal.Desktop"
PORTAL_PATH = "/org/freedesktop/portal/desktop"
LIGHT_SCHEME = 2  # org.freedesktop.appearance color-scheme: 0 none, 1 dark, 2 light
DARK_ICON_LEVEL = 35  # white becomes this dark gray instead of pure black

TRAY_DIR_PATTERNS = [
    "~/.config/discord*/**/app/images/systemtray/linux",
    "~/.var/app/com.discordapp.*/config/discord*/**/app/images/systemtray/linux",
]


def save_dark_icon(source_path, target_path):
    image = Image.open(source_path).convert("RGBA")
    pixels = image.load()
    for x in range(image.width):
        for y in range(image.height):
            red, green, blue, alpha = pixels[x, y]
            is_gray = max(red, green, blue) - min(red, green, blue) < 40
            if is_gray:  # invert grays (white -> dark), keep colored badges like the unread dot
                pixels[x, y] = tuple(255 - round(channel * (255 - DARK_ICON_LEVEL) / 255) for channel in (red, green, blue)) + (alpha,)
    image.save(target_path)


def update_tray_dir(linux_dir, use_dark_icons):
    original_dir = linux_dir + "-original"
    if not os.path.isdir(original_dir):
        shutil.copytree(linux_dir, original_dir)

    for original_path in glob.glob(os.path.join(original_dir, "*.png")):
        icon_name = os.path.basename(original_path)
        target_path = os.path.join(linux_dir, icon_name)
        if use_dark_icons:
            sharp_path = os.path.join(os.path.dirname(linux_dir), "win32", icon_name.replace(".png", "@5x.png"))
            save_dark_icon(sharp_path if os.path.exists(sharp_path) else original_path, target_path)
        else:
            shutil.copy(original_path, target_path)

    print(f"Set {'dark' if use_dark_icons else 'original'} tray icons in {linux_dir} (restart Discord to see it)")


def apply_scheme(color_scheme):
    use_dark_icons = color_scheme == LIGHT_SCHEME
    for pattern in TRAY_DIR_PATTERNS:
        for linux_dir in glob.glob(os.path.expanduser(pattern), recursive=True):
            try:
                update_tray_dir(linux_dir, use_dark_icons)
            except Exception as error:
                print(f"Could not update {linux_dir}: {error}")


async def main():
    bus = await MessageBus().connect()
    introspection = await bus.introspect(PORTAL_NAME, PORTAL_PATH)
    portal = bus.get_proxy_object(PORTAL_NAME, PORTAL_PATH, introspection)
    settings = portal.get_interface("org.freedesktop.portal.Settings")

    current_scheme = await settings.call_read_one("org.freedesktop.appearance", "color-scheme")
    apply_scheme(current_scheme.value)

    def on_setting_changed(namespace, key, value):
        if namespace == "org.freedesktop.appearance" and key == "color-scheme":
            apply_scheme(value.value)

    settings.on_setting_changed(on_setting_changed)
    await asyncio.Event().wait()


def cli():
    asyncio.run(main())


if __name__ == "__main__":
    cli()
