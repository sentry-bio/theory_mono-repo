#!/usr/bin/env python3
"""Generate Figure 1 for Paper II: The Single Distance Curve (Schematic).

One curve carries the whole paper: observable distance between two lineages plotted
against how long ago they split (true relatedness, log scale).
  1. Shallow end: held flat by homologous gene exchange inside cohesive species.
  2. Middle: the rising slope — the readable tree of life.
  3. Deep end: flattened again by overwriting (or, for viable form, early crowding).

Simplified to four clean callouts for maximum visual clarity.

Outputs:
  figures/theory/p2_theory_distance_curve.pdf
  figures/theory/p2_theory_distance_curve.png
"""
from __future__ import annotations

import pathlib
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT_DIR = ROOT / "figures" / "theory"
OUT_DIR.mkdir(parents=True, exist_ok=True)

plt.rcParams.update({
    "font.family": "DejaVu Sans",
    "font.size": 8.6,
    "axes.titlesize": 9.8,
    "axes.labelsize": 9.2,
    "xtick.labelsize": 8.2,
    "ytick.labelsize": 8.2,
    "axes.spines.top": False,
    "axes.spines.right": False,
    "axes.linewidth": 0.85,
    "pdf.fonttype": 42,
    "ps.fonttype": 42,
})

TEAL = "#0F766E"
TEAL_LIGHT = "#E6F4F1"
RUST = "#B4533C"
RUST_LIGHT = "#FAF0EC"
SLATE = "#475569"
SLATE_LIGHT = "#F1F5F9"
AMBER = "#B45309"
BLUE = "#1D4ED8"
INK = "#1E293B"
MUTE = "#64748B"


def kimura_filter(x: np.ndarray) -> np.ndarray:
    x = np.asarray(x, dtype=float)
    out = np.ones_like(x)
    nz = np.abs(x) > 1e-8
    out[nz] = x[nz] / np.expm1(x[nz])
    return out


