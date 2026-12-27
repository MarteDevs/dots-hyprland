#!/usr/bin/env python3
"""Pick the tidy widget layout that covers the least of the wallpaper's subject.

Widgets are never scattered: they form two aligned groups, and every combination of
places for those groups is scored against a map of how much is going on in the image.
Usage: arrange_widgets.py IMAGE SCREEN_W SCREEN_H name:w:h[:max_h]...
Prints {"name": {"x", "y", "color"}}, or {} if nothing fits.
"""
import os
os.environ["OPENCV_LOG_LEVEL"] = "SILENT"
import json
import sys
import cv2
import numpy as np

MAIN = ["clock", "weather", "resources", "pomodoro", "claude", "todo"]
SIDE = ["calendar", "media"]
EDGE, TOP, GAP = 24, 64, 12  # TOP leaves room for the bar
ROW_COST = 1.15  # a column looks tidier than a row of uneven cards
STEP = 4  # the map is this many times smaller than the screen


def load(path, sw, sh):
    img = cv2.imread(path, cv2.IMREAD_COLOR)
    if img is None:
        raise SystemExit(f"Cannot read {path}")
    h, w = img.shape[:2]
    scale = max(sw / w, sh / h) / STEP
    tw, th = sw // STEP, sh // STEP
    img = cv2.resize(img, (max(tw, round(w * scale)), max(th, round(h * scale))), interpolation=cv2.INTER_AREA)
    y, x = (img.shape[0] - th) // 2, (img.shape[1] - tw) // 2
    return img[y:y + th, x:x + tw]


def interest(img):
    """0..1 per pixel: fine detail, colours unlike the borders, and closeness to the centre."""
    h, w = img.shape[:2]
    lab = cv2.cvtColor(img, cv2.COLOR_BGR2LAB).astype(np.float32)
    edges = sum(cv2.magnitude(cv2.Sobel(c, cv2.CV_32F, 1, 0), cv2.Sobel(c, cv2.CV_32F, 0, 1)) for c in cv2.split(lab))
    edges = cv2.GaussianBlur(edges, (0, 0), w / 60)
    b = max(2, h // 12)
    border = np.concatenate([lab[:b].reshape(-1, 3), lab[:, :b].reshape(-1, 3), lab[:, -b:].reshape(-1, 3)])
    unlike = cv2.GaussianBlur(np.linalg.norm(lab - np.median(border, axis=0), axis=2), (0, 0), w / 60)
    yy, xx = np.mgrid[0:h, 0:w]
    centre = np.exp(-(((xx / w - .5) / .3) ** 2 + ((yy / h - .5) / .4) ** 2))
    return .55 * edges / (np.percentile(edges, 98) + 1e-6) + .25 * unlike / (np.percentile(unlike, 98) + 1e-6) + .2 * centre


def column(items, right, bottom, sw, sh):
    total = sum(i["max_h"] for i in items) + GAP * (len(items) - 1)
    y = sh - EDGE - total if bottom else TOP
    out = {}
    for i in items:
        out[i["name"]] = (sw - EDGE - i["w"] if right else EDGE, y, i["w"], i["h"], i["max_h"])
        y += i["max_h"] + GAP
    return out


def row(items, side, bottom, sw, sh):
    total = sum(i["w"] for i in items) + GAP * (len(items) - 1)
    x = {"left": EDGE, "center": (sw - total) // 2, "right": sw - EDGE - total}[side]
    out = {}
    for i in items if side != "right" else items[::-1]:  # first one goes to the corner
        out[i["name"]] = (x, sh - EDGE - i["max_h"] if bottom else TOP, i["w"], i["h"], i["max_h"])
        x += i["w"] + GAP
    return out


def fits(layout, sw, sh):
    r = list(layout.values())
    if any(x < EDGE or y < TOP or x + w > sw - EDGE or y + m > sh - EDGE for x, y, w, _, m in r):
        return False
    return not any(a[0] < b[0] + b[2] + GAP and b[0] < a[0] + a[2] + GAP and a[1] < b[1] + b[4] + GAP and b[1] < a[1] + a[4] + GAP
                   for n, a in enumerate(r) for b in r[n + 1:])


def cut(arr, box):
    x, y, w, h = (int(v) // STEP for v in box[:4])
    return arr[y:y + h + 1, x:x + w + 1]


def arrange(img, sw, sh, widgets):
    score = interest(img)
    main = [w for n in MAIN for w in widgets if w["name"] == n]
    side = [w for n in SIDE for w in widgets if w["name"] == n]
    # The main group stays at the top: To Do grows downwards, and the dock opens at the bottom
    mains = [column(main, r, False, sw, sh) for r in (True, False)] + [row(main, s, False, sw, sh) for s in ("right", "left", "center")] if main else [{}]
    sides = [f(side, r, b, sw, sh) for b in (True, False) for r in (False, True)
             for f in (column, lambda i, r, b, *s: row(i, "right" if r else "left", b, *s))] if side else [{}]
    best = None
    for m in mains:
        for s in sides:
            layout = {**m, **s}
            if not fits(layout, sw, sh):
                continue
            # The clock has no card behind it, so detail under it also hurts legibility
            cost = sum(cut(score, b).sum() * (1.5 if n == "clock" else 1) for n, b in layout.items())
            if main and m[main[-1]["name"]][1] == TOP:
                cost *= ROW_COST
            if best is None or cost < best[0]:
                best = (cost, layout)
    if not best:
        return {}
    out = {}
    for n, b in best[1].items():
        blue, green, red = np.median(cut(img, b).reshape(-1, 3), axis=0).astype(int)
        out[n] = {"x": b[0], "y": b[1], "color": f"#{red:02x}{green:02x}{blue:02x}"}
    return out


def parse(spec):
    name, w, h, *m = spec.split(":")
    w, h = round(float(w)), round(float(h))
    return {"name": name, "w": w, "h": h, "max_h": max(h, round(float(m[0]))) if m else h}


if __name__ == "__main__":
    sw, sh = int(sys.argv[2]), int(sys.argv[3])
    print(json.dumps(arrange(load(sys.argv[1], sw, sh), sw, sh, [parse(s) for s in sys.argv[4:]])))
