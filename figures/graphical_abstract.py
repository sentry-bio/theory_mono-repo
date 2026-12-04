#!/usr/bin/env python3
"""Graphical abstract for the addressability programme (Paper I, Paper II, the note, the BRF2026 datum).

Editorial 5-panel vector layout (warm parchment paper palette):
  1. Two depths, two geometries (flat Euclidean collision vs. curved hyperbolic preservation)
  2. Wall 1: Geometric room (Paper I) — 4-rung admissibility ladder isolating the sole relational tax
     on the balloon (CausalSeparation.lean) + efficiency vs. ceiling
  3. Wall 2: Kinetic timing (Paper II) — drawn directly from frozen PREREG23b secondary-analysis JSON
     (experiments/horizon23b/work/*_S2.json, 256 quartets, 40 subsets/length, 200 replicates); zero hand-typed numbers
  4. Pre-registered record — all 31 verdict rows (PREREG00–27, 25 Sep – 21 Nov 2026)
  5. Licensed architecture: BRF2026 datum — Euclidean base map + hyperbolic backbone/sextant + conformal gate

Usage:  python3 figures/graphical_abstract.py <path to horizon23b> <output dir>
Writes graphical_abstract.svg, .pdf and .png (300 dpi) into the output directory and prints the numbers used.
"""
import json
import os
import sys
import textwrap
import numpy as np
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import (
    Circle,
    FancyArrowPatch,
    FancyBboxPatch,
    PathPatch,
    Polygon,
    Rectangle,
)
from matplotlib.path import Path
from matplotlib.lines import Line2D

H23B, OUT = sys.argv[1], sys.argv[2]
os.makedirs(OUT, exist_ok=True)

# ----------------------------------------------------------------------------------------------------------- data
r = json.load(open(f'{H23B}/work/reads_S2.json'))
p = json.load(open(f'{H23B}/work/pred_S2.json'))
q = json.load(open(f'{H23B}/work/quartets_S2.json'))['quartets']
pq = {round(x['t'], 9): x for x in p['quartets']}
NS, REPS = r['subsets'], p['reps']
LS = ['64', '128', '256', '512', '1024', '2048', '4096', '8192']
FULL = int(r.get('Lmax', 11422))
X = np.array([int(L) for L in LS] + [FULL])


def series(k):
    obs = [np.mean([x[L][k] / NS for x in r['quartets']]) for L in LS]
    obs.append(np.mean([x['full'][k] for x in r['quartets']]))
    pred = [np.mean([pq[round(x['t'], 9)][L][k] / REPS for x in q]) for L in LS]
    pred.append(np.mean([pq[round(x['t'], 9)]['full'][k] / REPS for x in q]))
    return np.array(obs), np.array(pred)


S = {k: series(k) for k in ['U', 'W', 'U_RY', 'W_RY']}
agree_all = {k: abs(S[k][1][:4] - S[k][0][:4]).max() for k in S}  # L <= 512
agree = max(agree_all['U'], agree_all['W_RY'])
short = {k: S[k][1][-1] - S[k][0][-1] for k in S}
print("max |pred-obs| for L<=512 by reader:", {k: round(v, 3) for k, v in agree_all.items()})
for k in S:
    print(f"{k:5s} full-length obs {S[k][0][-1]:.3f} pred {S[k][1][-1]:.3f} shortfall {short[k]:+.3f}")

# ---------------------------------------------------------------------------------------------------------- style
plt.rcParams.update({
    'font.family': ['Helvetica Neue', 'Helvetica', 'Arial', 'DejaVu Sans'],
    'mathtext.fontset': 'stix',
    'pdf.fonttype': 42,
    'svg.fonttype': 'path',
})