def make_distance_curve() -> None:
    fig, ax = plt.subplots(figsize=(10.0, 4.95))

    t = np.logspace(-2.55, 3.35, 1400)
    t_freeze = 0.032
    t_deep = 240.0

    gate = 1.0 / (1.0 + (t_freeze / t) ** 5.0)
    dt = np.maximum(t - 0.65 * t_freeze, 0.0) * gate
    d_base = 0.022

    # 1. Pinned site (fixed preference)
    x_pin = 2.4
    p_pin = 1.0 / (1.0 + np.exp(-x_pin))
    plat_pin = 4.0 * p_pin * (1.0 - p_pin)
    rate_pin = 0.5 * (x_pin / np.tanh(x_pin / 2.0))
    y_pin = d_base + (plat_pin - d_base) * (1.0 - np.exp(-rate_pin * dt / 0.28))
    y_pin = np.where(t < t_freeze * 0.5, d_base, y_pin)

    # 2. Neutral single-clock DNA
    y_neut = d_base + (0.985 - d_base) * (1.0 - np.exp(-2.2 * dt))

    # 3. Schematic viable form / functional summary (early crowding)
    y_form = d_base + (0.61 - d_base) * (1.0 - np.exp(-4.2 * dt))

    # 4. Hero curve: mutually constrained pairs (multi-timescale relay)
    xs = np.linspace(0.0, 9.5, 400)
    rates = kimura_filter(xs)
    weights = np.exp(-0.14 * xs)
    weights /= np.trapezoid(weights, xs)
    mean_d = np.array([
        np.trapezoid(weights * (1.0 - np.exp(-rates * dti)), xs) for dti in dt
    ])
    y_active = d_base + (0.985 - d_base) * mean_d

    # Background zones
    ax.axvspan(t[0], t_freeze, color=SLATE_LIGHT, alpha=0.95, zorder=0)
    ax.axvspan(t_freeze, t_deep, color=TEAL_LIGHT, alpha=0.52, zorder=0)
    ax.axvspan(t_deep, t[-1], color=RUST_LIGHT, alpha=0.68, zorder=0)

    ax.axvline(t_freeze, color=SLATE, linestyle="--", linewidth=1.05, alpha=0.82, zorder=2)
    ax.axvline(t_deep, color=RUST, linestyle="--", linewidth=1.0, alpha=0.70, zorder=2)

    # Top zone titles
    ax.text(
        np.sqrt(t[0] * t_freeze), 1.09,
        "1. Shallow end\nHeld flat by gene exchange",
        ha="center", va="top", fontsize=8.3, fontweight="bold", color=SLATE,
        transform=ax.get_xaxis_transform()
    )
    ax.text(
        np.sqrt(t_freeze * t_deep), 1.09,
        "2. The rising slope — the readable tree of life\nEarlier splits look measurably more different than later ones",
        ha="center", va="top", fontsize=8.7, fontweight="bold", color=TEAL,
        transform=ax.get_xaxis_transform()
    )
    ax.text(
        np.sqrt(t_deep * t[-1]), 1.09,
        "3. Deep end\nFlattened by overwriting",
        ha="center", va="top", fontsize=8.3, fontweight="bold", color=RUST,
        transform=ax.get_xaxis_transform()
    )

    # Curves
    ax.plot(t, y_neut, color=MUTE, linestyle=":", linewidth=1.55, alpha=0.90, zorder=3)
    ax.plot(t, y_form, color=AMBER, linestyle="--", linewidth=1.8, alpha=0.92, zorder=4)
    ax.plot(t, y_pin, color=RUST, linestyle="-", linewidth=1.9, alpha=0.90, zorder=4)
    ax.plot(t, y_active, color=TEAL, linestyle="-", linewidth=3.2, zorder=6)

    idx_freeze = np.argmin(np.abs(t - t_freeze))
    ax.scatter([t_freeze], [y_active[idx_freeze]], s=54, facecolor="white",
               edgecolor=TEAL, linewidth=2.0, zorder=7)

    # Quiet direct curve tags (unboxed, lightweight)
    ax.text(0.0085, 0.068, "cohesive species", ha="center", va="bottom",
            fontsize=7.4, style="italic", color=SLATE, zorder=8)
    ax.text(0.32, 0.77, "neutral single clock", ha="right", va="center",
            fontsize=7.5, style="italic", color=MUTE, rotation=37, zorder=8)
    ax.text(9.0, 0.255, "pinned single site (lone G): flattens at once",
            ha="left", va="top", fontsize=7.6, color=RUST, zorder=8)

    # --- FOUR CLEAN CALLOUTS ---
    # Callout 1: Species (§2.2)
    ax.annotate(
        "Species: where the rise begins (§2.2)\nMismatch repair rejects divergent DNA\n(d₀ < 18.75%); crossing the tipping point sticks",
        xy=(t_freeze, 0.042),
        xytext=(0.0038, 0.49),
        ha="left", va="center", fontsize=7.65, color=INK, zorder=10,
        bbox=dict(boxstyle="round,pad=0.33", fc="white", ec=SLATE, lw=0.8, alpha=0.98),
        arrowprops=dict(arrowstyle="-|>", color=SLATE, lw=1.05, connectionstyle="arc3,rad=0.14")
    )

    # Callout 2: Sites (§2.1)
    ax.annotate(
        "Paired stems & cores (§2.1)\nRare crossings stick, building a clock relay\nthat keeps the curve rising across deep time",
        xy=(7.2, y_active[np.argmin(np.abs(t - 7.2))]),
        xytext=(13.0, 0.435),
        ha="left", va="center", fontsize=7.75, fontweight="bold", color=TEAL, zorder=10,
        bbox=dict(boxstyle="round,pad=0.31", fc="white", ec=TEAL, lw=1.1, alpha=0.99),
        arrowprops=dict(arrowstyle="-|>", color=TEAL, lw=1.35, connectionstyle="arc3,rad=0.15")
    )

    # Callout 3: Form conjecture (§2.3)
    ax.annotate(
        "Form conjecture (§2.3)\nFew workable designs: flattens early",
        xy=(0.80, y_form[np.argmin(np.abs(t - 0.80))]),
        xytext=(0.88, 0.73),
        ha="left", va="center", fontsize=7.45, color=AMBER, zorder=10,
        bbox=dict(boxstyle="round,pad=0.26", fc="white", ec=AMBER, lw=0.75, alpha=0.98),
        arrowprops=dict(arrowstyle="-|>", color=AMBER, lw=0.95, connectionstyle="arc3,rad=0.12")
    )

    # Callout 4: Readers (§2.4)
    ax.annotate(
        "", xy=(62.0, 0.835), xytext=(2.4, 0.835),
        arrowprops=dict(arrowstyle="<->", color=BLUE, lw=1.25), zorder=9
    )
    ax.text(
        12.2, 0.912,
        "Readers (§2.4): clade averaging &\nrate weighting extend the rising slope",
        ha="center", va="center", fontsize=7.45, color=BLUE, zorder=10,
        bbox=dict(boxstyle="round,pad=0.25", fc="white", ec=BLUE, lw=0.7, alpha=0.98)
    )

    # Axes styling
    ax.set_xscale("log")
    ax.set_xlim(t[0], t[-1])
    ax.set_ylim(-0.02, 1.04)
    ax.set_yticks([0.0, 0.25, 0.50, 0.75, 1.0])
    ax.set_yticklabels(["0\n(identical)", "0.25", "0.50", "0.75", "1.0\n(saturated)"])

    ax.set_xticks([0.009, 0.085, 0.85, 8.5, 85.0, 850.0])
    ax.set_xticklabels([
        "within\nspecies",
        "species /\ngenus",
        "family /\norder",
        "phylum",
        "domain",
        "erased\nhorizon"
    ])
    ax.minorticks_off()
    ax.set_xlabel("True relatedness: how long ago two lineages split  (shallow  ⟶  deep, schematic log scale)", labelpad=6, fontweight="bold", color=INK)
    ax.set_ylabel("Observable distance between two lineages\n(normalized to random / unrelated states)", labelpad=6, fontweight="bold", color=INK)
    ax.grid(axis="y", color="#CBD5E1", linewidth=0.45, alpha=0.6)

    plt.tight_layout(rect=[0.0, 0.0, 1.0, 0.90])

    pdf_path = OUT_DIR / "p2_theory_distance_curve.pdf"
    png_path = OUT_DIR / "p2_theory_distance_curve.png"
    fig.savefig(pdf_path, bbox_inches="tight")
    fig.savefig(png_path, dpi=240, bbox_inches="tight")
    plt.close(fig)
    print(f"Wrote {pdf_path} and {png_path}")


if __name__ == "__main__":
    make_distance_curve()
