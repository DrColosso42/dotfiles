import re
import subprocess
import sys
import tkinter as tk

WIDTH, HEIGHT = 900, 170
COLORS = ("#d79921", "#282828")
TEXT_COLORS = ("#282828", "#d79921")
PULSE_MS = 600


def monitors():
    out = subprocess.run(["xrandr", "--listmonitors"], capture_output=True, text=True).stdout
    for w, h, x, y in re.findall(r"(\d+)/\d+x(\d+)/\d+\+(\d+)\+(\d+)", out):
        yield int(x), int(y), int(w), int(h)


def monitor_under_pointer(px, py):
    for x, y, w, h in monitors():
        if x <= px < x + w and y <= py < y + h:
            return x, y, w, h
    return 0, 0, WIDTH, HEIGHT


def focus_brave():
    subprocess.run(["i3-msg", '[class="Brave-browser"] focus'], capture_output=True)


caller = sys.argv[1] if len(sys.argv) > 1 else "Neko"
detail = sys.argv[2] if len(sys.argv) > 2 else "zove"

root = tk.Tk()
root.overrideredirect(True)
root.attributes("-topmost", True)



def place_on_pointer_monitor():
    mx, my, mw, mh = monitor_under_pointer(*root.winfo_pointerxy())
    root.geometry(f"{WIDTH}x{HEIGHT}+{mx + (mw - WIDTH) // 2}+{my + 60}")


place_on_pointer_monitor()

frame = tk.Frame(root, bg=COLORS[0])
frame.pack(fill="both", expand=True)
title = tk.Label(frame, text=f"POZIV: {caller}", font=("Ubuntu", 34, "bold"), bg=COLORS[0], fg=TEXT_COLORS[0])
title.pack(expand=True)
sub = tk.Label(frame, text=f"{detail}  ·  klikni da se javiš", font=("Ubuntu", 16), bg=COLORS[0], fg=TEXT_COLORS[0])
sub.pack(pady=(0, 18))

phase = 0


def pulse():
    global phase
    phase ^= 1
    for widget in (frame, title, sub):
        widget.configure(bg=COLORS[phase])
    for widget in (title, sub):
        widget.configure(fg=TEXT_COLORS[phase])
    place_on_pointer_monitor()
    root.after(PULSE_MS, pulse)


def answer(_event=None):
    focus_brave()
    root.destroy()


for widget in (root, frame, title, sub):
    widget.bind("<Button-1>", answer)

root.after(PULSE_MS, pulse)
root.mainloop()
