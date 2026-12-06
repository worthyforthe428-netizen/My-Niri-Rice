#!/usr/bin/env python3
"""Fullscreen pixel CachyOS splash shown once when niri starts."""
import sys
from pathlib import Path

import gi

gi.require_version("Gtk", "4.0")
gi.require_version("Gdk", "4.0")
from gi.repository import Gdk, GLib, Gtk  # noqa: E402

APP_ID = "cachy.splash"
LOGO = Path(__file__).with_name("logo.png")
SHOW_MS = 2200
FADE_STEP_MS = 16
FADE_DELTA = 0.05

CSS = b"""
window { background: #0b0d10; }
.tag { color: #00ccbb; font-family: monospace; font-weight: bold;
       font-size: 22px; letter-spacing: 6px; }
"""


def build(app: Gtk.Application) -> None:
    provider = Gtk.CssProvider()
    provider.load_from_data(CSS)
    Gtk.StyleContext.add_provider_for_display(
        Gdk.Display.get_default(), provider, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION
    )

    win = Gtk.ApplicationWindow(application=app, title="CachyOS")
    box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=28,
                  halign=Gtk.Align.CENTER, valign=Gtk.Align.CENTER)

    pic = Gtk.Picture.new_for_filename(str(LOGO))
    pic.set_can_shrink(False)
    pic.set_content_fit(Gtk.ContentFit.SCALE_DOWN)
    box.append(pic)

    label = Gtk.Label(label="CACHYOS")
    label.add_css_class("tag")
    box.append(label)
    win.set_child(box)

    # Any key or click dismisses it early.
    keys = Gtk.EventControllerKey()
    keys.connect("key-pressed", lambda *_: app.quit())
    win.add_controller(keys)
    click = Gtk.GestureClick()
    click.connect("pressed", lambda *_: app.quit())
    win.add_controller(click)

    def fade() -> bool:
        opacity = win.get_opacity() - FADE_DELTA
        if opacity <= 0:
            app.quit()
            return False
        win.set_opacity(opacity)
        return True

    GLib.timeout_add(SHOW_MS, lambda: GLib.timeout_add(FADE_STEP_MS, fade) and False)
    win.fullscreen()
    win.present()


def main() -> int:
    if not LOGO.exists():
        print(f"cachy-splash: missing {LOGO}", file=sys.stderr)
        return 1
    app = Gtk.Application(application_id=APP_ID)
    app.connect("activate", build)
    return app.run([])


if __name__ == "__main__":
    sys.exit(main())