PAPER = '#faf7f0'
CARD = '#f1ede4'
WHITE = '#ffffff'
INK = '#1c2128'
MUTE = '#5f6872'
LINE = '#cfc9bc'
TEAL = '#0b6e68'
TEAL_L = '#9cc6c1'
TEAL_FILL = '#b9ddd7'
RUST = '#b5452a'
RUST_L = '#e7b8a7'
RUST_BG = '#f0d6cd'
GREEN = '#2f7d4f'
AMBER = '#c9931f'
RED = '#b5452a'
GREY = '#97a0aa'

W_IN, H_IN = 13.333, 7.5
fig = plt.figure(figsize=(W_IN, H_IN), dpi=300)
fig.patch.set_facecolor(PAPER)


def add_card(x0, y0, w, h, title, fc=CARD):
    fig.add_artist(FancyBboxPatch(
        (x0, y0), w, h,
        boxstyle='round,pad=0,rounding_size=0.008',
        transform=fig.transFigure, fc=fc, ec='#e4dfd3', lw=0.7, zorder=0,
    ))
    fig.text(x0 + 0.015, y0 + h - 0.029, title, color=INK, size=11.5, weight='bold', ha='left', va='center')
    ax = fig.add_axes([x0, y0, w, h])
    ax.set_xlim(0, 1)
    ax.set_ylim(0, 1)
    ax.axis('off')
    ax.patch.set_alpha(0)
    return ax


# --------------------------------------------------------------------------------------------------------- header
fig.text(
    0.028, 0.935,
    'Histories that are far apart must stay far apart in the record.',
    size=21, family='Georgia', weight='bold', color=INK, ha='left', va='center',
)
fig.text(
    0.028, 0.883,
    'Identity is cheap; ancestry is dear. One inequality links geometric room, kinetic timing, and the BRF2026 datum.',
    size=9.8, color=MUTE, ha='left', va='center',
)
fig.text(
    0.972, 0.933,
    r'$D^{-1}\,d_S(u,v)\;-\;K\;\leq\;d_M(\mathrm{addr}\,u,\;\mathrm{addr}\,v)$',
    size=13.5, color=INK, ha='right', va='center',
    bbox=dict(boxstyle='round,pad=0.52,rounding_size=0.35', fc=WHITE, ec=LINE, lw=0.9),
)
fig.text(
    0.972, 0.876,
    'Identity at the depth of sisters  ·  genealogy at the depth of deep cousins.',
    size=7.4, color=MUTE, ha='right', va='center',
)

# ---------------------------------------------------------------------------------------- Panel 1 (left column)
X1, W1 = 0.028, 0.305
Y_TOP, H_TOP = 0.205, 0.635
ax1 = add_card(X1, Y_TOP, W1, H_TOP, '1  ·  Two depths, two geometries')

# Binary tree S on left side of Panel 1
lv = {
    0: [(0.215, 0.77)],
    1: [(0.130, 0.63), (0.300, 0.63)],
    2: [(0.088, 0.49), (0.172, 0.49), (0.258, 0.49), (0.342, 0.49)],
    3: [(0.068, 0.35), (0.108, 0.35), (0.152, 0.35), (0.192, 0.35),
        (0.238, 0.35), (0.278, 0.35), (0.322, 0.35), (0.362, 0.35)],
}
ax1.text(0.215, 0.815, r'$S$', size=11, style='italic', weight='bold', color=INK, ha='center', va='bottom')
for d in (0, 1, 2):
    for i, (x, y) in enumerate(lv[d]):
        for (cx, cy) in lv[d + 1][2 * i:2 * i + 2]:
            ax1.plot([x, x, cx, cx], [y, (y + cy) / 2, (y + cy) / 2, cy], color=INK, lw=1.0, solid_capstyle='round')

# Sister & deep cousin brackets
ax1.plot([0.152, 0.152, 0.192, 0.192], [0.325, 0.305, 0.305, 0.325], color=TEAL, lw=1.2)
ax1.text(0.172, 0.285, 'sisters', color=TEAL, size=8.2, weight='bold', ha='center', va='top')
ax1.plot([0.068, 0.068, 0.362, 0.362], [0.240, 0.220, 0.220, 0.240], color=RUST, lw=1.2)
ax1.text(0.215, 0.200, 'deep cousins', color=RUST, size=8.2, weight='bold', ha='center', va='top')

