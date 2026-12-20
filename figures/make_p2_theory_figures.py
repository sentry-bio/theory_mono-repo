#!/usr/bin/env python3
"""Theory figures for Paper II: single-site trade-off, epistatic vs. fixed-preference memory, and speciation landscape.

Every curve is an exact evaluation of a definition formalized in lean-closed-loop/ and lean-reading-ceiling/:
  Figure T1 (p2_theory_tradeoff):
    A. retentionInfoCurve  Psi(F) = F^4 (ln F)^2           (ConservationLaw.lean, Prop. 5.9 of Paper I)
       and exact 4-letter Jukes-Cantor quartet KL           (EqualInput.lean / QLetter.lean, Thm. 5.11)
    B. per-pair chronometer efficiency of Kimura-filtered classes, rho(s) = rho_0 * x/(e^x - 1)
       (Memory.pair_clock; SelectionRateTail.kimuraRate; geometric relay of MultiRateRecorder.lean)
    C. selWeightedExp under modularBgsEffectivePop          (ConservationLaw.lean, SelectionRateTail.lean)
  Figure T1b (p2_theory_memory):
    A. ancestral state retention across scaled time mu*t: fixed preference exp(-mu(K(x)+K(-x))t) <= e^{-2 mu t}
       vs. interacting pair exp(-2 mu x/(e^x - 1) t)        (Memory.letters_forget_schedule, Memory.pair_clock)
    B. post-substitution reversion probability across scaled time mu*t: fixed preference -> 1/(1 + e^{-x})
       vs. interacting pair 1/2 (1 - e^{-2 mu K(x) t}) < 1/2 and multi-site entrenchment
       (Memory.fixed_reversal, Memory.fixed_plateau, Memory.moving_reversal_lt_half)
  Figure T2 (p2_theory_landscape):
    A. quasiPotential U(d) = -2mu(d - d^2/2gamma) - r0 d0 (d + d0) e^{-d/d0}  (ConservationLaw.lean)
    B. equilibria d-, d+ of the divergence drift              (RelationalFreeze.lean)
    C. forward / reverse barriers and their Maxwell crossing  (ConservationLaw.lean)

Usage:  python3 figures/make_p2_theory_figures.py
Writes figures/theory/p2_theory_{tradeoff,memory,landscape}.{pdf,png}
"""
from __future__ import annotations

import math
import pathlib

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.colors import LinearSegmentedColormap
from matplotlib.gridspec import GridSpec
import numpy as np
from scipy import linalg, optimize

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / "figures" / "theory"
OUT.mkdir(parents=True, exist_ok=True)

plt.rcParams.update({
    "font.family": ["Helvetica Neue", "Helvetica", "Arial", "DejaVu Sans"],
    "mathtext.fontset": "stix",
    "pdf.fonttype": 42,
    "axes.linewidth": 0.8,
    "axes.edgecolor": "#7d8590",
    "xtick.color": "#3d444d",
    "ytick.color": "#3d444d",
    "xtick.labelsize": 8.3,
    "ytick.labelsize": 8.3,
    "axes.labelsize": 9.2,
    "axes.titlesize": 10.2,
})

INK, MUTE, GRID, LINE = "#1c2128", "#59636e", "#e5e2da", "#c9c3b6"
TEAL, TEAL_LT = "#0b6e68", "#d9ede9"
RUST, RUST_LT = "#b5452a", "#f4ded7"
AMBER, AMBER_LT = "#b87a14", "#f6ebd2"
BLUE, BLUE_LT = "#265985", "#dce8f2"
CLOCKS = LinearSegmentedColormap.from_list("clocks", [RUST, AMBER, TEAL, BLUE])


def style_ax(ax, grid_axis="both"):
    ax.set_facecolor("#ffffff")
    ax.spines["top"].set_visible(False)
    ax.spines["right"].set_visible(False)
    if grid_axis:
        ax.grid(True, axis=grid_axis, color=GRID, lw=0.6, zorder=0)
    ax.set_axisbelow(True)


def panel_title(ax, text):
    ax.set_title(text, loc="left", fontweight="bold", color=INK, pad=9)


def save(fig, stem):
    fig.savefig(OUT / f"{stem}.pdf", bbox_inches="tight")
    fig.savefig(OUT / f"{stem}.png", bbox_inches="tight", dpi=220)
    plt.close(fig)


# =============================================================================================
# Figure T1 -- the coherence--legibility trade-off and the deep-edge organ
# =============================================================================================
PSI_MAX = 1.0 / (4.0 * math.e ** 2)
F_STAR = math.exp(-0.5)


def psi(F):
    F = np.asarray(F, dtype=float)
    return F ** 4 * np.log(F) ** 2


def quartet_kl_rival_norm(F_grid, tau_over_t=0.02, q=4):
    """Exact 4-letter Jukes-Cantor quartet topology KL(P_{(12|34)} || P_{(13|24)}), normalized to peak 1.0."""
    out = np.zeros_like(F_grid, dtype=float)
    for idx, f_val in enumerate(F_grid):
        if f_val <= 1e-12 or f_val >= 1.0 - 1e-12:
            out[idx] = 0.0
            continue
        rt = -math.log(float(f_val))
        rtau = rt * tau_over_t
        ep = math.exp(-rt)
        ei = math.exp(-rtau)
        sp, dp = (1.0 + (q - 1.0) * ep) / q, (1.0 - ep) / q
        si, di = (1.0 + (q - 1.0) * ei) / q, (1.0 - ei) / q
        Pp = np.full((q, q), dp); np.fill_diagonal(Pp, sp)
        Pi = np.full((q, q), di); np.fill_diagonal(Pi, si)
        A = Pp[:, :, None] * Pp[:, None, :]
        P_true = np.einsum("uab,uv,vcd->abcd", A, Pi, A) / q
        P_riv = np.transpose(P_true, (0, 2, 1, 3))
        pt = P_true.ravel()
        pr = P_riv.ravel()
        m = pt > 0
        out[idx] = float(np.sum(pt[m] * np.log(pt[m] / np.maximum(pr[m], 1e-300))))
    mx = float(np.max(out))
    return out / mx if mx > 0 else out


