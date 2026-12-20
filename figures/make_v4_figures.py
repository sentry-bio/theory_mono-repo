#!/usr/bin/env python3
"""Generate publication-grade vector figures for Paper I (v3) and Paper II (v5).

All empirical panels read strictly read-only from frozen, SHA-256-locked
files in `experiments/` (zero modification to any historical record).

Outputs written to `figures/v4/*.pdf` (embedded by LaTeX) and `*.png` (300 dpi preview):
  Paper I:
    - p1_fig1_ladder_balloon.{pdf,png}
    - p1_fig2_corridor.{pdf,png}
    - p1_fig3_window_ratetail.{pdf,png}
  Paper II:
    - p2_fig2_poverty_mixing.{pdf,png}
    - p2_fig3_recorder_audit.{pdf,png}
    - p2_fig4_atlas_horizon.{pdf,png}
    - p2_fig5_two_faces.{pdf,png}

Usage:
    python3 figures/make_v4_figures.py
"""
from __future__ import annotations

import json
import math
import pathlib
from collections import defaultdict

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyArrowPatch, FancyBboxPatch
import numpy as np

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / "figures" / "v4"
OUT.mkdir(parents=True, exist_ok=True)

plt.rcParams.update({
    "font.family": ["Helvetica Neue", "Helvetica", "Arial", "DejaVu Sans"],
    "mathtext.fontset": "stix",
    "pdf.fonttype": 42,
    "axes.linewidth": 0.8,
    "axes.edgecolor": "#7d8590",
    "xtick.color": "#3d444d",
    "ytick.color": "#3d444d",
    "xtick.major.width": 0.75,
    "ytick.major.width": 0.75,
    "xtick.labelsize": 8.5,
    "ytick.labelsize": 8.5,
    "axes.labelsize": 9.5,
    "axes.titlesize": 10.5,
})

# Print-clean editorial palette (white page canvas, restrained high-contrast inks)
INK = "#1c2128"
MUTE = "#59636e"
GRID = "#e5e2da"
LINE = "#c9c3b6"
TEAL = "#0b6e68"
TEAL_LT = "#d9ede9"
RUST = "#b5452a"
RUST_LT = "#f4ded7"
AMBER = "#b87a14"
AMBER_LT = "#f6ebd2"
BLUE = "#265985"
BLUE_LT = "#dce8f2"
SLATE_LT = "#eef0f2"


def style_ax(ax, grid_axis="y"):
    ax.set_facecolor("#ffffff")
    ax.spines["top"].set_visible(False)
    ax.spines["right"].set_visible(False)
    if grid_axis:
        ax.grid(True, axis=grid_axis, color=GRID, lw=0.6, zorder=0)
    ax.set_axisbelow(True)


def save_fig(fig, stem: str):
    fig.savefig(OUT / f"{stem}.pdf", bbox_inches="tight", dpi=300)
    fig.savefig(OUT / f"{stem}.png", bbox_inches="tight", dpi=220)
    plt.close(fig)