# Arrow addr
ax1.add_patch(FancyArrowPatch((0.39, 0.56), (0.505, 0.56), arrowstyle='-|>', mutation_scale=11, color=INK, lw=1.1))
ax1.text(0.448, 0.585, 'addr', size=9.2, style='italic', color=INK, ha='center', va='bottom')

# Top-right box: Flat space (Euclidean grid)
ax1.text(0.73, 0.855, 'Flat space (Euclidean)', size=9.2, color=INK, ha='center', va='bottom')
gx0, gy0, gw, gh = 0.555, 0.595, 0.35, 0.235
ax1.add_patch(Rectangle((gx0, gy0), gw, gh, fc=WHITE, ec=INK, lw=0.9))
for k in range(1, 6):
    ax1.plot([gx0 + gw * k / 6, gx0 + gw * k / 6], [gy0, gy0 + gh], color='#d6d1c6', lw=0.7)
    ax1.plot([gx0, gx0 + gw], [gy0 + gh * k / 6, gy0 + gh * k / 6], color='#d6d1c6', lw=0.7)
# Show sisters close/resolved & cousins colliding near same cell
ax1.plot([gx0 + 0.09, gx0 + 0.14], [gy0 + 0.14, gy0 + 0.14], color=TEAL, lw=1.3)
ax1.plot([gx0 + 0.09, gx0 + 0.14], [gy0 + 0.14, gy0 + 0.14], 'o', ms=4.2, color=TEAL)
ax1.plot([gx0 + 0.22, gx0 + 0.245], [gy0 + 0.09, gy0 + 0.105], 'o', ms=4.2, color=RUST)
ax1.text(0.73, 0.573, 'identity fits; ancestry collides', size=7.8, color=MUTE, ha='center', va='top')

# Bottom-right disk: Curved space (Hyperbolic Poincare disk)
ax1.text(0.73, 0.478, 'Curved space (Hyperbolic)', size=9.2, color=INK, ha='center', va='bottom')
dcx, dcy, dr_x = 0.73, 0.295, 0.165
# Aspect-corrected circle inside axis of size (W1*W_IN, H_TOP*H_IN)
aspect = (W1 * W_IN) / (H_TOP * H_IN)
dr_y = dr_x * aspect
theta = np.linspace(0, 2 * np.pi, 160)
ax1.fill(dcx + dr_x * np.cos(theta), dcy + dr_y * np.sin(theta), fc=WHITE, ec=INK, lw=1.0, zorder=2)

# Hyperbolic geodesic arcs (quadratic Bezier curves pulled toward center)
arc_pairs = [
    (0.15, 1.35), (1.35, 2.55), (2.55, 3.80), (3.80, 5.10), (5.10, 0.15),
    (0.55, 2.95), (1.90, 4.45), (0.90, 3.45),
]
for a1, a2 in arc_pairs:
    p1 = (dcx + dr_x * np.cos(a1), dcy + dr_y * np.sin(a1))
    p2 = (dcx + dr_x * np.cos(a2), dcy + dr_y * np.sin(a2))
    mid = (dcx + 0.22 * dr_x * np.cos((a1 + a2) / 2), dcy + 0.22 * dr_y * np.sin((a1 + a2) / 2))
    path = Path([p1, mid, p2], [Path.MOVETO, Path.CURVE3, Path.CURVE3])
    ax1.add_patch(PathPatch(path, fc='none', ec='#9aa5a3', lw=0.85, zorder=3))
