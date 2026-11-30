#!/usr/bin/env python3
"""Active Geometry Phase Diagram — the Fundamental Sandwich (2*rho < beta <= C_A <= c * h_pack).

Generates a publication-grade two-panel phase diagram:
  Panel A: The (rho, beta) phase plane partitioning all historical media into three exact regimes
           (Stochastic Amnesia, Active Geometry Corridor, Geometric Crowding) with realized
           efficiency band eta*C_A and canonical operating points from Paper II / BRF2026 / Paper III.
  Panel B: The Curvature–Forgetting Phase Boundary sqrt(kappa) > 2*rho / (c * (n - 1)), showing
           the minimum hyperbolic curvature needed to outrun overwriting at n = 2, 4, 8 and why
           flat space (kappa = 0) lies permanently inside the unaddressable region.

Usage:
    python3 figures/phase_diagram.py [output_dir]
Writes phase_diagram.{svg,pdf,png} (300 dpi).
"""
from __future__ import annotations

import os
import sys
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyArrowPatch, FancyBboxPatch

OUT = sys.argv[1] if len(sys.argv) > 1 else "figures"
os.makedirs(OUT, exist_ok=True)

plt.rcParams.update({
    "font.family": ["Helvetica Neue", "Helvetica", "Arial", "DejaVu Sans"],
    "mathtext.fontset": "stix",
    "pdf.fonttype": 42,
    "svg.fonttype": "path",
})

PAPER = "#faf7f0"
CARD = "#f1ede4"
WHITE = "#ffffff"
INK = "#1c2128"
MUTE = "#5c6570"
LINE = "#cfc9bc"
TEAL = "#0b6e68"
TEAL_BG = "#d9ede9"
RUST = "#b5452a"
RUST_BG = "#f4ded7"
AMBER = "#b88214"
AMBER_BG = "#f6ebd2"
SLATE_BG = "#ece8e0"

fig = plt.figure(figsize=(12.8, 6.2), dpi=300)
fig.patch.set_facecolor(PAPER)

# Header
fig.text(
    0.032, 0.935,
    "The Phase Diagram of Active Geometry",
    size=20, family="Georgia", weight="bold", color=INK, ha="left", va="center",
)
fig.text(
    0.032, 0.880,
    "Every branching medium is squeezed between stochastic forgetting (Wall 2) and geometric packing (Wall 1).",
    size=9.8, color=MUTE, ha="left", va="center",
)
fig.text(
    0.968, 0.922,
    r"$2\rho \;<\; \beta \;\leq\; C_{\mathcal{A}}(M,c) \;\leq\; c\,h_{\mathrm{pack}}(M)$",
    size=13.2, color=INK, ha="right", va="center",
    bbox=dict(boxstyle="round,pad=0.50,rounding_size=0.35", fc=WHITE, ec=LINE, lw=0.9),
)
fig.text(
    0.968, 0.866,
    "The Addressability Corridor  ·  Lean 4 verified (RateTail.lean, Window.lean, CoarseConverse.lean)",
    size=7.3, color=MUTE, ha="right", va="center",
)

# ======================================================================================
# PANEL A: The (rho, beta) Phase Plane
# ======================================================================================
axA = fig.add_axes([0.072, 0.145, 0.445, 0.655])
axA.set_facecolor(WHITE)
for sp in ("top", "right"):
    axA.spines[sp].set_visible(False)
for sp in ("left", "bottom"):
    axA.spines[sp].set_color("#9aa3ad")

rho_max = 0.72
beta_max = 1.45
C_cap = 1.00       # Normalized host relational capacity C_A(M, c) = 1.0
eta_real = 0.56    # Illustrative realized efficiency ceiling eta * C_A

r_grid = np.linspace(0.0, rho_max, 400)
ks_line = 2.0 * r_grid

# Phase III: Geometric Crowding (beta > C_cap)
axA.fill_between(r_grid, C_cap, beta_max, color=RUST_BG, alpha=0.82, zorder=1)
# Phase I: Stochastic Amnesia (beta <= 2*rho)
axA.fill_between(r_grid, 0.0, np.minimum(ks_line, beta_max), color=SLATE_BG, alpha=0.92, zorder=1)
# Phase II: Active Geometry Corridor (2*rho < beta <= C_cap)
r_cor = r_grid[ks_line <= C_cap]
axA.fill_between(r_cor, 2.0 * r_cor, C_cap, color=TEAL_BG, alpha=0.88, zorder=2)
# Realized engineering band (2*rho < beta <= eta * C_cap)
r_real = r_grid[ks_line <= eta_real]
axA.fill_between(r_real, 2.0 * r_real, eta_real, color="#b6dfd7", alpha=0.65, zorder=2)

# Boundary lines
axA.plot(r_grid, ks_line, color=INK, lw=2.0, zorder=4)
axA.axhline(C_cap, color=RUST, lw=2.0, zorder=4)
axA.plot([0, eta_real / 2.0], [eta_real, eta_real], color=TEAL, lw=1.35, ls=(0, (4, 3)), zorder=4)