def kimura(x):
    """Kimura slow-valley factor K(-x) = x / (e^x - 1) for x >= 0."""
    x = np.asarray(x, dtype=float)
    return np.where(x == 0, 1.0, x / np.expm1(np.where(x == 0, 1.0, x)))


def kimura_fwd(x):
    """Kimura fixation factor K(x) = x / (1 - e^{-x}) for arbitrary x."""
    x = np.asarray(x, dtype=float)
    return np.where(np.abs(x) < 1e-12, 1.0, -x / np.expm1(-np.where(np.abs(x) < 1e-12, 1.0, x)))


def efficiency(rho, t):
    """Chronometer efficiency of one site: t^2 I / max = Psi(e^{-rho t}) / Psi_max = (u e^{1-u})^2, u = 2 rho t."""
    u = 2.0 * rho * t
    return (u * np.exp(1.0 - u)) ** 2


def figure_tradeoff():
    fig = plt.figure(figsize=(11.8, 7.3))
    gs = GridSpec(2, 2, figure=fig, width_ratios=[1.18, 1.0], height_ratios=[1, 1], wspace=0.24, hspace=0.46)
    axA = fig.add_subplot(gs[:, 0])
    axB = fig.add_subplot(gs[0, 1])
    axC = fig.add_subplot(gs[1, 1])

    xs = np.arange(0, 11)              # scaled interaction strength x = 2 N_e s of eleven pair classes
    rates = kimura(xs)                 # rates in units of neutral forgetting rate rho_0
    t0 = 1.0 / (2.0 * rates[5])        # depth at which class 2N_e s = 5 sits on the contrast crest
    cols = [CLOCKS(i / (len(xs) - 1)) for i in range(len(xs))]

    # ---------------- Panel A: the single-site trade-off ----------------
    style_ax(axA)
    F_ero = np.linspace(1e-4, F_STAR, 400)
    F_par = np.linspace(F_STAR, 1.0, 400)
    F_ml = np.concatenate([np.linspace(1e-4, 0.88, 180), np.linspace(0.88, 1.0 - 1e-5, 260)])
    kl_ml = quartet_kl_rival_norm(F_ml, tau_over_t=0.02, q=4)
    F_ml_peak = float(F_ml[int(np.argmax(kl_ml))])

    axA.fill_between(F_ero, 0, psi(F_ero) / PSI_MAX, color=RUST_LT, alpha=0.55, lw=0, zorder=1)
    axA.fill_between(F_par, 0, psi(F_par) / PSI_MAX, color=TEAL_LT, alpha=0.85, lw=0, zorder=1)
    axA.plot(F_ero, psi(F_ero) / PSI_MAX, color=RUST, lw=2.0, ls=(0, (4, 2)), zorder=3)
    axA.plot(F_par, psi(F_par) / PSI_MAX, color=TEAL, lw=3.0, zorder=3)
    axA.plot(F_ml, kl_ml, color=BLUE, lw=1.65, ls=(0, (1.5, 1.8)), alpha=0.92, zorder=4)
    axA.plot([F_STAR], [1.0], "o", ms=8.5, mfc="#ffffff", mec=INK, mew=1.8, zorder=6)
    axA.plot([F_ml_peak], [1.0], "s", ms=6.2, mfc="#ffffff", mec=BLUE, mew=1.5, zorder=6)

    axA.text(0.47, 0.51, "Overwritten", fontsize=8.6, color=RUST, fontweight="bold", ha="center", va="center")
    axA.text(0.47, 0.455, "changed so often that\nthe split is written over", fontsize=7.1, color=RUST,
             ha="center", va="top")
    axA.text(0.712, 0.36, "Contrast Pareto frontier", fontsize=8.0, color=TEAL, fontweight="bold", ha="center", va="center")
    axA.text(0.712, 0.31, "above a reader's crest,\nfurther conservation\ncosts historical signal",
             fontsize=7.0, color=TEAL, ha="center", va="top", style="italic")
    axA.annotate(r"Pairwise contrast crest" + "\n" + r"$F^{*}=e^{-1/2}\approx0.61$ ($\rho^{*}=1/2t$)",
                 xy=(F_STAR, 1.0), xytext=(0.545, 1.135), fontsize=7.4, color=INK, ha="center", va="center",
                 arrowprops=dict(arrowstyle="-|>", color=INK, lw=0.9, mutation_scale=8.5, shrinkB=6))
    axA.annotate("Likelihood crest ($\\tau/t=0.02$)\n$F^{*}_{\\mathrm{ML}}\\approx0.94$ (rRNA / core)",
                 xy=(F_ml_peak, 1.0), xytext=(0.855, 1.135), fontsize=7.3, color=BLUE, ha="center", va="center",
                 arrowprops=dict(arrowstyle="-|>", color=BLUE, lw=0.85, mutation_scale=8, shrinkB=5))

    F_sites = np.exp(-rates * t0)
    axA.scatter(F_sites, psi(F_sites) / PSI_MAX, s=46, c=cols, edgecolors="#ffffff", linewidths=0.9, zorder=7)
    axA.annotate("fast / unconstrained sites:\nalready erased", xy=(F_sites[1], 0.012),
                 xytext=(0.175, 0.60), fontsize=7.2, color=RUST, ha="center", va="center",
                 arrowprops=dict(arrowstyle="-", color=RUST, lw=0.75, shrinkA=1, shrinkB=5))
    axA.annotate("paired rRNA / catalytic core (90\u201399% kept):\nmuted in unweighted contrast, peak under\nlikelihood; at $F=1$ (stasis) both hit $0$.",
                 xy=(F_sites[8], psi(F_sites[8]) / PSI_MAX + 0.01), xytext=(0.655, 0.115), fontsize=6.9,
                 color=BLUE, ha="center", va="center",
                 arrowprops=dict(arrowstyle="-", color=BLUE, lw=0.75, shrinkA=1, shrinkB=5))

    axA.text(0.028, 0.968, r"$t^{2}\,I \;=\; \tau^{2}\,F^{4}(\ln F)^{2}$", transform=axA.transAxes,
             fontsize=11.6, color=INK, va="top",
             bbox=dict(boxstyle="round,pad=0.36", fc="#ffffff", ec=LINE, lw=0.8))
    axA.text(0.028, 0.872, "solid: pairwise contrast (11 classes\nat $t_0$)  \u00b7  dotted: 4-letter likelihood",
             transform=axA.transAxes, fontsize=6.8, color=MUTE, va="top")

    axA.set_xlim(0, 1.0)
    axA.set_ylim(0, 1.22)
    axA.set_xlabel(r"Present coherence  $F=e^{-\rho t}$" + "\n(correlation a site keeps with its ancestor across depth $t$)")
    axA.set_ylabel("Historical legibility of a split at depth $t$\n" + r"($t^{2}I$, as a fraction of the best any single site can carry)")
    top = axA.secondary_xaxis("top", functions=(lambda F: -np.log(np.clip(F, 1e-9, 1)), lambda r: np.exp(-r)))
    top.set_xticks([4, 2, 1, 0.5, 0.25, 0])
    top.set_xticklabels(["4", "2", "1", "0.5", "0.25", "0"])
    top.tick_params(labelsize=7.6, colors=MUTE)
    top.set_xlabel(r"expected turnover across the depth, $\rho t$", fontsize=8.0, color=MUTE, labelpad=4)
    panel_title(axA, "A.  Writing versus erasing in a single site")
    axA.title.set_position((0, 1.0))
    axA.title.set_y(1.105)

    # ---------------- Panel B: a relay of clocks ----------------
    style_ax(axB)
    t = np.logspace(-1.4, 3.6, 900)
    E = np.array([efficiency(r, t) for r in rates])
    for k in range(len(xs)):
        axB.fill_between(t, 0, E[k], color=cols[k], alpha=0.07, lw=0, zorder=1)
        axB.plot(t, E[k], color=cols[k], lw=1.0, alpha=0.9, zorder=2)
    axB.plot(t, E.max(axis=0), color=INK, lw=2.0, zorder=4)
    axB.plot(t, E[0], color=RUST, lw=2.2, ls=(0, (4, 2)), zorder=5)
    axB.axvline(t0, color=MUTE, lw=0.9, ls=":", zorder=3)
    axB.text(t0 * 1.12, 1.16, "$t_0$", fontsize=8.0, color=MUTE, va="center")
    for k in range(len(xs)):
        axB.text(1.0 / (2.0 * rates[k]), 1.025, f"{k}", fontsize=6.6, color=cols[k],
                 ha="center", va="bottom", fontweight="bold")
    axB.text(0.06, 1.045, "$2N_es=$", fontsize=6.9, color=MUTE, ha="left", va="bottom")
    pill = dict(boxstyle="round,pad=0.16", fc="#ffffff", ec="none", alpha=0.82)
    axB.text(0.55, 0.14, "unconstrained /\nfixed-pref.", fontsize=6.4, color=RUST, ha="center", va="center", style="italic", bbox=pill, zorder=6)
    axB.text(16.0, 0.14, "moderately\ncoupled", fontsize=6.5, color=TEAL, ha="center", va="center", style="italic", bbox=pill, zorder=6)
    axB.text(520.0, 0.14, "rRNA stems /\ncatalytic core", fontsize=6.5, color=BLUE, ha="center", va="center", style="italic", bbox=pill, zorder=6)
    axB.plot([], [], color=RUST, lw=2.2, ls=(0, (4, 2)), label="neutral or fixed-preference genome: one shallow band")
    axB.plot([], [], color=INK, lw=2.0, label="mutually constrained pairs (Kimura filter): multi-scale relay")
    axB.legend(loc="upper left", bbox_to_anchor=(0.0, 1.0), frameon=True, facecolor="#ffffff", edgecolor=LINE,
               fontsize=6.65, handlelength=2.2, borderpad=0.36)
    axB.set_xscale("log")
    axB.set_xlim(t[0], t[-1])
    axB.set_ylim(0, 1.56)
    axB.set_yticks([0, 0.25, 0.5, 0.75, 1.0])
    axB.set_xlabel(r"Depth of the split  $t$  (neutral clock units $\rho_0^{-1}$, log scale)")
    axB.set_ylabel("Legibility per site\n(fraction of best)")
    panel_title(axB, "B.  Interacting constraints turn one clock into a relay")

    # ---------------- Panel C: modular recombination rescues deep time ----------------
    style_ax(axC)
    Nsb0 = 10.0                       # N_0 * sbar of an unlinked genome (illustrative)
    cost = 2.0                        # kappa_0 * mu * ell_b: drag of one linkage block
    gwt = lambda nes: 2 * nes / (1 + 4 * nes)
    Lr = np.logspace(-1, 7, 600)      # genome length in units of the linkage-block length ell_b
    axC.axhline(0.5, color=INK, lw=1.0, ls="--", zorder=2)
    axC.text(1.3e-1, 0.515, r"every-reader $\sqrt{L}$ ceiling for independent sites/pairs (exponent $1/2$)", fontsize=7.0, color=INK, va="bottom")
    for nb, shade in [(1, "#8a929b"), (1e2, "#a3aab2"), (1e4, "#bcc2c8")]:
        axC.plot(Lr, gwt(Nsb0 * np.exp(-cost * Lr / nb)), color=shade, lw=1.8, zorder=3)
    axC.text(2.4, 0.255, "1 block\n(mitochondria,\nendosymbionts)", fontsize=6.6, color="#59636e", ha="left", va="center")
    axC.text(2.3e2, 0.24, "$10^2$ blocks", fontsize=6.8, color="#6f7780", ha="left", va="center")
    axC.text(2.3e4, 0.24, "$10^4$ blocks", fontsize=6.8, color="#6f7780", ha="left", va="center")
    plateau = gwt(Nsb0 * math.exp(-cost))
    axC.plot(Lr, np.full_like(Lr, plateau), color=TEAL, lw=2.6, zorder=4)
    axC.text(9.0e6, plateau - 0.022, "modular recombination ($n_b=L/\\ell_b$):\nbounded blocks hold $N_e$ & exponent fixed",
             fontsize=6.8, color=TEAL, fontweight="bold", ha="right", va="top")
    axC.text(1.4e5, 0.145, "fixed linked blocks:\nbackground selection\nerodes $N_e$, collapsing\ndeep reading to $\\ln L$",
             fontsize=6.9, color="#59636e", ha="left", va="center", style="italic")
    axC.set_xscale("log")
    axC.set_xlim(Lr[0], Lr[-1])
    axC.set_ylim(-0.02, 0.58)
    axC.set_xlabel(r"Genome length  $L$  (in units of a linkage block $\ell_b$, log scale)")
    axC.set_ylabel("Deep-time reading exponent\n" + r"$\gamma$ in $t^{*}\propto L_{\mathrm{pairs}}^{\gamma}$ (rate-weighted)")
    panel_title(axC, "C.  Modular recombination keeps the relay running")

    save(fig, "p2_theory_tradeoff")