# Highlight wide cousin geodesic in rust and sister pair in teal
c1 = (dcx + 0.82 * dr_x * np.cos(0.45), dcy + 0.82 * dr_y * np.sin(0.45))
c2 = (dcx + 0.82 * dr_x * np.cos(3.55), dcy + 0.82 * dr_y * np.sin(3.55))
cpath = Path([c1, (dcx, dcy), c2], [Path.MOVETO, Path.CURVE3, Path.CURVE3])
ax1.add_patch(PathPatch(cpath, fc='none', ec=RUST, lw=1.35, ls=(0, (3, 2)), zorder=4))
ax1.plot([c1[0], c2[0]], [c1[1], c2[1]], 'o', ms=4.2, color=RUST, zorder=5)
s1 = (dcx + 0.82 * dr_x * np.cos(2.05), dcy + 0.82 * dr_y * np.sin(2.05))
s2 = (dcx + 0.82 * dr_x * np.cos(2.38), dcy + 0.82 * dr_y * np.sin(2.38))
ax1.plot([s1[0], s2[0]], [s1[1], s2[1]], color=TEAL, lw=1.3, zorder=5)
ax1.plot([s1[0], s2[0]], [s1[1], s2[1]], 'o', ms=4.2, color=TEAL, zorder=6)

ax1.text(0.73, 0.115, 'ancestry preserved', size=7.8, color=MUTE, ha='center', va='top')
ax1.text(
    0.05, 0.045,
    'Sisters stay ≥ ε apart (identity); deep cousins keep tree distance (genealogy).',
    size=7.3, color=MUTE, ha='left', va='bottom',
)

# ---------------------------------------------------------------------------------------- Panel 2 (middle column)
X2, W2 = 0.347, 0.312
ax2 = add_card(X2, Y_TOP, W2, H_TOP, '2  ·  Wall 1: Geometric room (Paper I)')

ax2.text(0.50, 0.845, r'$\beta\;\leq\;C_{\mathcal{A}}\;\leq\;C_{\mathrm{block}}\;=\;c\,h_{\mathrm{pack}}$',
         size=14.5, color=INK, ha='center', va='center')
ax2.text(0.50, 0.775, 'Any proper metric space  ·  Lean 4 verified (zero sorry)',
         size=8.4, color=MUTE, ha='center', va='center')

# Admissibility ladder (left)
ax2.text(0.05, 0.695, 'Admissibility ladder', size=9.2, weight='bold', color=INK, ha='left', va='center')
lx0, lx1 = 0.055, 0.185
ly = [0.225, 0.335, 0.445, 0.555]
ax2.plot([lx0, lx0], [ly[0] - 0.055, ly[-1] + 0.055], color=INK, lw=1.15)
ax2.plot([lx1, lx1], [ly[0] - 0.055, ly[-1] + 0.055], color=INK, lw=1.15)

# Highlight top rung (relational) as the sole source of capacity tax
ax2.add_patch(FancyBboxPatch(
    (0.042, ly[3] - 0.040), 0.470, 0.080,
    boxstyle='round,pad=0,rounding_size=0.015', fc=RUST_BG, ec=RUST_L, lw=0.8, zorder=1,
))
rungs = [
    ('block (identity)', '= log 2'),
    ('persistent (Stable 0)', '= log 2'),
    ('causal (bounded step)', '= log 2'),
    ('relational (keeps metric)', '= 0  (tax)'),
]
for idx, (y, (label, cap)) in enumerate(zip(ly, rungs)):
    ax2.plot([lx0, lx1], [y, y], color=RUST if idx == 3 else INK, lw=1.3 if idx == 3 else 1.1, zorder=2)
    ax2.text(lx1 + 0.022, y + 0.013, label, size=7.6, weight='bold' if idx == 3 else 'normal',
             color=RUST if idx == 3 else INK, ha='left', va='center', zorder=3)
    ax2.text(lx1 + 0.022, y - 0.020, f'Balloon: {cap}', size=6.6,
             color=RUST if idx == 3 else TEAL, ha='left', va='center', zorder=3)

