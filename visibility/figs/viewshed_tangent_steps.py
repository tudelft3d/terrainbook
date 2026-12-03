#!/usr/bin/env python3
"""Step-by-step tangent algorithm for the viewshed along one ray (complements
fig:viewshed c). Walking from v, each cell is compared with the current
tangent t_cur: if it rises above it, the cell is visible and t_cur is raised
to pass through it; otherwise the cell is invisible and t_cur is unchanged.

Writes viewshed_tangent_steps.pdf next to this script.
"""
from pathlib import Path

import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle

HERE = Path(__file__).parent
EYE = 3.0  # elevation of the viewpoint v (eye)
Z = [2.6, 2.0, 3.6, 4.4, 3.4, 2.6, 3.8, 5.2, 6.4, 5.0, 4.2, 8.2]  # cell elevations
D = list(range(1, len(Z) + 1))  # distance from v (cell centres)
GREEN, GREY = "#3B7A2A", "#9a9a9a"


def walk():
    """Return, after each cell, (visible flags, tangent slope history)."""
    t = float("-inf")
    vis, tans = [], []
    for d, z in zip(D, Z):
        s = (z - EYE) / d
        if s >= t:
            vis.append(True)
            t = s
        else:
            vis.append(False)
        tans.append(t)
    return vis, tans


def panel(ax, k, vis, tans, title):
    """Draw the state after cell k (0-based); k = -1 means before the walk."""
    ax.plot([0] + D, [EYE] + Z, ":", color="0.35", lw=0.8)
    for i, (d, z) in enumerate(zip(D, Z)):
        ax.plot([d, d], [0, z], color="0.2", lw=0.8)
        if i <= k:
            ax.add_patch(Rectangle((d - 0.5, -0.9), 1, 0.6,
                                   facecolor="white" if vis[i] else GREY,
                                   edgecolor="0.3", lw=0.5))
        if i == k:
            ax.plot(d, z, "o", ms=5, mfc="none", mec="black", mew=1.2)
    ax.plot(0, EYE, "o", color="black", ms=4)
    ax.text(-0.3, EYE, "$v$", ha="right", va="center", fontsize=9)
    if k < 0:
        ax.annotate("", xy=(0, EYE - 2.2), xytext=(0, EYE),
                    arrowprops=dict(arrowstyle="-|>", color=GREEN, lw=1.4))
        ax.text(0.3, EYE - 1.6, "$t_{cur}$", color=GREEN,
                fontsize=8, va="center")
    else:
        t = tans[k]
        x1 = len(Z) + 0.6
        ax.plot([0, x1], [EYE, EYE + t * x1], color=GREEN, lw=1.4)
        if k > 0 and tans[k - 1] != t:  # show previous tangent faintly
            tp = tans[k - 1]
            ax.plot([0, x1], [EYE, EYE + tp * x1], color=GREEN, lw=0.8,
                    alpha=0.35, ls="--")
    ax.set_title(title, fontsize=9, loc="left")
    ax.set_xlim(-1.2, len(Z) + 0.8)
    ax.set_ylim(-1.1, 9.5)
    ax.axis("off")


def main():
    vis, tans = walk()
    steps = [(0, "(a) cell 1 rises above $t_{cur}$:\nvisible, $t_{cur}$ is raised"),
             (1, "(b) cell 2 is below $t_{cur}$:\ninvisible, $t_{cur}$ is kept"),
             (len(Z) - 1, "(c) end of the ray: far cells (9, 12)\ncan be visible behind invisible ones")]
    fig, axes = plt.subplots(1, 3, figsize=(9, 2.6))
    for ax, (k, title) in zip(axes.flat, steps):
        panel(ax, k, vis, tans, title)
    fig.tight_layout(w_pad=0.5, h_pad=1.0)
    fig.savefig(HERE / "viewshed_tangent_steps.pdf")
    print("visible:", vis)


if __name__ == "__main__":
    main()
