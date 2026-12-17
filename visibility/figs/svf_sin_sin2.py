#!/usr/bin/env python3
"""Geometric vs radiation-weighted sky-view factor, per band of elevation.

The sky hemisphere is cut into 10-degree bands of elevation e. For each band:
- its share of the hemisphere (solid angle), proportional to cos(e) de:
  integrated from 0 to gamma this gives sin(gamma), the geometric SVF;
- its share of the diffuse radiation received by a horizontal surface,
  proportional to cos(e) sin(e) de (cosine law): integrated from 0 to gamma
  this gives sin^2(gamma).
Bands below the horizon angle gamma (here 30 deg) are obstructed.

Writes svf_sin_sin2.pdf next to this script.
"""
from math import radians, sin
from pathlib import Path

import matplotlib.pyplot as plt

HERE = Path(__file__).parent
GAMMA = 30
BLUE, ORANGE = "#3a78b5", "#d98b1f"


def main():
    lo = list(range(0, 90, 10))
    area = [sin(radians(e + 10)) - sin(radians(e)) for e in lo]
    rad = [sin(radians(e + 10)) ** 2 - sin(radians(e)) ** 2 for e in lo]
    labels = [f"{e}–{e + 10}°" for e in lo]
    fig, axes = plt.subplots(1, 2, figsize=(8, 3.4), sharey=True)
    for ax, vals, col, title, tot in [
        (axes[0], area, BLUE, "(a) share of the hemisphere", sin(radians(GAMMA))),
        (axes[1], rad, ORANGE, "(b) share of the diffuse radiation\non a horizontal surface",
         sin(radians(GAMMA)) ** 2)]:
        for i, v in enumerate(vals):
            blocked = lo[i] + 10 <= GAMMA
            ax.barh(i, v * 100, color="0.8" if blocked else col,
                    hatch="///" if blocked else None, edgecolor="0.5" if blocked else col)
        ax.set_title(title, fontsize=9, loc="left")
        ax.set_xlabel("% of the total", fontsize=8)
        ax.text(0.97, 0.93, f"hidden by a horizon at {GAMMA}°: {tot * 100:.0f}%",
                transform=ax.transAxes, ha="right", fontsize=8)
        ax.tick_params(labelsize=8)
        for s in ("top", "right"):
            ax.spines[s].set_visible(False)
    axes[0].set_yticks(range(len(lo)), labels)
    axes[0].set_ylabel("elevation band above the horizon", fontsize=8)
    fig.tight_layout()
    fig.savefig(HERE / "svf_sin_sin2.pdf")


if __name__ == "__main__":
    main()