# Triple / critical closure point (rho = C/2, beta = C)
axA.plot(C_cap / 2.0, C_cap, "o", ms=7.0, mfc=PAPER, mec=INK, mew=1.8, zorder=6)
axA.annotate(
    r"Corridor closes: $\rho_{\max} = C_{\mathcal{A}}/2$",
    xy=(C_cap / 2.0, C_cap), xytext=(0.590, 0.905),
    fontsize=7.6, color=INK, fontweight="bold", ha="center",
    bbox=dict(boxstyle="round,pad=0.22", fc=WHITE, ec=LINE, lw=0.6, alpha=0.94),
    arrowprops=dict(arrowstyle="->", color=INK, lw=0.9, connectionstyle="arc3,rad=0.12"),
    zorder=7,
)

# Phase labels
axA.text(0.025, 1.33, "PHASE III · GEOMETRIC CROWDING", fontsize=8.4, fontweight="bold", color=RUST, ha="left")
axA.text(0.025, 1.255, r"$\beta > C_{\mathcal{A}}(M,c)$: deterministic packing collisions fold deep cousins together",
         fontsize=7.2, color="#7d3421", ha="left")

axA.text(0.025, 0.915, "PHASE II · ACTIVE GEOMETRY CORRIDOR", fontsize=8.3, fontweight="bold", color=TEAL, ha="left")
axA.text(0.025, 0.855, r"$2\rho < \beta \leq C_{\mathcal{A}}$: identity & genealogy coexist",
         fontsize=7.1, color="#0a544f", ha="left")
axA.text(0.018, eta_real + 0.020, r"realized ceiling $\eta\,C_{\mathcal{A}}$ (5-factor audit)",
         fontsize=6.9, color=TEAL, ha="left", style="italic")

axA.text(0.695, 0.255, "PHASE I · STOCHASTIC AMNESIA", fontsize=8.3, fontweight="bold", color="#4f5760", ha="right")
axA.text(0.695, 0.165, "Markov mixing erases deep ancestry\n" + r"($\beta \leq 2\rho$; Eigen master may survive at $L < L^*$)",
         fontsize=7.0, color=MUTE, ha="right", linespacing=1.25)

# Wall annotations
axA.text(0.02, C_cap + 0.025, r"Wall 1: Packing ceiling $\beta = C_{\mathcal{A}} \leq c\,h_{\mathrm{pack}}$",
         fontsize=7.4, color=RUST, fontweight="bold", ha="left")
axA.text(0.388, 0.675, r"Wall 2: Kesten–Stigum $\beta = 2\rho$", fontsize=7.5, color=INK,
         fontweight="bold", rotation=45, ha="center", va="center")

# Representative operating points (conceptual coordinates inside normalized phase plane)
pts = [
    (0.085, 0.24, TEAL, "Natural genomes / mitogenomes\n" + r"($\eta\approx 0.01$; timing binds, PREREG20/23b)", (0.145, 0.155), "left"),
    (0.115, 0.42, AMBER, "Engineered recorders\n" + r"(intMEMOIR $\eta\approx 1/5$, PREREG25)", (0.025, 0.465), "left"),
    (0.295, 0.79, RUST, "Compact neural manifolds\n(Paper III: both walls press)", (0.025, 0.725), "left"),
]
for px, py, col, lab, (tx, ty), ha in pts:
    axA.plot(px, py, "o", ms=6.2, mfc=col, mec=WHITE, mew=1.1, zorder=6)
    axA.annotate(
        lab, xy=(px, py), xytext=(tx, ty), fontsize=6.8, color=INK, ha=ha, va="center",
        linespacing=1.18,
        bbox=dict(boxstyle="round,pad=0.22", fc=WHITE, ec=LINE, lw=0.6, alpha=0.93),
        arrowprops=dict(arrowstyle="-", color=MUTE, lw=0.75),
        zorder=7,
    )

# Purifying selection crossing arrow (PREREG27 Q2)
axA.annotate(
    "", xy=(0.315, 0.39), xytext=(0.175, 0.44),
    arrowprops=dict(arrowstyle="-|>", color=RUST, lw=1.4, ls=(0, (3, 2))), zorder=6,
)
axA.text(0.328, 0.385, "Purifying selection (low $\\mu$)\n11.6× compression (PREREG27)",
         fontsize=6.7, color=RUST, ha="left", va="center", linespacing=1.15)

# Flat-space baseline callout at beta = 0
axA.plot([0.0, rho_max], [0.008, 0.008], color=RUST, lw=3.0, alpha=0.85, zorder=5)
axA.text(0.695, 0.036, r"Flat Euclidean hosts ($C_{\mathrm{rel}} = 0$): corridor empty for all $\rho \geq 0$",
         fontsize=6.8, color=RUST, fontweight="bold", ha="right")