ax2.text(
    0.05, 0.098,
    'CausalSeparation.lean: rungs 1–3 are free on\n'
    'the balloon; only the lower bound costs.\n'
    'ClockUniversality.lean: metric-ULF is exact boundary.',
    size=6.8, color=MUTE, ha='left', va='top', linespacing=1.3,
)

# Efficiency vs ceiling (right)
ax2.text(0.555, 0.695, 'Efficiency vs ceiling', size=9.2, weight='bold', color=INK, ha='left', va='center')
gx0, gy0, gh = 0.565, 0.235, 0.365
ax2.plot([gx0 - 0.015, 0.965], [gy0 + gh, gy0 + gh], color=INK, lw=0.95, ls=(0, (3, 2)))
ax2.text(0.965, gy0 + gh + 0.014, r'ceiling $c\,h_{\mathrm{pack}}$', size=7.6, color=INK, ha='right', va='bottom')
ax2.plot([gx0 - 0.015, 0.965], [gy0, gy0], color=LINE, lw=0.9)

bw = 0.095
bars = [
    ('block\ncode\n(exact)', 1.00, '#b9c6c4', 'exact'),
    ('engineered\nrecorder\n(≈ 1/5)', 0.20, TEAL, '≈ 1/5'),
    ('natural\nmedia\n(≈ 0.01)', 0.018, RUST, '≈ 0.01'),
]
for i, (lab, v, col, val) in enumerate(bars):
    bx = gx0 + 0.015 + i * 0.132
    ax2.add_patch(Rectangle((bx, gy0), bw, gh * v, fc=col, ec='none', zorder=2))
    ax2.text(
        bx + bw / 2,
        gy0 + gh * v + (0.014 if v < 0.9 else -0.018),
        val, size=7.2, weight='bold', color=INK, ha='center',
        va='bottom' if v < 0.9 else 'top',
    )
    ax2.text(bx + bw / 2, gy0 - 0.022, lab, size=6.7, color=MUTE, ha='center', va='top', linespacing=1.18)

# ---------------------------------------------------------------------------------------- Panel 3 (right-top)
X3, W3 = 0.673, 0.299
Y3, H3 = 0.300, 0.540
ax3 = add_card(X3, Y3, W3, H3, '3  ·  Wall 2: Kinetic timing (Paper II)')

ax3.text(0.05, 0.878, r'$\beta > 2\rho\;\cdot\;$Vertebrate mitogenomes', size=10.2, weight='bold', color=INK, ha='left', va='top')
ax3.text(0.05, 0.818, '(256 quartets, zero fitted parameters · PREREG23b S2)', size=8.0, color=MUTE, ha='left', va='top')

ia = fig.add_axes([X3 + 0.052, Y3 + 0.115, W3 - 0.092, H3 - 0.245])
for sp in ('top', 'right'):
    ia.spines[sp].set_visible(False)
for sp in ('left', 'bottom'):
    ia.spines[sp].set_color(LINE)
ia.patch.set_alpha(0)
ia.set_xscale('log')
ia.tick_params(colors=MUTE, labelsize=6.8, length=2.5, width=0.6)
ia.set_xticks([64, 256, 1024, 4096, FULL])
ia.set_xticklabels(['64', '256', '1,024', '4,096', f'{FULL:,}\nfull'])
ia.set_yticks([0.4, 0.6, 0.8, 1.0])
ia.set_ylim(0.33, 1.02)
ia.set_xlim(54, FULL * 1.95)
ia.set_xlabel('Tape length $L$ (aligned sites)', size=7.4, color=MUTE, labelpad=1.5)
ia.set_ylabel('Quartets recovered', size=7.4, color=MUTE, labelpad=2)