def _q4_pair_return_curve(x_val, tau_grid):
    """Exact 16-state 4-letter coupled-pair Markov chain P(site 1 shows ancestral letter A at time t | mutated A->C at t=0)."""
    q = 4
    Q = np.zeros((q * q, q * q), dtype=float)
    Kx = float(kimura_fwd(x_val))
    Kmx = float(kimura_fwd(-x_val))
    for i in range(q):
        for j in range(q):
            s = q * i + j
            fit_s = x_val if i == j else 0.0
            for ip in range(q):
                if ip != i:
                    fit_r = x_val if ip == j else 0.0
                    d = fit_r - fit_s
                    rate = (1.0 / (q - 1.0)) * (Kx if d > 0 else (Kmx if d < 0 else 1.0))
                    Q[s, q * ip + j] = rate
            for jp in range(q):
                if jp != j:
                    fit_r = x_val if i == jp else 0.0
                    d = fit_r - fit_s
                    rate = (1.0 / (q - 1.0)) * (Kx if d > 0 else (Kmx if d < 0 else 1.0))
                    Q[s, q * i + jp] = rate
            Q[s, s] = -np.sum(Q[s, :])
    # Start in mismatched state (1, 0) [site 1 mutated from 0 to 1 while partner site 2 is still 0]
    s0 = q * 1 + 0
    anc_mask = np.array([1.0 if (idx // q) == 0 else 0.0 for idx in range(q * q)])
    vals, vecs = linalg.eig(Q)
    vecs_inv = linalg.inv(vecs)
    row0 = vecs[s0, :]
    col_anc = vecs_inv @ anc_mask
    weights = row0 * col_anc
    out = np.real(np.exp(np.outer(tau_grid, vals)) @ weights)
    return np.clip(out, 0.0, 1.0)


def figure_memory():
    """Dedicated 2-panel Figure for Section 2.3: fixed-preference erasure vs. mutually constrained pair memory & reversals."""
    fig, (axA, axB) = plt.subplots(1, 2, figsize=(11.8, 4.45))
    fig.subplots_adjust(wspace=0.24)

    # ---------------- Panel A: Ancestral memory decay across time ----------------
    style_ax(axA)
    tau = np.logspace(-2.0, 4.2, 750)   # scaled time mu * t

    # Neutral two-letter site: e^{-2 mu t}
    axA.plot(tau, np.exp(-2.0 * tau), color=INK, lw=1.9, ls="--", zorder=4,
             label=r"neutral ($2N_e s = 0$): $e^{-2\mu t}$")

    # Fixed preferences: exp(-mu (K(x) + K(-x)) t) -- forgets FASTER than neutral!
    for xv, ls, al, lbl in [
        (3.0, (0, (3.5, 2)), 0.85, r"fixed pref. ($2N_e s = 3$): faster erasure"),
        (6.0, "-", 1.0, r"fixed pref. ($2N_e s = 6$): $\leq e^{-2\mu t}$"),
    ]:
        rate_fp = float(kimura_fwd(xv) + kimura_fwd(-xv))
        axA.plot(tau, np.exp(-rate_fp * tau), color=RUST, lw=2.1 if xv == 6 else 1.5, ls=ls, alpha=al, zorder=5, label=lbl)

    # Interacting 2-letter pairs (Memory.pair_clock): exp(-2 mu x/(e^x - 1) t) -- remembers EXPONENTIALLY longer!
    for xv, col, lw in [(2.0, AMBER, 1.8), (5.0, TEAL, 2.3), (8.0, BLUE, 2.5)]:
        rho_p = 2.0 * float(kimura(xv))
        axA.plot(tau, np.exp(-rho_p * tau), color=col, lw=lw, zorder=6,
                 label=rf"coupled pair ($2N_e s = {int(xv)}$): $2\mu\,x/(e^x-1)$")

    axA.fill_between(tau, 0, np.exp(-2.0 * tau), color=RUST_LT, alpha=0.35, lw=0, zorder=1)
    axA.annotate("fixed preferences\npush decay LEFT\n($K(x)+K(-x)\\geq 2$)",
                 xy=(0.17, math.exp(-float(kimura_fwd(6.0) + kimura_fwd(-6.0)) * 0.17)),
                 xytext=(0.013, 0.22), fontsize=6.9, color=RUST, fontweight="bold",
                 arrowprops=dict(arrowstyle="-|>", color=RUST, lw=0.85, mutation_scale=8))
    axA.annotate("mutual constraint\nstretches memory\nexponentially",
                 xy=(130.0, math.exp(-2.0 * float(kimura(8.0)) * 130.0)),
                 xytext=(360.0, 0.34), fontsize=6.9, color=BLUE, fontweight="bold",
                 arrowprops=dict(arrowstyle="-|>", color=BLUE, lw=0.85, mutation_scale=8))

    axA.set_xscale("log")
    axA.set_xlim(tau[0], tau[-1])
    axA.set_ylim(-0.02, 1.05)
    axA.set_xlabel(r"Elapsed evolutionary time  $\mu t$  (expected neutral mutations per site, log scale)")
    axA.set_ylabel("Retained ancestral difference\n(total-variation / slow-mode survival)")
    axA.legend(loc="upper right", bbox_to_anchor=(0.995, 0.99), frameon=True, facecolor="#ffffff",
               edgecolor=LINE, fontsize=6.15, handlelength=1.9, borderpad=0.30)
    panel_title(axA, "A.  A fixed preference forgets; an interacting pair remembers")

    # ---------------- Panel B: Reversion trajectory after a substitution ----------------
    style_ax(axB)
    tau_b = np.logspace(-2.2, 3.2, 600)
    x_demo = 4.0
    Kx = float(kimura_fwd(x_demo))
    Kmx = float(kimura_fwd(-x_demo))
    plat_fp = 1.0 / (1.0 + math.exp(-x_demo))

    # Fixed preference (2-letter, Memory.fixed_reversal) at 2N_e s = 4
    rev_fp = plat_fp * (1.0 - np.exp(-(Kx + Kmx) * tau_b))
    # Neutral (2-letter, 2N_e s = 0)
    rev_neu = 0.5 * (1.0 - np.exp(-2.0 * tau_b))
    # Interacting 2-letter pair (Memory.moving_reversal_lt_half) at 2N_e s = 4
    rev_pair2 = 0.5 * (1.0 - np.exp(-2.0 * Kx * tau_b))
    # Interacting 4-letter DNA pair at 2N_e s = 4
    rev_pair4 = _q4_pair_return_curve(x_demo, tau_b)

    axB.axhspan(0.5, 1.04, color=RUST_LT, alpha=0.32, lw=0, zorder=0)
    axB.axhspan(0.0, 0.5, color=TEAL_LT, alpha=0.42, lw=0, zorder=0)
    axB.axhline(0.5, color=INK, lw=1.0, ls="--", zorder=2)

    axB.plot(tau_b, rev_fp, color=RUST, lw=2.5, zorder=6,
             label=r"fixed pref. ($2N_e s=4$): $\to (1+e^{-x})^{-1}=0.98$")
    axB.plot(tau_b, rev_neu, color=MUTE, lw=1.5, ls="--", zorder=4,
             label=r"neutral ($2N_e s=0$): $(1-e^{-2\mu t})/2$")
    axB.plot(tau_b, rev_pair2, color=TEAL, lw=2.2, zorder=5,
             label=r"coupled 2-letter ($2N_e s=4$): $< 1/2$")
    axB.plot(tau_b, rev_pair4, color=BLUE, lw=2.4, ls="-.", zorder=6,
             label=r"coupled 4-letter ($2N_e s=4$): declines as pair drifts")

    axB.text(12.0, 0.85, "Fixed preference snaps back\nfaster than neutral ($\\to 1/(1+e^{-2N_es})$)",
             fontsize=6.9, color=RUST, fontweight="bold", ha="center", va="center")
    axB.text(110.0, 0.375, "Mutual constraint:\nlevels off $< 1/2$, then declines\nas adapted pair drifts ($q=4$)",
             fontsize=6.75, color=BLUE, fontweight="bold", ha="center", va="center")
    axB.text(1.3e3, 0.515, "1/2 ceiling (2-letter pair)", fontsize=6.5, color=INK, ha="right", va="bottom")

    axB.set_xscale("log")
    axB.set_xlim(tau_b[0], tau_b[-1])
    axB.set_ylim(0.0, 1.04)
    axB.set_yticks([0, 0.25, 0.5, 0.75, 1.0])
    axB.set_xlabel(r"Time since substitution  $\mu t$  (expected neutral mutations per site, log scale)")
    axB.set_ylabel("Probability ancestral letter has returned")
    axB.legend(loc="lower right", bbox_to_anchor=(0.995, 0.015), frameon=True, facecolor="#ffffff",
               edgecolor=LINE, fontsize=6.1, handlelength=1.9, borderpad=0.28)
    panel_title(axB, "B.  Reversals reveal whether a site answers to a target or a partner")

    save(fig, "p2_theory_memory")


# =============================================================================================
# Figure T2 -- the shallow-edge organ: speciation as a freeze in an active landscape
# =============================================================================================
# Divergence tolerance of homologous exchange, from the log10-linear slopes compiled by Fraser et al. (2007):
# d0 = 1 / (slope ln 10) with slopes 25.7 (E. coli), 19.8 (pooled), 17.9 (S. pneumoniae) per unit divergence.
GAMMA, D0, MU = 0.75, 0.022, 1.0
D0_RANGE = (0.017, 0.024)
K_WEAK, K_STRONG = 2.5, 12.0


def drift(r0, d, d0=D0):
    return 2 * MU * (1 - d / GAMMA) - r0 * d * np.exp(-d / d0)


def U(r0, d, d0=D0):
    return -2 * MU * (d - d * d / (2 * GAMMA)) - r0 * d0 * (d + d0) * np.exp(-d / d0)


def crit_points(d0=D0):
    s = math.sqrt(GAMMA * (GAMMA - 4 * d0))
    return 0.5 * (GAMMA - s), 0.5 * (GAMMA + s)


def r_crit_of(d0=D0):
    d_lo, _ = crit_points(d0)
    return 2 * MU / (d_lo * math.exp(-d_lo / d0) / (1 - d_lo / GAMMA))


def equilibria(r0, d0=D0):
    d_lo, d_hi = crit_points(d0)
    f = lambda d: drift(r0, d, d0)
    # d_tree lies within exp(-GAMMA/d0) of saturation; iterate on s = 1 - d/GAMMA to avoid cancellation
    s = 1e-3
    for _ in range(200):
        dt = GAMMA * (1 - s)
        s = r0 * dt * math.exp(-dt / d0) / (2 * MU)
    return (optimize.brentq(f, 1e-12, d_lo), optimize.brentq(f, d_lo, d_hi), GAMMA * (1 - s))


RC = r_crit_of()
R_MAX = optimize.brentq(lambda r: U(r, equilibria(r)[2]) - U(r, equilibria(r)[0]), 1.05 * RC, 50 * RC)

ANI_TICKS = [100, 99, 97, 95, 90, 85, 75, 50, 25]
fwd_sqrt = lambda d: np.sqrt(np.clip(d, 0, None))
inv_sqrt = lambda s: np.asarray(s) ** 2


def ani_axis(ax, label=True):
    ax.set_xscale("function", functions=(fwd_sqrt, inv_sqrt))
    ax.set_xlim(0, GAMMA)
    ax.set_xticks([1 - a / 100 for a in ANI_TICKS])
    ax.set_xticklabels([f"{a}" for a in ANI_TICKS])
    if label:
        ax.set_xlabel("Pairwise nucleotide identity between two genomes, ANI (%)  (square-root scale in divergence)")


def figure_landscape():
    fig = plt.figure(figsize=(11.8, 7.3))
    gs = GridSpec(2, 2, figure=fig, width_ratios=[1.18, 1.0], height_ratios=[1, 1], wspace=0.24, hspace=0.46)
    axA = fig.add_subplot(gs[:, 0])
    axB = fig.add_subplot(gs[0, 1])
    axC = fig.add_subplot(gs[1, 1])

    # ---------------- Panel A: the potential landscape ----------------
    style_ax(axA, grid_axis="y")
    d = np.linspace(1e-5, GAMMA, 3000)
    cases = [(K_WEAK, AMBER, None), (R_MAX / RC, INK, None), (K_STRONG, TEAL, None)]
    axA.axhline(0, color=LINE, lw=0.9, zorder=1)
    for k, col, lbl in cases:
        r0 = k * RC
        ds, dp, dt = equilibria(r0)
        ref = U(r0, dt)
        axA.plot(d, U(r0, d) - ref, color=col, lw=2.3 if col != INK else 1.9,
                 ls="-" if col != INK else (0, (5, 2)), zorder=4, label=lbl)
        axA.plot([ds], [U(r0, ds) - ref], "o", ms=10, mfc=col, mec="#ffffff", mew=1.2, zorder=7)
        axA.plot([dp], [U(r0, dp) - ref], marker="^", ms=6.5, mfc="#ffffff", mec=col, mew=1.4, zorder=6)
    axA.plot([GAMMA * 0.997], [0], "o", ms=10, mfc=MUTE, mec="#ffffff", mew=1.2, zorder=7, clip_on=False)

    # barrier annotations on the strong-exchange curve
    r0 = K_STRONG * RC
    ds, dp, dt = equilibria(r0)
    u_ds, u_dp = U(r0, ds) - U(r0, dt), U(r0, dp) - U(r0, dt)
    axA.annotate("", xy=(dp, u_dp), xytext=(dp, u_ds),
                 arrowprops=dict(arrowstyle="<->", color=TEAL, lw=1.2, shrinkA=0, shrinkB=0))
    axA.plot([ds, dp], [u_ds, u_ds], color=TEAL, lw=0.6, ls=":")
    axA.text(dp * 0.93, -0.22, r"$\Delta U_{\mathrm{fwd}}$" + "\ncost of\nsplitting\na species",
             fontsize=7.6, color=TEAL, va="center", ha="right")

    # direct labels for the three exchange regimes
    lbl_style = dict(fontsize=7.4, ha="left", va="center")
    axA.text(0.0004, 0.355, "weak exchange\n" + r"($r_0=2.5\,r_{\mathrm{crit}}$):" + "\nmetastable", color=AMBER,
             fontweight="bold", **lbl_style)
    axA.text(0.0004, 0.175, "Maxwell point\n" + rf"($r_0\approx{R_MAX / RC:.1f}\,r_{{\mathrm{{crit}}}}$):" + "\nwells level", color=INK,
             fontweight="bold", **lbl_style)
    axA.text(0.0004, -0.775, r"strong exchange ($r_0=12\,r_{\mathrm{crit}}$):" + "\nspecies is the deeper well", color=TEAL,
             fontweight="bold", **lbl_style)
    axA.annotate("", xy=(0.45, u_dp), xytext=(0.45, 0.0),
                 arrowprops=dict(arrowstyle="<->", color=MUTE, lw=1.0, shrinkA=0, shrinkB=0))
    axA.plot([dp, 0.45], [u_dp, u_dp], color=MUTE, lw=0.6, ls=":")
    axA.text(0.47, 0.25, r"$\Delta U_{\mathrm{rev}}$: cost of re-merging" + "\ndiverged lineages", fontsize=7.4,
             color=MUTE, va="center", ha="left")

    # region labels
    for x, head, sub in [(0.0062, "cohesive\nspecies", "gene flow\npulls back"),
                         (0.115, "tipping\npoint $d_+$", "a one-way gate"),
                         (0.60, "separate\nlineages", "exchange is rejected;\ndivergence runs on")]:
        axA.text(x, 0.82, head, fontsize=8.4, fontweight="bold", color=INK, ha="center", va="center")
        axA.text(x, 0.69, sub, fontsize=7.2, color=MUTE, ha="center", va="center")

    # inset: very tolerant exchange, one bowl
    ins = axA.inset_axes([0.585, 0.06, 0.39, 0.21])
    ins.set_facecolor("#fbfaf7")
    for sp in ins.spines.values():
        sp.set_color(LINE)
    d0s = 0.25
    for k, col in [(0.4, AMBER), (1.6, MUTE), (6.0, TEAL)]:
        uu = U(k * RC, d, d0s)
        i = int(np.argmin(uu))
        ins.plot(d, uu - uu[i], color=col, lw=1.6)
        ins.plot([d[i]], [0], "o", ms=5.5, mfc=col, mec="#ffffff", mew=0.8)
    ins.set_xscale("function", functions=(fwd_sqrt, inv_sqrt))
    ins.set_xlim(0, GAMMA)
    ins.set_ylim(-0.04, 0.55)
    ins.set_xticks([1 - a / 100 for a in [100, 95, 75, 25]])
    ins.set_xticklabels(["100", "95", "75", "25"], fontsize=6.6)
    ins.set_yticks([])
    ins.set_title("Very tolerant exchange ($d_0 \\geq 18.75\\%$):\none bowl, no barrier, no discrete species",
                  fontsize=7.0, color=INK, loc="left", pad=3)

    ani_axis(axA)
    axA.set_ylim(-0.86, 1.08)
    axA.set_ylabel("Potential $U(d)$ relative to the diverged-lineage well\n(units of the mutation rate)")
    axA.text(0.985, 0.988, r"$\dot d=-U'(d)$,  " + r"$U(d)=-2\mu\!\left(d-\frac{d^{2}}{2\gamma_4}\right)-r_0d_0(d+d_0)\,e^{-d/d_0}$",
             transform=axA.transAxes, fontsize=9.0, color=INK, ha="right", va="top",
             bbox=dict(boxstyle="round,pad=0.4", fc="#ffffff", ec=LINE, lw=0.8))
    panel_title(axA, "A.  Speciation is a freeze in a landscape the cell shapes itself")
    axA.title.set_y(1.02)

    # ---------------- Panel B: the phase diagram ----------------
    style_ax(axB)
    ks = np.concatenate([np.linspace(1.0005, 2, 200), np.linspace(2, 12.5, 400)])
    axB.axvspan(0, 1, color=AMBER_LT, alpha=0.6, lw=0, zorder=0)
    axB.axvspan(1, R_MAX / RC, color="#f3f1ec", alpha=1.0, lw=0, zorder=0)
    axB.axvspan(R_MAX / RC, 12.5, color=TEAL_LT, alpha=0.55, lw=0, zorder=0)
    axB.axhspan(90, 98, color=BLUE_LT, alpha=0.55, lw=0, zorder=0)
    axB.text(12.3, 92.9, "observed bacterial gene-flow\nboundaries (90–98% ANI)", fontsize=6.8, color=BLUE, ha="right",
             va="bottom", style="italic")
    for d0a, va, dy in ((D0_RANGE[0], "bottom", 0.2), (D0_RANGE[1], "top", -0.35)):
        rca = r_crit_of(d0a)
        dp_a = [equilibria(k * rca, d0a)[1] for k in ks]
        axB.plot(ks, [100 * (1 - x) for x in dp_a], color=MUTE, lw=0.9, ls=":", zorder=2)
        axB.text(12.35, 100 * (1 - dp_a[-1]) + dy, f"$d_0={100 * d0a:.1f}\\%$", fontsize=6.6, color=MUTE, ha="right", va=va)
    eqs = np.array([equilibria(k * RC) for k in ks])
    axB.plot(ks, 100 * (1 - eqs[:, 0]), color=TEAL, lw=2.2, zorder=4)
    axB.plot(ks, 100 * (1 - eqs[:, 1]), color=RUST, lw=2.0, ls="--", zorder=4)
    axB.text(7.2, 98.9, "within-species identity ($1-d_-$)", fontsize=7.0, color=TEAL, fontweight="bold", va="center")
    axB.text(2.5, 88.6, "tipping point ($1-d_+$)", fontsize=7.0, color=RUST, fontweight="bold", va="center")
    axB.axvline(R_MAX / RC, color=INK, lw=1.0, ls=(0, (5, 2)), zorder=3)
    d_lo, _ = crit_points()
    axB.plot([1.0], [100 * (1 - d_lo)], "o", ms=5.5, color=INK, zorder=5)
    axB.text(0.50, 86.2, "clonal:\nno co-\nhesive\nspecies", fontsize=5.8, color="#7a5108",
             ha="center", va="center")
    axB.text(4.4, 95.6, "metastable\nspecies", fontsize=7.2, color=INK, ha="center", va="center", fontweight="bold")
    axB.text(9.5, 96.2, "species are the\nglobal ground state", fontsize=7.2, color=TEAL, ha="center", va="center",
             fontweight="bold")
    axB.text(R_MAX / RC - 0.12, 83.4, "Maxwell point", fontsize=6.9, color=INK, va="bottom", ha="right", rotation=90)
    axB.annotate(f"onset {100 * (1 - d_lo):.1f}%", xy=(1.0, 100 * (1 - d_lo)), xytext=(1.75, 98.45),
                 fontsize=6.8, color=INK, ha="left", va="center",
                 arrowprops=dict(arrowstyle="-", color=INK, lw=0.6, shrinkA=1, shrinkB=3))
    axB.set_xlim(0, 12.5)
    axB.set_ylim(82.5, 100.6)
    axB.set_xlabel(r"Recombination relative to the freeze threshold,  $r_0/r_{\mathrm{crit}}$")
    axB.set_ylabel("Pairwise identity, ANI (%)")
    panel_title(axB, "B.  Boundary at measured tolerances ($d_0=1.7$\u2013$2.4\\%$; heavy curves $2.2\\%$)")

    # ---------------- Panel C: barriers and the Maxwell crossing ----------------
    style_ax(axC)
    kc = np.linspace(1.0005, 12.5, 400)
    fwd, rev = [], []
    for k in kc:
        ds, dp, dt = equilibria(k * RC)
        fwd.append(U(k * RC, dp) - U(k * RC, ds))
        rev.append(U(k * RC, dp) - U(k * RC, dt))
    axC.plot(kc, fwd, color=TEAL, lw=2.4)
    axC.plot(kc, rev, color=RUST, lw=2.2, ls="--")
    axC.text(12.3, 0.72, r"$\Delta U_{\mathrm{fwd}}$: cost of" + "\nsplitting a species", fontsize=7.1, color=TEAL,
             fontweight="bold", ha="right", va="center")
    axC.text(12.3, 0.41, r"$\Delta U_{\mathrm{rev}}$: cost of re-merging lineages", fontsize=7.1, color=RUST,
             fontweight="bold", ha="right", va="center")
    yM = float(np.interp(R_MAX / RC, kc, fwd))
    axC.axvline(R_MAX / RC, color=INK, lw=1.0, ls=(0, (5, 2)))
    axC.plot([R_MAX / RC], [yM], "o", ms=7, mfc="#ffffff", mec=INK, mew=1.6, zorder=6)
    axC.annotate("Maxwell point: barriers equal\n(metastable left, global well right)", xy=(R_MAX / RC, yM),
                 xytext=(7.3, 0.145), fontsize=7.0, color=INK, ha="left", va="center",
                 arrowprops=dict(arrowstyle="-|>", color=INK, lw=0.85, mutation_scale=8, shrinkB=5))
    axC.text(1.2, 1.24,
             "Species lifetime\n" + r"$\tau_{\mathrm{spec}}\propto\exp\!\left(N_e\,n_b\,\Delta U_{\mathrm{fwd}}/\sigma^{2}\right)$:" +
             "\nlarger populations and more\nrecombining blocks stabilise\nspecies exponentially",
             fontsize=7.1, color=MUTE, va="top", ha="left")
    axC.set_xlim(0.8, 12.5)
    axC.set_ylim(0, 1.28)
    axC.set_xlabel(r"Recombination relative to the freeze threshold,  $r_0/r_{\mathrm{crit}}$")
    axC.set_ylabel("Barrier height\n(units of the mutation rate)")
    panel_title(axC, "C.  Recombination deepens cohesion and lowers the way back")

    save(fig, "p2_theory_landscape")


def main():
    figure_tradeoff()
    figure_memory()
    figure_landscape()
    print(f"r_crit = {RC:.3f} mu;  r_Maxwell / r_crit = {R_MAX / RC:.4f}")
    print(f"[PASS] Wrote theory figures to {OUT}")


if __name__ == "__main__":
    main()