axA.set_xlim(0, rho_max)
axA.set_ylim(0, beta_max)
axA.set_xlabel(r"Overwriting / forgetting rate $\rho$  (normalized by $C_{\mathcal{A}}$)", fontsize=8.8, color=INK, labelpad=6)
axA.set_ylabel(r"Branching / retained-history rate $\beta$  (normalized by $C_{\mathcal{A}}$)", fontsize=8.8, color=INK, labelpad=6)
axA.set_title("A · Operating Regimes on the $(\\rho, \\beta)$ Phase Plane", fontsize=10.5, fontweight="bold", color=INK, loc="left", pad=10)
axA.tick_params(labelsize=7.8, colors=MUTE)

# ======================================================================================
# PANEL B: The Curvature–Forgetting Phase Boundary sqrt(kappa) > 2*rho / (c*(n-1))
# ======================================================================================
axB = fig.add_axes([0.585, 0.145, 0.382, 0.655])
axB.set_facecolor(WHITE)
for sp in ("top", "right"):
    axB.spines[sp].set_visible(False)
for sp in ("left", "bottom"):
    axB.spines[sp].set_color("#9aa3ad")

rho_b = np.linspace(0.0, 1.0, 300)
c_rate = 1.0
k_n2 = 2.0 * rho_b / (c_rate * (2 - 1))   # n = 2: slope 2.0
k_n4 = 2.0 * rho_b / (c_rate * (4 - 1))   # n = 4: slope 2/3
k_n8 = 2.0 * rho_b / (c_rate * (8 - 1))   # n = 8: slope 2/7

ymax_b = 2.15
axB.fill_between(rho_b, 0.0, np.minimum(k_n2, ymax_b), color=RUST_BG, alpha=0.55, zorder=1)
axB.fill_between(rho_b, np.minimum(k_n2, ymax_b), ymax_b, color=TEAL_BG, alpha=0.72, zorder=1)
axB.fill_between(rho_b, k_n8, np.minimum(k_n2, ymax_b), color=AMBER_BG, alpha=0.55, zorder=1)

axB.plot(rho_b, k_n2, color=RUST, lw=2.1, label=r"$n = 2$ (2-D hyperbolic chart, 93% BRF branching)")
axB.plot(rho_b, k_n4, color=AMBER, lw=1.8, ls="--", label=r"$n = 4$ (intermediate hyperbolic chart)")
axB.plot(rho_b, k_n8, color=TEAL, lw=2.1, label=r"$n = 8$ (8-D hyperbolic chart, 98% BRF branching)")

# Highlight Euclidean x-axis (kappa = 0)
axB.plot([0.0, 1.0], [0.012, 0.012], color=INK, lw=2.8, zorder=5)
axB.text(0.97, 0.042, r"Euclidean ($\kappa=0$): unaddressable for all $\rho > 0$",
         fontsize=6.9, fontweight="bold", color=INK, ha="right")

axB.text(0.04, 1.92, "ADDRESSABLE REGION", fontsize=8.4, fontweight="bold", color=TEAL, ha="left")
axB.text(0.04, 1.78, r"$\sqrt{\kappa} > \frac{2\rho}{c(n-1)}$" + "\nCorridor open; finite-$L$ depth\nset by rate-tail law $t^*(L)$",
         fontsize=7.4, color="#0a544f", ha="left", va="top", linespacing=1.28)

axB.text(0.96, 1.04, "UNADDRESSABLE\nFOR $n=2$", fontsize=7.6, fontweight="bold", color=RUST, ha="right", va="center")
axB.text(0.96, 0.44, "Open in $n=8$ chart\n(higher dim lowers slope)", fontsize=6.9, color="#7d580a", ha="right", va="center")
axB.text(0.96, 0.16, "Refusal mandatory ($n \\leq 8$)\n(conformal gate halts)", fontsize=6.8, color=RUST, ha="right", va="center", style="italic")

axB.set_xlim(0.0, 1.0)
axB.set_ylim(0.0, ymax_b)
axB.set_xlabel(r"Overwriting / forgetting rate $\rho$  (at unit conversion rate $c = 1$)", fontsize=8.8, color=INK, labelpad=6)
axB.set_ylabel(r"Minimum host curvature scale $\sqrt{\kappa}$", fontsize=8.8, color=INK, labelpad=6)
axB.set_title(r"B · Curvature–Forgetting Floor $\sqrt{\kappa} > 2\rho / (c(n-1))$", fontsize=10.5, fontweight="bold", color=INK, loc="left", pad=10)
axB.legend(loc="upper left", bbox_to_anchor=(0.01, 0.67), frameon=True, facecolor=WHITE, edgecolor=LINE, fontsize=6.9)
axB.tick_params(labelsize=7.8, colors=MUTE)

# Footer
fig.text(
    0.032, 0.025,
    "Rohit Fenn & Amit Fenn, Sentry Bio, 24 November 2026  ·  "
    "Formalized in lean-modules/ActiveGeometry/RateTail.lean (corridor_nonempty_iff, hyperbolic_curvature_floor, phase_trichotomy)",
    size=7.0, color=MUTE, ha="left", va="center",
)

for ext in ("svg", "pdf", "png"):
    out_file = os.path.join(OUT, f"phase_diagram.{ext}")
    fig.savefig(out_file, dpi=300, facecolor=PAPER)
print("written phase_diagram.{svg,pdf,png} to", OUT)