oU, pU = S['U']
oR, pR = S['W_RY']
ia.fill_between(X[3:], oU[3:], pU[3:], color=RUST, alpha=0.14, lw=0)
ia.plot(X, pR, color=TEAL_L, lw=1.1, ls=(0, (3, 2)))
ia.plot(X, oR, color=RUST_L, lw=1.1, ls=(0, (3, 2)))
ia.plot(X, pU, color=TEAL, lw=1.55, marker='o', ms=3.0, mfc=PAPER, mec=TEAL, mew=1.0)
ia.plot(X, oU, color=RUST, lw=1.55, marker='o', ms=3.0)
ia.axvline(512, color=MUTE, lw=0.7, ls=(0, (2, 2)))
ia.text(580, 0.355, f'within {agree:.3f} to 512 sites', size=6.6, color=MUTE, ha='left', va='bottom')
ia.text(FULL * 1.12, (pU[-1] + oU[-1]) / 2, f'floor\n{short["U"]:.2f}', size=7.0, color=RUST,
        ha='left', va='center', weight='bold', linespacing=1.12)
ia.text(FULL * 1.12, (pR[-1] + oR[-1]) / 2 + 0.03, f'{short["W_RY"]:.2f}', size=6.6, color=MUTE, ha='left', va='center')
ia.legend(
    handles=[
        Line2D([], [], color=TEAL, lw=1.5, label='predicted (U)'),
        Line2D([], [], color=RUST, lw=1.5, label='observed (U)'),
        Line2D([], [], color=MUTE, lw=1.0, ls=(0, (3, 2)), label='rate-weighted RY'),
    ],
    loc='upper left', frameon=False, fontsize=6.6, handlelength=1.8, labelcolor=INK,
    borderaxespad=0.1, labelspacing=0.28,
)
ax3.text(0.50, 0.048, 'In nature, room rarely binds; timing does.',
         size=9.4, weight='bold', color=INK, ha='center', va='bottom')

# ---------------------------------------------------------------------------------------- Panel 4 (bottom-left)
Y_BOT, H_BOT = 0.038, 0.148
W4 = 0.631
ax4 = add_card(X1, Y_BOT, W4, H_BOT, '4  ·  Pre-registered record (31 rows)')

lx = 0.430
for lab, col in [
    ('held as registered', GREEN),
    ('partly held', AMBER),
    ('not as registered', RED),
    ('reported / inconclusive', GREY),
]:
    ax4.add_patch(Rectangle((lx, 0.755), 0.012, 0.105, fc=col, ec='none'))
    ax4.text(lx + 0.017, 0.808, lab, size=6.6, color=INK, ha='left', va='center')
    lx += 0.017 + 0.0061 * len(lab) + 0.014

rows = [
    ('00', GREY), ('01', AMBER), ('02', AMBER), ('03', AMBER), ('04', AMBER), ('05', RED), ('06', GREEN),
    ('07', GREEN), ('08', AMBER), ('09', AMBER), ('10', RED), ('11', AMBER), ('12', AMBER), ('13', RED),
    ('14', AMBER), ('15', AMBER), ('15b', AMBER), ('16', AMBER), ('17', RED), ('18', GREY), ('19', GREY),
    ('19b', GREEN), ('20', GREY), ('21', AMBER), ('22', GREEN), ('23', RED), ('24', RED), ('23b', RED),
    ('25', AMBER), ('26', AMBER), ('27', AMBER),
]
tx0, tw, tg, ty, th = 0.022, 0.0266, 0.0044, 0.35, 0.30
for i, (lab, col) in enumerate(rows):
    x = tx0 + i * (tw + tg)
    ax4.add_patch(FancyBboxPatch((x, ty), tw, th, boxstyle='round,pad=0,rounding_size=0.004', fc=col, ec='none'))
    ax4.text(x + tw / 2, ty + th / 2, lab, size=5.5, color=WHITE, ha='center', va='center', weight='bold')

ax4.text(
    0.022, 0.255,
    'PREREG00–27 (25 Sep – 21 Nov 2026). Every registration dated before its data; verdicts scored strictly by registered\n'
    'rules; readings kept beside them, never in their place. Full provenance and retired estimators in LEDGER.md.',
    size=6.5, color=MUTE, ha='left', va='top', linespacing=1.28,
)

