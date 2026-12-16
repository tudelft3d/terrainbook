#!/usr/bin/env python3
"""Hillshade vs sky-view factor on dem_01.tif: 2 flat locations, A (open,
eg a plateau) and B (enclosed, eg a valley floor), get the same hillshade
value (flat cells always get sin(altitude)), but very different SVF values.

Reuses hillshade() from colour_dem.py and svf() from svf_dem.py.
Writes hillshade_vs_svf.pdf next to this script.
"""
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import rasterio

from colour_dem import hillshade, SRC, SUN_AZIMUTH, SUN_ALTITUDE
from svf_dem import svf, NDIR, RADIUS

HERE = Path(__file__).resolve().parent
MARGIN = 40          # cells ignored along the border (rays leave the DEM)
FLAT_DEG = 1.0       # a cell is "flat" below this gradient [deg]


def gradient_deg(dem: np.ndarray, cellsize: float) -> np.ndarray:
    gy, gx = np.gradient(dem, cellsize)
    return np.degrees(np.arctan(np.hypot(gx, gy)))


def main() -> None:
    with rasterio.open(SRC) as src:
        dem = src.read(1).astype("float64")
        cellsize = abs(src.transform.a)
    shade = hillshade(dem, cellsize, cellsize, SUN_AZIMUTH, SUN_ALTITUDE)
    sky = svf(dem, cellsize)
    flat = gradient_deg(dem, cellsize) < FLAT_DEG
    inner = np.zeros_like(flat)
    inner[MARGIN:-MARGIN, MARGIN:-MARGIN] = True
    cand = flat & inner
    s = np.where(cand, sky, np.nan)
    a = np.unravel_index(np.nanargmax(s), s.shape)
    b = np.unravel_index(np.nanargmin(s), s.shape)

    fig, axes = plt.subplots(1, 2, figsize=(8, 3.9))
    for ax, img, title, fmt in [
            (axes[0], shade, "(a) hillshade (light from NW, 45°)", lambda v: f"{v * 255:.0f}"),
            (axes[1], sky, f"(b) sky-view factor (n = {NDIR}, R = {RADIUS / 1000:.0f} km)",
             lambda v: f"{v:.2f}")]:
        ax.imshow(img, cmap="gray", vmin=0 if img is shade else np.percentile(sky, 2),
                  vmax=1 if img is shade else np.percentile(sky, 98))
        for lab, (r, c) in (("A", a), ("B", b)):
            ax.plot(c, r, "o", ms=9, mfc="none", mec="#d62728", mew=2)
            ax.annotate(f"{lab}: {fmt(img[r, c])}", (c, r), xytext=(10, 8),
                        textcoords="offset points", color="#d62728", fontsize=9,
                        fontweight="bold",
                        bbox=dict(boxstyle="round,pad=0.2", fc="white", ec="none", alpha=0.85))
        ax.set_title(title, fontsize=9, loc="left")
        ax.set_axis_off()
    fig.tight_layout()
    fig.savefig(HERE / "hillshade_vs_svf.pdf")
    print("A", a, shade[a] * 255, sky[a], "B", b, shade[b] * 255, sky[b])


if __name__ == "__main__":
    main()