# ==============================================================================
# PAPER I, FIG 1: Four-Rung Capacity Ladder & The Balloon Counterexample
# ==============================================================================
def make_p1_fig1():
    fig, (axA, axB) = plt.subplots(1, 2, figsize=(11.2, 4.4), gridspec_kw={"width_ratios": [1.15, 1.0]})
    fig.patch.set_facecolor("#ffffff")

    # Panel A: Four-Rung Ladder (Balloon vs H^n_kappa)
    axA.set_xlim(0, 10)
    axA.set_ylim(0, 6.2)
    axA.axis("off")
    axA.set_title("A.  The Four-Rung Capacity Ladder", loc="left", fontweight="bold", color=INK, pad=8)

    rungs = [
        (4.85, "1. Block", r"Endpoints pairwise at $d > \varepsilon$", r"$\log 2$", r"$c(n{-}1)\sqrt{\kappa}$", TEAL_LT, TEAL),
        (3.55, "2. Persistent", r"One nested, immovable address family", r"$\log 2$", r"$c(n{-}1)\sqrt{\kappa}$", TEAL_LT, TEAL),
        (2.25, "3. Causal", r"Bounded parent$\to$child velocity (upper Lip.)", r"$\log 2$", r"$c(n{-}1)\sqrt{\kappa}$", TEAL_LT, TEAL),
        (0.75, "4. Relational", r"Preserves genealogy ($D^{-1}d_S - K \leq d_M$)", r"$0$", r"$c(n{-}1)\sqrt{\kappa}$", RUST_LT, RUST),
    ]

    # Column headers
    axA.text(2.45, 5.82, "Obligation", fontsize=8.5, fontweight="bold", color=MUTE, ha="center")
    axA.text(6.15, 5.82, r"Balloon $\mathcal{B}$", fontsize=8.5, fontweight="bold", color=RUST, ha="center")
    axA.text(8.45, 5.82, r"Hyperbolic $\mathbb{H}^n_\kappa$", fontsize=8.5, fontweight="bold", color=TEAL, ha="center")
    axA.plot([0.2, 9.7], [5.64, 5.64], color=LINE, lw=0.8)

    for y, name, sub, bval, hval, bg, col in rungs:
        box = FancyBboxPatch((0.2, y - 0.42), 4.65, 0.88, boxstyle="round,pad=0.06,rounding_size=0.14",
                             fc="#faf9f6" if col == TEAL else "#fdf6f4", ec=col, lw=1.15)
        axA.add_patch(box)
        axA.text(0.42, y + 0.14, name, fontsize=9.2, fontweight="bold", color=INK, va="center")
        axA.text(0.42, y - 0.19, sub, fontsize=7.8, color=MUTE, va="center")

        # Balloon pill
        bp = FancyBboxPatch((5.25, y - 0.30), 1.80, 0.62, boxstyle="round,pad=0.04,rounding_size=0.14",
                            fc=bg, ec=col, lw=1.0)
        axA.add_patch(bp)
        axA.text(6.15, y + 0.01, bval, fontsize=9.5, fontweight="bold", color=col, ha="center", va="center")

        # Hyperbolic pill
        hp = FancyBboxPatch((7.30, y - 0.30), 2.30, 0.62, boxstyle="round,pad=0.04,rounding_size=0.14",
                            fc=TEAL_LT, ec=TEAL, lw=1.0)
        axA.add_patch(hp)
        axA.text(8.45, y + 0.01, hval, fontsize=9.0, fontweight="bold", color=TEAL, ha="center", va="center")

    # Tax annotation arrow between Rung 3 and Rung 4
    axA.annotate(
        "Sole source of capacity tax\n(lower relational bound)",
        xy=(6.15, 1.15), xytext=(6.15, 1.62),
        ha="center", va="center", fontsize=7.6, fontweight="bold", color=RUST,
        arrowprops=dict(arrowstyle="->", color=RUST, lw=1.2),
    )
    axA.text(8.45, 0.14, "Zero tax (Thm. 4.3)", fontsize=7.8, fontweight="bold", color=TEAL, ha="center")
    axA.text(6.15, 0.14, "Collapsed (Thm. 3.5)", fontsize=7.8, fontweight="bold", color=RUST, ha="center")

    # Panel B: Balloon Host B schematic
    axB.set_xlim(-0.5, 10.2)
    axB.set_ylim(-0.6, 5.8)
    axB.axis("off")
    axB.set_title(r"B.  The Balloon Host $\mathcal{B}$ (Scale Gap)", loc="left", fontweight="bold", color=INK, pad=8)

    hub_x = [0.8, 2.7, 5.0, 7.8]
    hub_y = 2.4
    leaf_counts = [1, 2, 4, 8]
    hub_labels = [r"$\mathsf{hub}(0)$", r"$\mathsf{hub}(1)$", r"$\mathsf{hub}(2)$", r"$\mathsf{hub}(3)$"]
    star_labels = [r"$2^0$", r"$2^1$", r"$2^2$", r"$2^3$ leaves"]

    # Spine ray
    axB.plot([hub_x[0], 9.4], [hub_y, hub_y], color=INK, lw=2.0, zorder=2)
    axB.annotate("", xy=(9.65, hub_y), xytext=(9.1, hub_y),
                 arrowprops=dict(arrowstyle="->", color=INK, lw=2.0))
    axB.text(9.55, hub_y - 0.35, r"$i \to \infty$", fontsize=8.5, color=MUTE, ha="center")

    for idx, (hx, nleaf, hlbl, slbl) in enumerate(zip(hub_x, leaf_counts, hub_labels, star_labels)):
        # Dashed coarse ball of diameter 2 around each star
        if idx >= 1:
            r_ball = 0.82 if idx == 1 else (1.05 if idx == 2 else 1.25)
            circle = plt.Circle((hx, hub_y), r_ball, fc=RUST_LT, ec=RUST, ls="--", lw=1.0, alpha=0.45, zorder=1)
            axB.add_patch(circle)

        # Leaves arranged fan-like around hub
        if nleaf == 1:
            angles = [math.pi / 2]
        else:
            angles = np.linspace(0.32 * math.pi, 1.68 * math.pi, nleaf)
            # avoid drawing straight onto spine to the right
            angles = np.linspace(0.22 * math.pi, 0.78 * math.pi, nleaf // 2).tolist() + \
                     np.linspace(-0.78 * math.pi, -0.22 * math.pi, nleaf - nleaf // 2).tolist()
        rad = 0.72 if idx <= 1 else (0.90 if idx == 2 else 1.05)
        for ang in angles:
            lx = hx + rad * math.cos(ang)
            ly = hub_y + rad * math.sin(ang)
            axB.plot([hx, lx], [hub_y, ly], color=TEAL, lw=1.1, alpha=0.8, zorder=3)
            axB.plot(lx, ly, "o", ms=4.5, mfc=TEAL, mec="#ffffff", mew=0.6, zorder=4)

        axB.plot(hx, hub_y, "o", ms=7.0, mfc=INK, mec="#ffffff", mew=1.0, zorder=5)
        axB.text(hx, hub_y - 1.55, hlbl, fontsize=8.2, ha="center", color=INK)
        axB.text(hx, hub_y + 1.42, slbl, fontsize=8.0, ha="center", fontweight="bold", color=TEAL)

    # Bottom contrast callouts
    box1 = FancyBboxPatch((0.1, -0.45), 4.65, 0.95, boxstyle="round,pad=0.05,rounding_size=0.12",
                          fc=TEAL_LT, ec=TEAL, lw=0.9)
    axB.add_patch(box1)
    axB.text(2.42, 0.22, r"Fine scale ($\varepsilon = 1$):  $h_{\mathrm{pack}}(\mathcal{B}; 1) = \log 2$",
             fontsize=8.2, fontweight="bold", color=TEAL, ha="center", va="center")
    axB.text(2.42, -0.15, "All $2^i$ leaves are separated by $d=2$",
             fontsize=7.6, color=INK, ha="center", va="center")

    box2 = FancyBboxPatch((5.05, -0.45), 4.85, 0.95, boxstyle="round,pad=0.05,rounding_size=0.12",
                          fc=RUST_LT, ec=RUST, lw=0.9)
    axB.add_patch(box2)
    axB.text(7.48, 0.22, r"Coarse scale ($\varepsilon' = 2$):  $h_{\mathrm{pack}}(\mathcal{B}; 2) = 0$",
             fontsize=8.2, fontweight="bold", color=RUST, ha="center", va="center")
    axB.text(7.48, -0.15, "Each entire star collapses to 1 point (a ray)",
             fontsize=7.6, color=INK, ha="center", va="center")

    plt.tight_layout(w_pad=1.6)
    save_fig(fig, "p1_fig1_ladder_balloon")


# ==============================================================================
# PAPER I, FIG 2: The Addressability Corridor Phase Diagram (Print White Canvas)
# ==============================================================================
def make_p1_fig2():
    fig, (axA, axB) = plt.subplots(1, 2, figsize=(11.2, 4.4))
    fig.patch.set_facecolor("#ffffff")

    # Panel A: (rho, beta) Phase Plane
    style_ax(axA, grid_axis=None)
    rho_max, beta_max, C_cap, eta_real = 0.70, 1.42, 1.00, 0.56
    r = np.linspace(0.0, rho_max, 400)
    ks = 2.0 * r

    axA.fill_between(r, C_cap, beta_max, color=RUST_LT, alpha=0.85, zorder=1)
    axA.fill_between(r, 0.0, np.minimum(ks, beta_max), color=SLATE_LT, alpha=0.95, zorder=1)
    rc = r[ks <= C_cap]
    axA.fill_between(rc, 2.0 * rc, C_cap, color=TEAL_LT, alpha=0.9, zorder=2)
    rr = r[ks <= eta_real]
    axA.fill_between(rr, 2.0 * rr, eta_real, color="#b6dfd7", alpha=0.72, zorder=2)

    axA.plot(r, ks, color=INK, lw=2.0, zorder=4)
    axA.axhline(C_cap, color=RUST, lw=2.0, zorder=4)
    axA.plot([0, eta_real / 2.0], [eta_real, eta_real], color=TEAL, lw=1.35, ls="--", zorder=4)
    axA.plot(C_cap / 2.0, C_cap, "o", ms=6.5, mfc="#ffffff", mec=INK, mew=1.8, zorder=6)

    axA.text(0.35, 1.24, "PHASE III · GEOMETRIC CROWDING", fontsize=8.2, fontweight="bold", color=RUST, ha="center")
    axA.text(0.35, 1.13, r"$\beta > C_{\mathcal{A}}(M,c)$: packing collisions bind", fontsize=7.8, color=INK, ha="center")

    axA.text(0.165, 0.80, "PHASE II\nACTIVE CORRIDOR", fontsize=8.4, fontweight="bold", color=TEAL, ha="center", va="center")
    axA.text(0.125, 0.42, r"Sub-corridor $\gamma C_{\mathcal{A}}$", fontsize=7.8, fontweight="bold", color=TEAL, ha="center")

    axA.text(0.49, 0.34, "PHASE I · STOCHASTIC AMNESIA", fontsize=8.2, fontweight="bold", color=MUTE, ha="center")
    axA.text(0.49, 0.22, r"$\beta \leq 2\rho$: overwriting erases deep ancestry", fontsize=7.8, color=MUTE, ha="center")

    axA.annotate(r"$\rho_{\max} = C_{\mathcal{A}}/2$", xy=(0.50, 1.00), xytext=(0.56, 0.84),
                 fontsize=8.0, fontweight="bold", color=INK,
                 arrowprops=dict(arrowstyle="->", color=INK, lw=1.0))
    axA.text(0.018, 1.035, r"Ideal capacity ceiling $C_{\mathcal{A}}(M,c) \leq c\,h_{\mathrm{pack}}(M)$",
             fontsize=7.6, color=RUST, fontweight="bold")

    axA.set_xlim(0, rho_max)
    axA.set_ylim(0, beta_max)
    axA.set_xlabel(r"Forgetting / substitution rate  $\rho$")
    axA.set_ylabel(r"Retained branching rate  $\beta$  (normalized to $C_{\mathcal{A}}=1$)")
    axA.set_title("A.  The Addressability Corridor Phase Plane", loc="left", fontweight="bold", color=INK, pad=8)

    # Panel B: Curvature-Forgetting Floor
    style_ax(axB, grid_axis="both")
    r2 = np.linspace(0.0, 0.65, 300)
    styles = [
        (2, RUST, "-", r"$n = 2$  ($\sqrt{\kappa} > 2\rho/c$)"),
        (4, AMBER, "--", r"$n = 4$  ($\sqrt{\kappa} > 2\rho/3c$)"),
        (8, TEAL, "-.", r"$n = 8$  ($\sqrt{\kappa} > 2\rho/7c$)"),
    ]
    axB.fill_between(r2, 0, 2.0 * r2, color=RUST_LT, alpha=0.45, zorder=1)
    for n_dim, col, ls, lbl in styles:
        y = 2.0 * r2 / (n_dim - 1)
        axB.plot(r2, y, color=col, ls=ls, lw=2.0, label=lbl, zorder=4)

    # Flat Euclidean line kappa = 0
    axB.axhline(0.0, color=INK, lw=2.4, zorder=5)
    axB.annotate(r"Euclidean host ($\kappa = 0$): corridor empty for every $\rho > 0$",
                 xy=(0.44, 0.015), xytext=(0.39, 0.38),
                 fontsize=7.6, fontweight="bold", color=INK, ha="center",
                 bbox=dict(boxstyle="round,pad=0.25", fc="#ffffff", ec=LINE, lw=0.7),
                 arrowprops=dict(arrowstyle="->", color=INK, lw=1.0), zorder=7)
    axB.text(0.36, 1.09, "Open corridor in $\\mathbb{H}^n_\\kappa$\n(for $n \\geq 2$)",
             fontsize=8.4, fontweight="bold", color=TEAL, ha="center")
    axB.text(0.54, 0.66, "Unaddressable\nfor $n = 2$", fontsize=8.0, color=RUST, fontweight="bold", ha="center")

    axB.set_xlim(0, 0.65)
    axB.set_ylim(-0.04, 1.32)
    axB.set_xlabel(r"Normalized forgetting rate  $\rho / c$")
    axB.set_ylabel(r"Minimum hyperbolic curvature scale  $\sqrt{\kappa}$")
    axB.set_title(r"B.  Curvature–Forgetting Floor ($\sqrt{\kappa} > \frac{2\rho}{c(n-1)}$)",
                  loc="left", fontweight="bold", color=INK, pad=8)
    axB.legend(frameon=True, facecolor="#ffffff", edgecolor=LINE, fontsize=8.0, loc="upper left")

    plt.tight_layout(w_pad=1.8)
    save_fig(fig, "p1_fig2_corridor")


# ==============================================================================
# PAPER I, FIG 3: Random Writer's Window & Gamma Rate-Tail Law (PREREG22 data)
# ==============================================================================
def make_p1_fig3():
    pred22 = json.loads((ROOT / "experiments" / "horizon22" / "pred22.json").read_text())
    sim05 = json.loads((ROOT / "experiments" / "horizon22" / "sim_a05.json").read_text())
    sim10 = json.loads((ROOT / "experiments" / "horizon22" / "sim_a10.json").read_text())
    siminf = json.loads((ROOT / "experiments" / "horizon22" / "sim_ainf.json").read_text())

    fig, (axA, axB) = plt.subplots(1, 2, figsize=(11.2, 4.3))
    fig.patch.set_facecolor("#ffffff")

    # Panel A: Random writer's window in rho (Theorem 5.3)
    style_ax(axA, grid_axis="both")
    L_val, kappa_val, tau_val, t_val = 16384.0, 2.0, 0.25, 0.55
    rho_grid = np.linspace(0.002, 4.2, 600)
    snr = np.sqrt(L_val) * 0.75 * np.exp(-2.0 * rho_grid * t_val) * (1.0 - np.exp(-rho_grid * tau_val))
    rho_lo = -math.log(1.0 - 4.0 * kappa_val / (3.0 * math.sqrt(L_val))) / tau_val
    rho_hi = math.log(3.0 * math.sqrt(L_val) / (4.0 * kappa_val)) / (2.0 * t_val)

    axA.plot(rho_grid, snr, color=TEAL, lw=2.2, label=r"Four-point contrast $\sqrt{L}\cdot\frac{3}{4}e^{-2\rho t}(1-e^{-\rho\tau})$", zorder=4)
    axA.axhline(kappa_val, color=INK, lw=1.2, ls="--", zorder=3)
    in_win = snr >= kappa_val
    axA.fill_between(rho_grid, kappa_val, snr, where=in_win, color=TEAL_LT, alpha=0.90, zorder=2)
    axA.axvline(rho_lo, color=AMBER, lw=1.35, ls=":", zorder=3)
    axA.axvline(rho_hi, color=RUST, lw=1.35, ls=":", zorder=3)

    axA.text(rho_lo + 0.08, 12.6, "Lower edge (Thm. 5.3):\ninternal branch unwritten", fontsize=7.6, color=AMBER, fontweight="bold", va="top")
    axA.text(rho_hi - 0.08, 10.6, "Upper edge (Thm. 5.3):\ndeep contrast saturated", fontsize=7.6, color=RUST, fontweight="bold", ha="right", va="top")
    axA.text(1.05, 4.5, "Readable window\n($\\mathrm{SNR} \\geq z_0$)", fontsize=8.3, color=TEAL, fontweight="bold", ha="center",
             bbox=dict(boxstyle="round,pad=0.22", fc="#ffffff", ec=TEAL, lw=0.65, alpha=0.92))
    axA.text(4.08, kappa_val + 0.35, r"threshold $z_0 = 2$", fontsize=7.8, color=INK, ha="right")

    axA.set_xlim(0, 4.2)
    axA.set_ylim(0, 14.5)
    axA.set_xlabel(r"Site substitution clock  $\rho$")
    axA.set_ylabel(r"Expected split SNR  ($L=16{,}384,\; t=0.55,\; \tau=0.25$)")
    axA.set_title("A.  The Random Writer's Window (One Rate)", loc="left", fontweight="bold", color=INK, pad=8)

    # Panel B: Rate-Tail Power Law (exact pred22 curves + sim markers)
    style_ax(axB, grid_axis="both")
    Ls = [256, 512, 1024, 2048, 4096, 8192, 16384, 32768]
    L_arr = np.array(Ls, dtype=float)

    def get_series(sim_d, pred_d, reader):
        obs = [sim_d["cells"][str(L)][reader]["tstar"] for L in Ls]
        prd = [pred_d[reader][str(L)] for L in Ls]
        return np.array(obs), np.array(prd)

    obs_05w, prd_05w = get_series(sim05, pred22["pred"]["0.5"], "weighted")
    obs_05u, prd_05u = get_series(sim05, pred22["pred"]["0.5"], "unweighted")
    obs_10w, prd_10w = get_series(sim10, pred22["pred"]["1.0"], "weighted")
    obs_10u, prd_10u = get_series(sim10, pred22["pred"]["1.0"], "unweighted")
    obs_iu, prd_iu = get_series(siminf, pred22["pred"]["inf"], "unweighted")

    axB.loglog(L_arr, prd_05w, color=TEAL, lw=1.9, label=r"$\alpha=0.5$ weighted ($L^{1/(\alpha+2)}=L^{0.40}$)")
    axB.loglog(L_arr, obs_05w, "o", ms=5.0, mfc="#ffffff", mec=TEAL, mew=1.4, zorder=5)

    axB.loglog(L_arr, prd_05u, color=TEAL, lw=1.5, ls="--", label=r"$\alpha=0.5$ unweighted ($L^{1/(2(\alpha+1))}=L^{0.33}$)")
    axB.loglog(L_arr, obs_05u, "s", ms=4.5, mfc="#ffffff", mec=TEAL, mew=1.3, zorder=5)

    axB.loglog(L_arr, prd_10w, color=BLUE, lw=1.7, label=r"$\alpha=1.0$ weighted ($L^{0.33}$)")
    axB.loglog(L_arr, obs_10w, "^", ms=4.8, mfc="#ffffff", mec=BLUE, mew=1.3, zorder=5)

    axB.loglog(L_arr, prd_10u, color=BLUE, lw=1.4, ls="--", label=r"$\alpha=1.0$ unweighted ($L^{0.25}$)")
    axB.loglog(L_arr, obs_10u, "d", ms=4.5, mfc="#ffffff", mec=BLUE, mew=1.2, zorder=5)

    axB.loglog(L_arr, prd_iu, color=MUTE, lw=1.6, ls=":", label=r"Uniform rate ($\alpha=\infty$, $\propto \ln L$)")
    axB.loglog(L_arr, obs_iu, "x", ms=5.0, color=MUTE, mew=1.3, zorder=5)

    axB.set_xlabel("Alignment length  $L$  (sites, log scale)")
    axB.set_ylabel("Readable depth  $t^*(L)$  (subst/site, log scale)")
    axB.set_title("B.  Rate-Tail Depth Law (Curves: Exact; Points: PREREG22)", loc="left", fontweight="bold", color=INK, pad=8)
    axB.legend(frameon=True, facecolor="#ffffff", edgecolor=LINE, fontsize=7.3, loc="upper left")

    plt.tight_layout(w_pad=1.8)
    save_fig(fig, "p1_fig3_window_ratetail")


# ==============================================================================
# PAPER II, FIG 2: Poverty vs Mixing & PREREG19b Block-Structure Discriminator
# ==============================================================================
def make_p2_fig2():
    testA = json.loads((ROOT / "experiments" / "testB" / "testA_results.json").read_text())
    testC = json.loads((ROOT / "experiments" / "testB" / "testC_floor_results.json").read_text())
    perm_rows = [json.loads(line) for line in (ROOT / "experiments" / "testB" / "testB_perm.jsonl").read_text().splitlines() if line.strip()]

    fig, (axA, axB) = plt.subplots(1, 2, figsize=(11.2, 4.3))
    fig.patch.set_facecolor("#ffffff")

    # Panel A: Poverty recovers vs Mixing floors
    style_ax(axA, grid_axis="both")
    def agg(rows, key_field, key_val):
        by_L = defaultdict(list)
        for r in rows:
            if r[key_field] == key_val:
                by_L[r["L"]].append(r["acc_decided"])
        Ls = sorted(by_L)
        means = [np.mean(by_L[L]) for L in Ls]
        ses = [np.std(by_L[L], ddof=1) / math.sqrt(len(by_L[L])) for L in Ls]
        return np.array(Ls) / 1e3, np.array(means), np.array(ses)

    for D, col, ls, lbl in [(2.0, TEAL, "-", "Erasure ($t=2.0$, recovers with $L$)"),
                            (3.0, BLUE, "--", "Erasure ($t=3.0$, recovers with $L$)")]:
        x, m, se = agg(testA, "D", D)
        axA.errorbar(x, m, yerr=se, color=col, ls=ls, marker="o", ms=5, lw=1.9, capsize=2.5, label=lbl)

    for f_val, col, ls, lbl in [(0.15, AMBER, "-", r"Mixing / HGT ($f_{\mathrm{HGT}}=0.15$, flat floor)"),
                                (0.30, RUST, "-", r"Mixing / HGT ($f_{\mathrm{HGT}}=0.30$, flat floor)")]:
        x, m, se = agg(testC, "f", f_val)
        axA.errorbar(x, m, yerr=se, color=col, ls=ls, marker="s", ms=5, lw=1.9, capsize=2.5, label=lbl)

    axA.set_xscale("log")
    axA.set_xticks([20, 50, 100, 200, 400, 800])
    axA.get_xaxis().set_major_formatter(matplotlib.ticker.ScalarFormatter())
    axA.set_ylim(0.74, 1.00)
    axA.set_xlabel("Alignment length  $L$  (thousands of sites)")
    axA.set_ylabel("Decided quartet accuracy")
    axA.set_title("A.  Erasure Recovers; Mixing Floors (PREREG19)", loc="left", fontweight="bold", color=INK, pad=8)
    axA.legend(frameon=True, facecolor="#ffffff", edgecolor=LINE, fontsize=7.6, loc="lower right")

    # Panel B: PREREG19b Block-Structure Variance Ratio phi (log10 scale)
    style_ax(axB, grid_axis="y")
    phi_mix_1 = np.concatenate([r["phi"] for r in perm_rows if r["gen"] == "Cstar" and r["D"] == 1.0])
    phi_mix_2 = np.concatenate([r["phi"] for r in perm_rows if r["gen"] == "Cstar" and r["D"] == 2.0])
    phi_het_1 = np.concatenate([r["phi"] for r in perm_rows if r["gen"] == "T" and r["D"] == 1.0])
    phi_het_2 = np.concatenate([r["phi"] for r in perm_rows if r["gen"] == "T" and r["D"] == 2.0])

    bins = np.linspace(-0.7, 4.3, 46)
    axB.hist(np.log10(np.clip(phi_het_1, 1e-2, None)), bins=bins, density=True, color=BLUE, alpha=0.55,
             edgecolor="#ffffff", lw=0.4, label=r"Heterotachy $t=1$ (med $0.94$, $4.5\%$ blocked)")
    axB.hist(np.log10(np.clip(phi_het_2, 1e-2, None)), bins=bins, density=True, color=TEAL, alpha=0.42,
             edgecolor="#ffffff", lw=0.4, label=r"Heterotachy $t=2$ (med $0.97$, $6.4\%$ blocked)")
    axB.hist(np.log10(np.clip(phi_mix_2, 1e-2, None)), bins=bins, density=True, color=AMBER, alpha=0.55,
             edgecolor="#ffffff", lw=0.4, label=r"Mixing $t=2$ (med $208$, $94.2\%$ blocked)")
    axB.hist(np.log10(np.clip(phi_mix_1, 1e-2, None)), bins=bins, density=True, color=RUST, alpha=0.60,
             edgecolor="#ffffff", lw=0.4, label=r"Mixing $t=1$ (med $880$, $100\%$ blocked)")

    # chi^2_19 / 19 95th percentile = 30.144 / 19 = 1.5865 -> log10 = 0.200
    thresh = math.log10(30.144 / 19.0)
    axB.axvline(thresh, color=INK, lw=1.5, ls="--", zorder=6)
    axB.text(thresh + 0.08, 1.82, r"$\chi^2_{19}/19$" + "\n95th pct\n($\\phi = 1.59$)", fontsize=7.6, fontweight="bold", color=INK, va="top")

    axB.set_xlim(-0.65, 4.3)
    axB.set_xlabel(r"Across-window variance ratio  $\log_{10}\phi$  (wrong quartets)")
    axB.set_ylabel("Density")
    axB.set_title("B.  Block Structure Separates Mixing from Misspecification", loc="left", fontweight="bold", color=INK, pad=8)
    axB.legend(frameon=True, facecolor="#ffffff", edgecolor=LINE, fontsize=7.3, loc="upper right")

    plt.tight_layout(w_pad=1.8)
    save_fig(fig, "p2_fig2_poverty_mixing")


# ==============================================================================
# PAPER II, FIG 3: intMEMOIR Within-Colony Six-Factor Audit (PREREG25)
# ==============================================================================
def make_p2_fig3():
    main = json.loads((ROOT / "experiments" / "closure" / "mi_within" / "mi_within_main.json").read_text())
    swap = json.loads((ROOT / "experiments" / "closure" / "mi_within" / "mi_within_swap.json").read_text())

    fig, (axA, axB) = plt.subplots(1, 2, figsize=(11.2, 4.3))
    fig.patch.set_facecolor("#ffffff")
    gens = [1, 2, 3, 4]

    # Panel A: Raw within-colony empirical MI (Observed vs 5-factor vs 6-factor)
    style_ax(axA, grid_axis="y")
    obs_m = [main["gens"][str(g)]["ns"]["emp_obs"] for g in gens]
    p5_m = [main["gens"][str(g)]["ns"]["emp_pred5"] for g in gens]
    p6_m = [main["gens"][str(g)]["ns"]["emp_pred6"] for g in gens]
    obs_s = [swap["gens"][str(g)]["ns"]["emp_obs"] for g in gens]
    p6_s = [swap["gens"][str(g)]["ns"]["emp_pred6"] for g in gens]

    axA.plot(gens, p5_m, color=RUST, ls="--", marker="^", ms=5.5, lw=1.7, label="5-factor independent writer (main)")
    axA.plot(gens, p6_m, color=TEAL, ls="-", marker="o", ms=6.0, lw=2.1, label="6-factor correlated writer (main)")
    axA.plot(gens, obs_m, color=INK, ls="none", marker="D", ms=6.5, mfc="#ffffff", mew=1.8, label="Observed within-colony MI (main)", zorder=6)
    axA.plot(gens, p6_s, color=BLUE, ls=":", marker="o", ms=4.5, lw=1.4, label="6-factor writer (swap)")
    axA.plot(gens, obs_s, color=BLUE, ls="none", marker="x", ms=6.0, mew=1.6, label="Observed MI (swap)", zorder=6)

    axA.annotate("5-factor overshoots\nby +15–18%", xy=(3.0, p5_m[2]), xytext=(2.05, 2.52),
                 fontsize=7.6, color=RUST, fontweight="bold",
                 arrowprops=dict(arrowstyle="->", color=RUST, lw=1.0))
    axA.annotate("6-factor closes within\n0.7–3.0% (g = 1–4)", xy=(3.0, p6_m[2]), xytext=(2.55, 1.55),
                 fontsize=7.6, color=TEAL, fontweight="bold",
                 arrowprops=dict(arrowstyle="->", color=TEAL, lw=1.0))

    axA.set_xticks(gens)
    axA.set_xticklabels([f"g = {g}" for g in gens])
    axA.set_ylim(0.8, 2.82)
    axA.set_xlabel("Colony generation depth")
    axA.set_ylabel("Within-colony mutual information (bits)")
    axA.set_title("A.  Six-Factor Audit Closes in Within-Colony MI (PREREG25)", loc="left", fontweight="bold", color=INK, pad=8)
    axA.legend(frameon=True, facecolor="#ffffff", edgecolor=LINE, fontsize=7.2, loc="lower right")

    # Panel B: Noise-immune LOO Hamming decoding accuracy (isolating g=1 residual)
    style_ax(axB, grid_axis="y")
    l_obs_m = [main["gens"][str(g)]["loo"]["obs_acc"] for g in gens]
    l_p5_m = [main["gens"][str(g)]["loo"]["post5_acc"] for g in gens]
    l_p6_m = [main["gens"][str(g)]["loo"]["post6_acc"] for g in gens]
    l_obs_s = [swap["gens"][str(g)]["loo"]["obs_acc"] for g in gens]
    l_p6_s = [swap["gens"][str(g)]["loo"]["post6_acc"] for g in gens]

    axB.plot(gens, l_p5_m, color=RUST, ls="--", marker="^", ms=5.5, lw=1.7, label="5-factor + readout noise (main)")
    axB.plot(gens, l_p6_m, color=TEAL, ls="-", marker="o", ms=6.0, lw=2.1, label="6-factor + readout noise (main)")
    axB.plot(gens, l_obs_m, color=INK, ls="none", marker="D", ms=6.5, mfc="#ffffff", mew=1.8, label="Observed LOO accuracy (main)", zorder=6)
    axB.plot(gens, l_p6_s, color=BLUE, ls=":", marker="o", ms=4.5, lw=1.4, label="6-factor + readout (swap)")
    axB.plot(gens, l_obs_s, color=BLUE, ls="none", marker="x", ms=6.0, mew=1.6, label="Observed LOO (swap)", zorder=6)

    # Highlight localized g=1 residual
    axB.annotate("", xy=(1.0, l_obs_m[0]), xytext=(1.0, l_p6_m[0]),
                 arrowprops=dict(arrowstyle="<->", color=AMBER, lw=1.8))
    axB.annotate("Localized $g=1$\nresidual ($-0.09$)", xy=(1.03, 0.802), xytext=(1.22, 0.61),
                 fontsize=7.8, fontweight="bold", color=AMBER, va="center",
                 bbox=dict(boxstyle="round,pad=0.22", fc="#ffffff", ec=AMBER, lw=0.7),
                 arrowprops=dict(arrowstyle="->", color=AMBER, lw=1.0), zorder=7)
    axB.annotate("Closes at $g = 3, 4$\n(both splits)", xy=(3.5, 0.545), xytext=(2.45, 0.44),
                 fontsize=7.6, fontweight="bold", color=TEAL,
                 arrowprops=dict(arrowstyle="->", color=TEAL, lw=1.0))

    axB.set_xticks(gens)
    axB.set_xticklabels([f"g = {g}" for g in gens])
    axB.set_ylim(0.38, 0.94)
    axB.set_xlabel("Colony generation depth")
    axB.set_ylabel("Leave-one-leaf-out Hamming accuracy")
    axB.set_title("B.  LOO Decoder Isolates First-Division Editing Residual", loc="left", fontweight="bold", color=INK, pad=8)
    axB.legend(frameon=True, facecolor="#ffffff", edgecolor=LINE, fontsize=7.2, loc="upper right")

    plt.tight_layout(w_pad=1.8)
    save_fig(fig, "p2_fig3_recorder_audit")


# ==============================================================================
# PAPER II, FIG 4: Frozen 4-mer Base Map Horizon & Archaea Anisotropy (PREREG26)
# ==============================================================================
def make_p2_fig4():
    h26 = json.loads((ROOT / "experiments" / "horizon26_atlas" / "horizon26_results.json").read_text())

    fig, (axA, axB) = plt.subplots(1, 2, figsize=(11.2, 4.35))
    fig.patch.set_facecolor("#ffffff")

    # Panel A: Pairwise 4-mer quartet horizon vs LOO Euclidean clade centroids
    style_ax(axA, grid_axis="both")
    q_bins = [b for b in h26["bac"]["quartets_matched"]["bins"] if b["n"] >= 10]
    qt = np.array([b["t_mean"] for b in q_bins])
    qa = np.array([b["acc"] for b in q_bins])
    qse = np.sqrt(qa * (1.0 - qa) / np.array([b["n"] for b in q_bins]))

    sb_bac = h26["bac"]["splits"]["bins"]
    st_b = np.array([b["t_mean"] for b in sb_bac])
    sc_b = np.array([b["centroid_euc"] for b in sb_bac])

    sb_ar = [b for b in h26["ar"]["splits"]["bins"] if b["n"] >= 10]
    st_a = np.array([b["t_mean"] for b in sb_ar])
    sc_a = np.array([b["centroid_euc"] for b in sb_ar])

    axA.errorbar(qt, qa, yerr=qse, color=RUST, marker="o", ms=5.5, lw=2.1, capsize=2.5,
                 label=r"Bacteria pairwise 4-mer quartets ($n=1{,}846,\;r_s=-0.929$)", zorder=5)
    axA.plot(st_b, sc_b, color=TEAL, marker="s", ms=5.0, lw=2.0,
             label=r"Bacteria LOO clade centroid ($0.85$–$0.92$ through $t=1.45$)", zorder=4)
    axA.plot(st_a, sc_a, color=BLUE, ls="--", marker="^", ms=5.0, lw=1.7,
             label=r"Archaea LOO clade centroid ($0.88$–$0.92$ through $t=1.55$)", zorder=4)

    axA.axhline(0.75, color=INK, ls=":", lw=1.1, zorder=2)
    axA.axhline(1.0 / 3.0, color=MUTE, ls="--", lw=1.0, zorder=2)
    t075 = h26["bac"]["quartets_matched"]["t_075"]
    axA.axvline(t075, color=RUST, ls="--", lw=1.2, alpha=0.85, zorder=2)
    axA.plot(t075, 0.75, "o", ms=7.0, mfc="#ffffff", mec=RUST, mew=1.8, zorder=6)
    axA.annotate(f"Pairwise horizon\n$t_{{0.75}} = {t075:.3f}$ subst/site",
                 xy=(t075, 0.75), xytext=(0.24, 0.69),
                 fontsize=7.8, fontweight="bold", color=RUST,
                 bbox=dict(boxstyle="round,pad=0.22", fc="#ffffff", ec=RUST, lw=0.7),
                 arrowprops=dict(arrowstyle="->", color=RUST, lw=1.1))
    axA.text(1.42, 0.355, "random ($1/3$)", fontsize=7.5, color=MUTE, ha="right")

    axA.set_xscale("log")
    axA.set_xticks([0.05, 0.1, 0.2, 0.5, 1.0, 1.5])
    axA.get_xaxis().set_major_formatter(matplotlib.ticker.FormatStrFormatter("%.2g"))
    axA.set_xlim(0.045, 1.75)
    axA.set_ylim(0.28, 1.00)
    axA.set_xlabel("Split depth  $t$  (substitutions per site, log scale)")
    axA.set_ylabel("Split recovery accuracy")
    axA.set_title("A.  Pairwise Horizon vs. Clade Centroids (PREREG26)", loc="left", fontweight="bold", color=INK, pad=8)
    axA.legend(frameon=True, facecolor="#ffffff", edgecolor=LINE, fontsize=7.2, loc="lower left")

    # Panel B: Bacteria vs Archaea variogram + effective-rank inset summary
    style_ax(axB, grid_axis="both")
    vb = h26["bac"]["diagnostic"]["variogram"]
    va = h26["ar"]["diagnostic"]["variogram"]
    axB.plot([v["t_mean"] for v in vb], [v["msd"] for v in vb], color=TEAL, marker="o", ms=5.5, lw=2.0,
             label="Bacteria ($n=77{,}330$ genomes)")
    axB.plot([v["t_mean"] for v in va], [v["msd"] for v in va], color=BLUE, ls="--", marker="^", ms=5.5, lw=2.0,
             label="Archaea ($n=5{,}867$ genomes)")

    # Clean annotation box contrasting anisotropy
    summary_txt = (
        "Raw 136-D Base Map Geometry\n"
        "──────────────────────────\n"
        f"Bacteria:  eff. rank = {h26['bac']['diagnostic']['eff_rank']:.1f}   (top-10 var: {100*h26['bac']['diagnostic']['top10_var_frac']:.1f}%)\n"
        f"Archaea:   eff. rank = {h26['ar']['diagnostic']['eff_rank']:.1f}   (top-10 var: {100*h26['ar']['diagnostic']['top10_var_frac']:.1f}%)\n"
        "→ 2× covariance anisotropy explains PREREG9/21\n"
        "   isotropic-kernel failure (raw centroids intact)"
    )
    axB.text(0.04, 0.96, summary_txt, transform=axB.transAxes, va="top", ha="left",
             fontsize=7.5, family="monospace", color=INK,
             bbox=dict(boxstyle="round,pad=0.45", fc="#faf9f6", ec=LINE, lw=0.85))

    axB.set_xlim(0.2, 2.8)
    axB.set_ylim(15, 130)
    axB.set_xlabel("Patristic distance  $t$  (substitutions per site)")
    axB.set_ylabel(r"Mean squared 4-mer distance  $\mathbb{E}[\|x_u - x_v\|^2]$")
    axB.set_title("B.  Trait Variogram & Archaeal Anisotropy Diagnostic", loc="left", fontweight="bold", color=INK, pad=8)
    axB.legend(frameon=True, facecolor="#ffffff", edgecolor=LINE, fontsize=7.8, loc="lower right")

    plt.tight_layout(w_pad=1.8)
    save_fig(fig, "p2_fig4_atlas_horizon")


# ==============================================================================
# PAPER II, FIG 5: The Two Faces of Heredity (PREREG27)
# ==============================================================================
def make_p2_fig5():
    tf = json.loads((ROOT / "experiments" / "two_faces" / "two_faces_results.json").read_text())

    fig, (axA, axB) = plt.subplots(1, 2, figsize=(11.2, 4.3))
    fig.patch.set_facecolor("#ffffff")

    # Panel A: Sharp-peak Eigen error threshold flip
    style_ax(axA, grid_axis="both")
    arm1 = tf["arm1_sharp"]
    arm1n = tf["arm1_neut"]
    Ls = np.array([r["L"] for r in arm1], dtype=float)
    cons = np.array([r["conservation"] for r in arm1])
    fmas = np.array([r["f_master"] for r in arm1])
    gread = np.array([r["g_read"] for r in arm1])
    gse = np.array([r["g_read_se"] for r in arm1])
    gneut = np.array([r["g_read"] for r in arm1n])

    axA.plot(Ls, cons, color=RUST, marker="s", ms=5.5, lw=2.1, label="Forward heredity: site conservation (sharp peak)")
    axA.plot(Ls, fmas, color=AMBER, ls="--", marker="d", ms=5.0, lw=1.6, label="Forward heredity: master sequence occupancy")
    axA.errorbar(Ls, gread, yerr=gse, color=TEAL, marker="o", ms=5.8, lw=2.2, capsize=2.5,
                 label="Backward heredity: genealogy quartet recovery")
    axA.plot(Ls, gneut, color=MUTE, ls=":", marker="x", ms=4.8, lw=1.4, label="Neutral control genealogy recovery")

    axA.axvline(46.0, color=INK, ls="--", lw=1.1, alpha=0.75)
    axA.axvspan(32, 64, color=AMBER_LT, alpha=0.45, zorder=0)
    axA.text(46.0, 0.56, "Eigen\ntransition\n($L=32\\to 64$)", fontsize=7.6, fontweight="bold",
             color=INK, ha="center", va="center",
             bbox=dict(boxstyle="round,pad=0.22", fc="#ffffff", ec=AMBER, lw=0.7))
    axA.axhline(1.0 / 3.0, color=MUTE, ls="--", lw=0.85, alpha=0.7)

    axA.set_xscale("log", base=2)
    axA.set_xticks([16, 32, 64, 128, 256, 512])
    axA.get_xaxis().set_major_formatter(matplotlib.ticker.ScalarFormatter())
    axA.set_ylim(-0.04, 1.04)
    axA.set_xlabel("Genome length  $L$  (bases, $\\log_2$ scale)")
    axA.set_ylabel("Forward conservation  /  Backward recovery")
    axA.set_title(r"A.  Eigen Transition ($N=128$): Type Off $\Longleftrightarrow$ Genealogy On", loc="left", fontweight="bold", color=INK, pad=8)
    axA.legend(frameon=True, facecolor="#ffffff", edgecolor=LINE, fontsize=7.1, loc="center right")

    # Panel B: Multiplicative purifying selection across mutation rate mu (two-edged window effect)
    style_ax(axB, grid_axis="both")
    a3 = tf["arm3"]
    def get_a3(lsc, p):
        rows = sorted([r for r in a3 if r["landscape"] == lsc and abs(r["param"] - p) < 1e-9], key=lambda r: r["mu"])
        return (np.array([r["mu"] for r in rows]),
                np.array([r["g_read"] for r in rows]),
                np.array([r["g_read_se"] for r in rows]),
                np.array([r["conservation"] for r in rows]))

    mu_n, gn, gn_se, _ = get_a3("neutral", 0.0)
    mu_m, gm, gm_se, _ = get_a3("mult", 0.05)
    mu_s, gs, gs_se, cs = get_a3("mult", 0.3)

    axB.errorbar(mu_n, gn, yerr=gn_se, color=MUTE, ls="--", marker="o", ms=5.0, lw=1.8, capsize=2.5,
                 label="Neutral ($s = 0$)")
    axB.errorbar(mu_m, gm, yerr=gm_se, color=BLUE, ls="-.", marker="^", ms=5.0, lw=1.8, capsize=2.5,
                 label="Moderate purifying ($s = 0.05$)")
    axB.errorbar(mu_s, gs, yerr=gs_se, color=TEAL, ls="-", marker="s", ms=5.5, lw=2.2, capsize=2.5,
                 label="Strong purifying ($s = 0.30$)")

    axB.annotate("Pushed below unwritten edge\n(type kept 99.7%, tree unreadable)",
                 xy=(0.00055, gs[0] + 0.01), xytext=(0.0011, 0.54),
                 fontsize=7.4, fontweight="bold", color=RUST,
                 bbox=dict(boxstyle="round,pad=0.22", fc="#ffffff", ec=RUST, lw=0.65, alpha=0.95),
                 arrowprops=dict(arrowstyle="->", color=RUST, lw=1.0), zorder=7)
    axB.annotate("Coalescent compressed 21.6×:\npulled back inside window",
                 xy=(0.096, gs[-1] - 0.008), xytext=(0.011, 0.65),
                 fontsize=7.4, fontweight="bold", color=TEAL,
                 bbox=dict(boxstyle="round,pad=0.22", fc="#ffffff", ec=TEAL, lw=0.65, alpha=0.95),
                 arrowprops=dict(arrowstyle="->", color=TEAL, lw=1.0), zorder=7)

    axB.set_xscale("log")
    axB.set_xticks([0.0005, 0.002, 0.008, 0.03, 0.1])
    axB.get_xaxis().set_major_formatter(matplotlib.ticker.FormatStrFormatter("%.4g"))
    axB.set_ylim(0.28, 1.05)
    axB.set_xlabel(r"Per-site mutation rate  $\mu$  ($L = 128$, log scale)")
    axB.set_ylabel("Four-point genealogy recovery")
    axB.set_title("B.  Purifying Selection Acts on Both Window Edges", loc="left", fontweight="bold", color=INK, pad=8)
    axB.legend(frameon=True, facecolor="#ffffff", edgecolor=LINE, fontsize=7.5, loc="lower right")

    plt.tight_layout(w_pad=1.8)
    save_fig(fig, "p2_fig5_two_faces")


def main():
    make_p1_fig1()
    make_p1_fig2()
    make_p1_fig3()
    make_p2_fig2()
    make_p2_fig3()
    make_p2_fig4()
    make_p2_fig5()
    print(f"[PASS] Generated 7 v4 figures (PDF + PNG) in {OUT}")


if __name__ == "__main__":
    main()
