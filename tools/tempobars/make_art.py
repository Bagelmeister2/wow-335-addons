"""Draws TempoBars' own textures. No game art is used.

    python tools/tempobars/make_art.py              writes TempoBars/Art/*.tga
    python tools/tempobars/make_art.py --png DIR    also writes tiles for tools/render.lua

Everything is gray, so the addon can tint it for each theme. Needs numpy and Pillow.
"""
import argparse
import struct
from pathlib import Path

import numpy as np
from PIL import Image

OUT = Path(__file__).resolve().parents[2] / "TempoBars/Art"
TILE, SMOOTH = 32, 8        # final tile size, and how much finer it is drawn first
# The frame, as parts of a tile. The addon insets the bar by 0.26 so its square corners stay under the metal.
RADIUS, THICK = 0.85, 0.28


def tga(path, image):
    """32-bit uncompressed, bottom row first: the kind the 3.3.5a client reads."""
    height, width = image.shape[:2]
    head = struct.pack("<BBBHHBHHHHBB", 0, 0, 2, 0, 0, 0, 0, 0, width, height, 32, 8)
    path.write_bytes(head + image[::-1, :, [2, 1, 0, 3]].astype(np.uint8).tobytes())


def shrink(gray, alpha):
    """Averages the fine drawing down, weighting color by how solid each point is."""
    h, w = gray.shape[0] // SMOOTH, gray.shape[1] // SMOOTH
    pool = lambda a: a.reshape(h, SMOOTH, w, SMOOTH).mean((1, 3))
    solid = pool(alpha)
    tone = np.where(solid > 0, pool(gray * alpha) / np.maximum(solid, 1e-6), 0)
    return np.dstack([np.clip(tone, 0, 1) * 255] * 3 + [np.clip(solid, 0, 1) * 255]).round()


def metal(depth, light):
    """Tone across the metal, from its outer edge (0) to its inner edge (1)."""
    ridge = np.exp(-((depth - 0.42) / 0.2) ** 2)
    tone = 0.34 + 0.62 * ridge * light + 0.14 * light
    tone = np.where(depth < 0.16, 0.05, tone)       # dark outline
    return np.where(depth > 0.86, 0.10, tone)


def border():
    n = TILE * SMOOTH
    y, x = (np.mgrid[0:n, 0:n] + 0.5) / n
    tiles = []
    # Left, right, top, bottom. The game stores the top like a left edge, and the bottom like a right one.
    for outer_left, light in ((True, 0.85), (False, 0.65), (True, 1.0), (False, 0.5)):
        depth = (x if outer_left else 1 - x) / THICK
        tiles.append((metal(depth, light), (depth <= 1).astype(float)))
    for right, bottom in ((False, False), (True, False), (False, True), (True, True)):
        u, v = 1 - x if right else x, 1 - y if bottom else y
        far = np.hypot(np.minimum(u - RADIUS, 0), np.minimum(v - RADIUS, 0))
        depth = (RADIUS - far) / THICK
        light = np.clip(0.75 - 0.25 * (y - 0.5) * (1 if not bottom else 1.4) + (0.12 if not bottom else -0.12), 0.45, 1)
        tone, alpha = metal(depth, light), ((depth >= 0) & (depth <= 1)).astype(float)
        # A small rivet on each corner
        c = RADIUS - (RADIUS - THICK / 2) / np.sqrt(2)
        r = np.hypot(u - c, v - c) / (THICK * 0.62)
        shine = np.exp(-(((x - (1 - c if right else c)) / THICK + 0.18) ** 2 + ((y - (1 - c if bottom else c)) / THICK + 0.2) ** 2) * 14)
        tone = np.where(r < 1, np.where(r > 0.8, 0.05, 0.5 + 0.5 * shine), tone)
        tiles.append((tone, np.maximum(alpha, (r < 1).astype(float))))
    return [shrink(t, a) for t, a in tiles]


def fill():
    """Glossy bar with drifting mist."""
    rng = np.random.default_rng(335)
    h, w = 32, 256
    mist = np.zeros((h, w))
    for step, weight in ((4, 0.5), (8, 0.3), (16, 0.2)):
        grid = rng.random((step // 2 + 2, step * 2))
        gy, gx = np.linspace(0, grid.shape[0] - 1.001, h), np.linspace(0, grid.shape[1], w, endpoint=False)
        y0, x0 = gy.astype(int), gx.astype(int)
        fy, fx = (gy - y0)[:, None], gx - x0
        fy, fx = fy * fy * (3 - 2 * fy), fx * fx * (3 - 2 * fx)
        x1 = (x0 + 1) % grid.shape[1]
        a, b = grid[y0][:, x0], grid[y0][:, x1]
        c, d = grid[y0 + 1][:, x0], grid[y0 + 1][:, x1]
        mist += weight * ((a * (1 - fx) + b * fx) * (1 - fy) + (c * (1 - fx) + d * fx) * fy)
    mist = (mist - mist.min()) / (mist.max() - mist.min())
    v = (np.arange(h)[:, None] + 0.5) / h
    gloss = 0.62 + 0.30 * np.exp(-((v - 0.26) / 0.16) ** 2) - 0.22 * np.clip((v - 0.55) / 0.45, 0, 1)
    tone = np.clip(gloss * (0.78 + 0.42 * mist), 0, 1)
    return np.dstack([tone * 255] * 3 + [np.full((h, w), 255.0)]).round()


def gem():
    n = TILE * SMOOTH
    y, x = (np.mgrid[0:n, 0:n] + 0.5) / n * 2 - 1
    d = np.abs(x) / 0.74 + np.abs(y) / 0.96
    facet = np.where(y < 0, np.where(x < 0, 1.0, 0.8), np.where(x < 0, 0.62, 0.42))
    table = np.abs(x) / 0.34 + np.abs(y) / 0.44 < 1
    tone = np.where(table, 0.86 - 0.18 * y, facet * 0.85)
    tone = np.where(d > 0.80, 0.06, tone)
    tone = np.maximum(tone, np.exp(-((x + 0.16) ** 2 + (y + 0.3) ** 2) * 40))
    return shrink(tone, (d < 1).astype(float))


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--png", type=Path)
    a = p.parse_args()
    OUT.mkdir(exist_ok=True)
    tiles, bar, jewel = border(), fill(), gem()
    tga(OUT / "Border.tga", np.hstack(tiles))
    tga(OUT / "Fill.tga", bar)
    tga(OUT / "Gem.tga", jewel)
    if a.png:
        a.png.mkdir(parents=True, exist_ok=True)
        save = lambda name, image: Image.fromarray(image.astype(np.uint8), "RGBA").save(a.png / f"{name}.png")
        # The way the game shows them: top and bottom are turned a quarter.
        for name, tile in zip(("L", "R", "T", "B", "TL", "TR", "BL", "BR"), tiles):
            save(name, tile.transpose(1, 0, 2) if name in "TB" else tile)
        save("Fill", bar)
        save("Gem", jewel)


if __name__ == "__main__":
    main()