# ---------------------------------------------------------------------------------------- Panel 5 (bottom-right)
Y5, H5 = 0.038, 0.244
ax5 = add_card(X3, Y5, W3, H5, '5  ·  Licensed architecture: BRF2026 datum')

# Emerald trapezoidal slab: Euclidean Base Map
slab = Polygon([(0.05, 0.27), (0.95, 0.27), (0.87, 0.49), (0.13, 0.49)],
               closed=True, fc=TEAL_FILL, ec=TEAL, lw=1.0, zorder=2)
ax5.add_patch(slab)
ax5.text(0.43, 0.38, r'Base map (Euclidean identity · $t_{0.75}=0.105$)',
         size=7.0, weight='bold', color='#094b46', ha='center', va='center', zorder=3)

# Terracotta hyperbolic arches: Backbone + Sextant
arches = [
    ((0.16, 0.41), (0.46, 1.00), (0.76, 0.41)),
    ((0.23, 0.41), (0.46, 0.89), (0.68, 0.41)),
    ((0.31, 0.41), (0.46, 0.77), (0.60, 0.41)),
    ((0.18, 0.41), (0.30, 0.71), (0.43, 0.41)),
    ((0.50, 0.41), (0.62, 0.71), (0.74, 0.41)),
]
for p0, ctrl, p2 in arches:
    ap = Path([p0, ctrl, p2], [Path.MOVETO, Path.CURVE3, Path.CURVE3])
    ax5.add_patch(PathPatch(ap, fc='none', ec=RUST, lw=1.25, zorder=4))
ax5.text(0.46, 0.71, 'Backbone + Sextant\n(Hyperbolic genealogy)',
         size=7.5, weight='bold', color=RUST, ha='center', va='center', linespacing=1.18,
         bbox=dict(boxstyle='round,pad=0.22', fc=CARD, ec='none', alpha=0.88), zorder=5)

# Conformal gate dashed vertical line
ax5.plot([0.765, 0.765], [0.27, 0.80], color=INK, lw=1.1, ls=(0, (3, 2)), zorder=6)
ax5.text(0.780, 0.74, 'Conformal gate\n(halts at horizon)', size=6.6, color=INK, ha='left', va='center', linespacing=1.15)

# Three dark-ink footer pills: Lean Theorem -> Pre-Registration -> Falsifier
pills = ['Lean Theorem', 'Pre-Registration', 'Falsifier']
pw_box = 0.265
for i, label in enumerate(pills):
    px = 0.05 + i * 0.318
    ax5.add_patch(FancyBboxPatch((px, 0.055), pw_box, 0.145, boxstyle='round,pad=0,rounding_size=0.012',
                                 fc=INK, ec='none', zorder=3))
    ax5.text(px + pw_box / 2, 0.127, label, size=7.1, weight='bold', color=PAPER, ha='center', va='center', zorder=4)
    if i < 2:
        ax5.add_patch(FancyArrowPatch((px + pw_box + 0.004, 0.127), (px + 0.314, 0.127),
                                      arrowstyle='-|>', mutation_scale=8, color=INK, lw=1.0, zorder=4))

# --------------------------------------------------------------------------------------------------------- footer
fig.text(
    0.028, 0.012,
    'Rohit Fenn & Amit Fenn, Sentry Bio, 21 November 2026  ·  Master Ledger: LEDGER.md  ·  '
    'Interactive Guide: guide/index.html  ·  Calibration: calibration/run_calibration.py',
    size=6.7, color=MUTE, ha='left', va='center',
)

for ext in ('svg', 'pdf', 'png'):
    fig.savefig(os.path.join(OUT, f'graphical_abstract.{ext}'), dpi=300, facecolor=PAPER)
print('written', OUT)
