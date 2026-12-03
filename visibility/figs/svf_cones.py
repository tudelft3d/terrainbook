#!/usr/bin/env python3
"""The horizon cone of the sky-view factor: if the horizon has the same
elevation angle gamma in every direction, the sky hidden from v is the part
of the hemisphere below a cone with apex v. Three cases (15, 30, 60 deg),
labelled with the hidden share of the hemisphere (sin gamma, geometric SVF)
and of the diffuse radiation on a horizontal surface (sin^2 gamma).

Writes svf_cones.pdf next to this script.
"""
from math import cos, radians, sin
from pathlib import Path

import matplotlib.pyplot as plt
import numpy as np

HERE = Path(__file__).parent
K = 0.28  # vertical squash of horizontal circles (oblique view)
GREY, BLUE, RED = "0.55", "#3a78b5", "#c0392b"


def dome(ax, g):
    t = np.linspace(0, np.pi, 200)
    tt = np.linspace(0, 2 * np.pi, 200)
    r, h = cos(radians(g)), sin(radians(g))
    # hidden part of the sky: the band of the dome between the horizon and
    # the ring at elevation g (front view)
    lx = np.linspace(np.pi, np.pi - radians(g), 60)
    ring = np.linspace(np.pi, 0, 100)
    rx = np.linspace(radians(g), 0, 60)
    base = np.linspace(0, np.pi, 100)
    px = np.concatenate([np.cos(lx), r * np.cos(ring), np.cos(rx), np.cos(base)])
    py = np.concatenate([np.sin(lx), h - K * r * np.sin(ring), np.sin(rx), -K * np.sin(base)])
    ax.fill(px, py, color=GREY, alpha=0.35, lw=0)
    ax.fill(np.cos(np.linspace(0, 2 * np.pi, 200)), K * np.sin(np.linspace(0, 2 * np.pi, 200)),
            facecolor="white", edgecolor="0.6", hatch="....", lw=0)
    # dome outline and base
    ax.plot(np.cos(t), np.sin(t), color="black", lw=0.9)
    ax.plot(np.cos(tt), K * np.sin(tt), color="black", lw=0.6)
    # ring at elevation g (front solid, back dashed)
    ax.plot(r * np.cos(t), h - K * r * np.sin(t), color=RED, lw=1.2)
    ax.plot(r * np.cos(t), h + K * r * np.sin(t), color=RED, lw=0.8, ls="--")
    # cone from v to the ring
    for sgn in (-1, 1):
        ax.plot([0, sgn * r], [0, h], color=RED, lw=1.0)
    ax.plot(0, 0, "o", color="black", ms=3)
    ax.text(0.05, -0.12, "$v$", fontsize=8)
    # angle arc
    aa = np.linspace(0, radians(g), 30)
    ax.plot(0.3 * np.cos(aa), 0.3 * np.sin(aa), color=RED, lw=0.8)
    ax.text(0.5, -0.45, f"$\\gamma$ = {g}°", fontsize=7, color=RED)
    ax.text(0, 1.12, f"hidden: {sin(radians(g)) * 100:.0f}% of the sky\n"
                     f"{sin(radians(g)) ** 2 * 100:.0f}% of the radiation",
            ha="center", va="bottom", fontsize=7)
    ax.set_xlim(-1.15, 1.15)
    ax.set_ylim(-0.55, 1.55)
    ax.set_aspect("equal")
    ax.axis("off")


def main():
    fig, axes = plt.subplots(1, 3, figsize=(6.0, 2.1))
    plt.rcParams["hatch.color"] = "0.8"
    for ax, g in zip(axes, (15, 30, 60)):
        dome(ax, g)
    fig.tight_layout(w_pad=0.5)
    fig.savefig(HERE / "svf_cones.pdf")


if __name__ == "__main__":
    main()
