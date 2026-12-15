#!/usr/bin/env python3
"""RandR wallpaper watcher.

Sluša RRScreenChangeNotify na root prozoru i re-restore-uje nitrogen pozadinu
posle SVAKE promene ekrana (mode, rotacija, dodavanje/uklanjanje monitora),
nezavisno od autorandr profila. Trči unutar X sesije pa uvek ima DISPLAY/XAUTHORITY.
"""
import subprocess
import sys
import time

from Xlib import display
from Xlib.ext import randr

SETTLE_SEC = 0.4      # koliko čekati da se mod slegne pre crtanja
DEBOUNCE_SEC = 0.3    # prozor tišine za grupisanje rafala evenata


def restore():
    time.sleep(SETTLE_SEC)
    subprocess.run(
        ["nitrogen", "--restore"],
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    print("wallpaper restored", flush=True)


def main():
    d = display.Display()
    if not d.has_extension("RANDR"):
        sys.exit("RANDR ekstenzija nedostupna")
    root = d.screen().root
    root.xrandr_select_input(
        randr.RRScreenChangeNotifyMask
        | randr.RRCrtcChangeNotifyMask
        | randr.RROutputChangeNotifyMask
    )

    restore()  # inicijalno (pokriva i slučaj kad nitrogen.service krene prerano)
    print("watcher aktivan", flush=True)

    while True:
        d.next_event()  # blokira do prve promene
        # debounce: gutaj rafale dok ne prođe prozor tišine
        while True:
            time.sleep(DEBOUNCE_SEC)
            drained = False
            while d.pending_events():
                d.next_event()
                drained = True
            if not drained:
                break
        restore()


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        pass
    except Exception as exc:  # X restart/disconnect -> izađi, systemd restartuje
        sys.exit(f"watcher greška: {exc}")
