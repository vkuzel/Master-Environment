#!/usr/bin/env python3

import random
import string
import tkinter as tk
from tkinter import Canvas
from typing import List, Tuple

CHARS = string.ascii_letters + string.digits
SIZE = 16
TRAIL = (12, 28)
DELAY_MS = 60


def color(age: int, life: int) -> str:
    if age == 0:
        return "#e0ffe0"
    fade = (1 - age / life) ** 1.5
    return f"#{int(40 * fade):02x}{int(255 * fade):02x}{int(70 * fade):02x}"


def reset(canvas: Canvas, drops: List[int], trails: List[int], chars: List[Tuple[int, int, int]]):
    canvas.delete("all")
    chars.clear()
    rows = canvas.winfo_height() // SIZE
    cols = canvas.winfo_width() // SIZE
    drops[:] = [random.randint(-rows, 0) for _ in range(cols)]
    trails[:] = [random.randint(*TRAIL) for _ in range(cols)]


def step(canvas: Canvas, drops: List[int], trails: List[int], chars: List[Tuple[int, int, int]], tick: int = 0):
    rows = canvas.winfo_height() // SIZE
    alive = []
    for item, born, life in chars:
        if tick - born >= life:
            canvas.delete(item)
        else:
            canvas.itemconfig(item, fill=color(tick - born, life))
            alive.append((item, born, life))
    chars[:] = alive
    for x, y in enumerate(drops):
        if 0 <= y < rows:
            item = canvas.create_text(x * SIZE, y * SIZE, text=random.choice(CHARS), anchor="nw",
                                      fill=color(0, trails[x]), font=("monospace", SIZE - 4))
            chars.append((item, tick, trails[x]))
        if y < rows:
            drops[x] = y + 1
        else:
            drops[x] = random.randint(-rows, 0)
            trails[x] = random.randint(*TRAIL)
    canvas.after(DELAY_MS, step, canvas, drops, trails, chars, tick + 1)


def main():
    root = tk.Tk()
    root.title("Matrix Rain")

    drops: List[int] = []
    trails: List[int] = []
    chars: List[Tuple[int, int, int]] = []
    canvas = tk.Canvas(root, bg="black", highlightthickness=0)
    canvas.pack(fill="both", expand=True)
    canvas.bind("<Configure>", lambda e: reset(e.widget, drops, trails, chars))

    root.bind('<Escape>', lambda e: root.quit())
    root.bind('q', lambda e: root.quit())

    step(canvas, drops, trails, chars)
    root.mainloop()


if __name__ == '__main__':
    main()
