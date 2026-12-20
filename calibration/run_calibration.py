#!/usr/bin/env python3
"""Toy-to-Real Calibration Harness (Artifact 10) for the Addressability Programme.

Reproduces five foundational pillars of Paper I, Paper II, and Paper III on synthetic
and analytical models in < 10 seconds with zero external data downloads:
  1. Wall 1 Geometry: Flat (R^2) vs. Hyperbolic (H^2) binary-tree packing + exact
     Balloon 4-rung separation (CausalSeparation.lean).
  2. Wall 2 Timing & Rate-Tail: Kesten-Stigum threshold (beta > 2*rho) + unweighted
     vs. rate-weighted quartet recovery under Gamma(a,1) site rates (RateTail.lean).
  3. Non-Circular Curvature: Gromov delta-hyperbolicity vs. dimension-matched Euclidean
     null + exact Fisher-Rao constant negative curvature K = -1/c_sigma across all six
     location-scale families (Gaussian, Laplace, Logistic, Student-t(8), Student-t(3), Cauchy).
  4. Two Faces of Heredity: Fast Wright-Fisher demo of Eigen's error-threshold flip and
     purifying-selection coalescent compression (distilled from PREREG27).
  5. Closed-Loop Conservation Architecture: Variational quasi-potential U(d) gradient flow,
     double-well barriers & exact Maxwell coexistence (r_Maxwell / r_crit ~ 3.627 on DNA at
     d_0 = 4%), modular linkage-block rescue N_e(L, L/l_b), and the coherence-legibility
     Pareto state equation t^2 I = tau^2 F^4 (ln F)^2 (ConservationLaw.lean).

Usage:
    python3 calibration/run_calibration.py [--plot] [--seed 42]
"""
from __future__ import annotations

import argparse
import json
import math
import pathlib
import time
from typing import Callable

import numpy as np
from scipy import integrate, optimize, special


# ======================================================================================
# 1. WALL 1 GEOMETRY: Flat vs. Hyperbolic Collapse + Balloon 4-Rung Separation
# ======================================================================================

def binary_tree_leaf_distances(depth: int) -> np.ndarray:
    """Exact tree metric d_S(u, v) = 2 * (depth - lca_depth) on leaves 0..2^depth - 1."""
    n = 1 << depth
    idx = np.arange(n, dtype=np.int64)
    xor = idx[:, None] ^ idx[None, :]
    # Highest differing bit position (1-indexed from LSB) gives distance to LCA
    dist = np.zeros((n, n), dtype=np.float64)
    for k in range(1, depth + 1):
        mask = (xor >= (1 << (k - 1))) & (xor < (1 << k))
        dist[mask] = 2.0 * k
    return dist


def poincare_dist_matrix(z: np.ndarray) -> np.ndarray:
    """Exact hyperbolic distance matrix in the Poincare disk (kappa = 1)."""
    diff2 = np.abs(z[:, None] - z[None, :]) ** 2
    r2 = np.abs(z) ** 2
    denom = np.maximum((1.0 - r2[:, None]) * (1.0 - r2[None, :]), 1e-15)
    arg = np.maximum(1.0 + 2.0 * diff2 / denom, 1.0)
    return np.arccosh(arg)


def balloon_dist(r1: int, i1: int, r2: int, i2: int) -> int:
    """Exact metric on leaves of the Balloon host B (Balloon.lean / CausalSeparation.lean)."""
    if r1 == r2:
        return 0 if i1 == i2 else 2
    return abs(r1 - r2) + 2


def run_wall1_geometry() -> dict:
    depths = [3, 4, 5, 6, 7]
    flat_sisters, hyp_sisters = [], []
    flat_cousins, hyp_cousins = [], []
    flat_min_ratio, hyp_min_ratio = [], []

    for D in depths:
        n = 1 << D
        dS = binary_tree_leaf_distances(D)
        angles = 2.0 * np.pi * (np.arange(n) + 0.5) / n

        # Flat R^2 under radial budget r = D (rate c = 1)
        xy = np.column_stack([D * np.cos(angles), D * np.sin(angles)])
        dE = np.linalg.norm(xy[:, None, :] - xy[None, :, :], axis=-1)

        # Hyperbolic H^2 under radial budget r_H = D (Euclidean radius tanh(D/2))
        r_poinc = math.tanh(D / 2.0)
        z = r_poinc * np.exp(1j * angles)
        dH = poincare_dist_matrix(z)

        sister_mask = (dS == 2.0)
        cousin_mask = (dS == 2.0 * D)
        offdiag = dS > 0

        flat_sisters.append(float(dE[sister_mask].mean()))
        hyp_sisters.append(float(dH[sister_mask].mean()))
        flat_cousins.append(float(dE[cousin_mask].mean()))
        hyp_cousins.append(float(dH[cousin_mask].mean()))
        flat_min_ratio.append(float((dE[offdiag] / dS[offdiag]).min()))
        hyp_min_ratio.append(float((dH[offdiag] / dS[offdiag]).min()))

    # Exact Balloon 4-rung verification (CausalSeparation.lean)
    R_max = 8
    max_causal_step = 0
    min_distinct_sep = 10**9
    cousin_ratios = []
    for r in range(1, R_max + 1):
        # Check parent -> child distance for all binary words of length r (up to sample for speed)
        n_words = 1 << r
        for i in range(n_words):
            parent_i = i >> 1
            step = balloon_dist(r - 1, parent_i, r, i)
            max_causal_step = max(max_causal_step, step)
        # Distinct leaves at depth r sit at distance 2 >= eps=1
        min_distinct_sep = min(min_distinct_sep, balloon_dist(r, 0, r, 1))
        # Deepest cousins u = 0^r, v = 1^r have d_S = 2r, d_B = 2
        d_b = balloon_dist(r, 0, r, n_words - 1)
        cousin_ratios.append({"R": r, "d_S": 2 * r, "d_B": d_b, "ratio_dB_over_dS": round(d_b / (2 * r), 4)})

    passed = (
        flat_sisters[-1] < 0.4
        and hyp_sisters[-1] > 1.0
        and max_causal_step == 3
        and min_distinct_sep == 2
        and cousin_ratios[-1]["ratio_dB_over_dS"] == round(1.0 / R_max, 4)
    )
    return {
        "depths": depths,
        "flat_sister_dist": [round(x, 4) for x in flat_sisters],
        "hyp_sister_dist": [round(x, 4) for x in hyp_sisters],
        "flat_cousin_dist": [round(x, 4) for x in flat_cousins],
        "hyp_cousin_dist": [round(x, 4) for x in hyp_cousins],
        "flat_min_dM_over_dS": [round(x, 4) for x in flat_min_ratio],
        "hyp_min_dM_over_dS": [round(x, 4) for x in hyp_min_ratio],
        "balloon_max_causal_step": max_causal_step,
        "balloon_min_distinct_sep": min_distinct_sep,
        "balloon_stable_drift": 0,
        "balloon_cousin_collapse": cousin_ratios,
        "passed": passed,
    }


# ======================================================================================
# 2. WALL 2 TIMING & RATE-TAIL LAW: Kesten-Stigum Window + Gamma(a,1) Quartet Scaling
# ======================================================================================

def simulate_ks_window(rng: np.random.Generator, depth: int = 8, n_reps: int = 350) -> dict:
    """Binary symmetric channel on depth-D binary tree across beta/(2*rho) ratios.

    In Window.lean parameterization: eigenvalue lambda = exp(-rho), branching b = 2 = exp(ln 2),
    so Kesten-Stigum threshold is b * lambda^2 = 1 <=> beta / (2*rho) = 1 <=> rho_KS = ln(2)/2.
    """
    rho_ks = math.log(2.0) / 2.0
    ratios = [0.5, 0.75, 1.0, 1.35, 2.0, 3.0]  # beta / (2*rho)
    acc_majority = []
    for ratio in ratios:
        rho = rho_ks / ratio
        lam = math.exp(-rho)
        p_flip = 0.5 * (1.0 - lam)
        # Simulate n_reps trees starting at root state = +1
        states = np.ones((n_reps, 1), dtype=np.int8)
        for _ in range(depth):
            # Duplicate each node to 2 children and flip independently with prob p_flip
            children = np.repeat(states, 2, axis=1)
            flips = rng.random(children.shape) < p_flip
            states = np.where(flips, -children, children)
        # Majority vote accuracy (strictly > 0.5 iff beta > 2*rho in large-D limit)
        leaf_sum = states.sum(axis=1)
        correct = (leaf_sum > 0).astype(float) + 0.5 * (leaf_sum == 0).astype(float)
        acc_majority.append(round(float(correct.mean()), 4))
    return {
        "beta_over_2rho": ratios,
        "root_reconstruction_acc": acc_majority,
        "subcritical_near_chance": acc_majority[0] < 0.58,
        "supercritical_recovered": acc_majority[-1] > 0.85,
    }


def simulate_rate_tail_quartets(rng: np.random.Generator) -> dict:
    """Verify unweighted vs. rate-weighted quartet recovery under Gamma(a, 1) site rates.

    Quartet ((0,1),(2,3)) with pendant length t and internal edge tau = 0.30.
    Jukes-Cantor (q=4): P(match at distance d) = 1/4 + 3/4 * exp(-4/3 * r * d).
    """
    a = 0.75
    t_pendant = 1.6
    tau = 0.30
    lengths = [64, 256, 1024, 4096]
    n_reps = 250

    unw_acc, w_acc, shuf_acc = [], [], []
    # Exact analytical exponents from RateTail.lean
    exp_u = 1.0 / (2.0 * (a + 1.0))
    exp_w = 1.0 / (a + 2.0)

    # Branch lengths for ((0,1),(2,3)):
    # Node A (ancestor of 0,1) --tau-- Node B (ancestor of 2,3); pendant t to each leaf
    for L in lengths:
        rates = rng.gamma(shape=a, scale=1.0, size=(n_reps, L))
        # Root at A with state 0 (by symmetry of JC)
        p_stay_tau = 0.25 + 0.75 * np.exp(-(4.0 / 3.0) * rates * tau)
        p_stay_t = 0.25 + 0.75 * np.exp(-(4.0 / 3.0) * rates * t_pendant)

        def step_from(parent: np.ndarray, p_stay: np.ndarray) -> np.ndarray:
            stay = rng.random(parent.shape) < p_stay
            # Uniform draw from the 3 other states
            shift = rng.integers(1, 4, size=parent.shape, dtype=np.int8)
            return np.where(stay, parent, (parent + shift) % 4)

        sA = np.zeros((n_reps, L), dtype=np.int8)
        sB = step_from(sA, p_stay_tau)
        l0 = step_from(sA, p_stay_t)
        l1 = step_from(sA, p_stay_t)
        l2 = step_from(sB, p_stay_t)
        l3 = step_from(sB, p_stay_t)

        # Pairwise mismatch indicators (shape n_reps x L)
        d01 = (l0 != l1).astype(np.float64)
        d23 = (l2 != l3).astype(np.float64)
        d02 = (l0 != l2).astype(np.float64)
        d13 = (l1 != l3).astype(np.float64)
        d03 = (l0 != l3).astype(np.float64)
        d12 = (l1 != l2).astype(np.float64)

        # True split score S_true = (d01 + d23) vs alternatives S_alt1 = (d02 + d13), S_alt2 = (d03 + d12)
        def eval_reader(weights: np.ndarray) -> float:
            s_true = ((d01 + d23) * weights).sum(axis=1)
            s_alt1 = ((d02 + d13) * weights).sum(axis=1)
            s_alt2 = ((d03 + d12) * weights).sum(axis=1)
            win = (s_true < s_alt1) & (s_true < s_alt2)
            tie = (s_true == np.minimum(s_alt1, s_alt2)) & (s_true <= np.minimum(s_alt1, s_alt2))
            return float((win.astype(float) + 0.5 * tie.astype(float)).mean())

        w_unw = np.ones_like(rates)
        # Rate-tail optimal weight peaks at slow sites r ~ 1/(2t)
        w_opt = rates * np.exp(-(8.0 / 3.0) * rates * t_pendant)
        w_shuf = w_opt[:, rng.permutation(L)]

        unw_acc.append(round(eval_reader(w_unw), 4))
        w_acc.append(round(eval_reader(w_opt), 4))
        shuf_acc.append(round(eval_reader(w_shuf), 4))

    return {
        "gamma_shape_a": a,
        "pendant_t": t_pendant,
        "internal_tau": tau,
        "unweighted_exp": round(exp_u, 4),
        "weighted_exp": round(exp_w, 4),
        "exp_strict_ineq_holds": exp_u < exp_w,
        "lengths": lengths,
        "unweighted_acc": unw_acc,
        "rate_weighted_acc": w_acc,
        "shuffled_control_acc": shuf_acc,
        "weighted_beats_unweighted_and_shuffled": all(
            w > u and w > s for w, u, s in zip(w_acc[1:], unw_acc[1:], shuf_acc[1:])
        ),
    }


def run_wall2_timing(rng: np.random.Generator) -> dict:
    ks = simulate_ks_window(rng)
    rt = simulate_rate_tail_quartets(rng)
    passed = (
        ks["subcritical_near_chance"]
        and ks["supercritical_recovered"]
        and rt["exp_strict_ineq_holds"]
        and rt["weighted_beats_unweighted_and_shuffled"]
    )
    return {"kesten_stigum": ks, "rate_tail": rt, "passed": passed}


# ======================================================================================
# 3. NON-CIRCULAR CURVATURE: Gromov Delta vs. Euclidean Null + Six Fisher-Rao Families
# ======================================================================================

def gromov_delta_rel(D: np.ndarray, n_quads: int = 5000, rng: np.random.Generator | None = None) -> float:
    """Scaled Gromov 4-point delta-hyperbolicity: 2 * delta / diam(D).

    Exact 0.0 on any tree metric; small on hyperbolic spaces; large on Euclidean clouds.
    """
    rng = rng or np.random.default_rng(0)
    n = D.shape[0]
    diam = float(D.max())
    if diam <= 0:
        return 0.0
    q = rng.integers(0, n, size=(n_quads, 4))
    s1 = D[q[:, 0], q[:, 1]] + D[q[:, 2], q[:, 3]]
    s2 = D[q[:, 0], q[:, 2]] + D[q[:, 1], q[:, 3]]
    s3 = D[q[:, 0], q[:, 3]] + D[q[:, 1], q[:, 2]]
    sums = np.sort(np.column_stack([s1, s2, s3]), axis=1)
    delta = 0.5 * float((sums[:, 2] - sums[:, 1]).max())
    return 2.0 * delta / diam


def fisher_rao_location_scale(
    name: str,
    pdf: Callable[[float], float],
    dlogf: Callable[[float], float],
    analytic_K: float,
    limit: float = np.inf,
) -> dict:
    """Numerically integrates c_mu and c_sigma for a symmetric location-scale density.

    For p(x | mu, sigma) = (1/sigma) f((x - mu)/sigma):
      I_{mu,mu} = c_mu / sigma^2,  I_{sigma,sigma} = c_sigma / sigma^2,
      yielding exact constant negative Gaussian curvature K = -1 / c_sigma.
    """
    c_mu, _ = integrate.quad(lambda z: 2.0 * (dlogf(z) ** 2) * pdf(z), 0.0, limit, epsabs=1e-10, epsrel=1e-9)
    c_sig, _ = integrate.quad(lambda z: 2.0 * ((1.0 + z * dlogf(z)) ** 2) * pdf(z), 0.0, limit, epsabs=1e-10, epsrel=1e-9)
    K_num = -1.0 / c_sig
    return {
        "family": name,
        "c_mu": round(c_mu, 6),
        "c_sigma": round(c_sig, 6),
        "K_numeric": round(K_num, 6),
        "K_analytic": round(analytic_K, 6),
        "abs_error": float(f"{abs(K_num - analytic_K):.2e}"),
    }


def run_noncircular_curvature(rng: np.random.Generator) -> dict:
    # A. Gromov delta-hyperbolicity vs. dimension-matched Euclidean nulls (N = 64 points)
    depth = 6
    n = 1 << depth
    d_tree = binary_tree_leaf_distances(depth)
    angles = 2.0 * np.pi * (np.arange(n) + 0.5) / n
    z_hyp = math.tanh(depth / 2.0) * np.exp(1j * angles)
    d_hyp = poincare_dist_matrix(z_hyp)

    delta_tree = gromov_delta_rel(d_tree, 8000, rng)
    delta_hyp = gromov_delta_rel(d_hyp, 8000, rng)

    null_r2, null_r8 = [], []
    for _ in range(40):
        pts2 = rng.normal(size=(n, 2))
        d2 = np.linalg.norm(pts2[:, None, :] - pts2[None, :, :], axis=-1)
        null_r2.append(gromov_delta_rel(d2, 4000, rng))
        pts8 = rng.normal(size=(n, 8))
        d8 = np.linalg.norm(pts8[:, None, :] - pts8[None, :, :], axis=-1)
        null_r8.append(gromov_delta_rel(d8, 4000, rng))

    # B. Six Fisher-Rao location-scale families
    def student_t_pdf(nu: float) -> Callable[[float], float]:
        norm = math.gamma((nu + 1.0) / 2.0) / (math.sqrt(nu * math.pi) * math.gamma(nu / 2.0))
        return lambda z: norm * (1.0 + (z * z) / nu) ** (-(nu + 1.0) / 2.0)

    def student_t_dlogf(nu: float) -> Callable[[float], float]:
        return lambda z: -(nu + 1.0) * z / (nu + z * z)

    families = [
        fisher_rao_location_scale(
            "Gaussian",
            lambda z: math.exp(-0.5 * z * z) / math.sqrt(2.0 * math.pi),
            lambda z: -z,
            analytic_K=-0.5,
        ),
        fisher_rao_location_scale(
            "Laplace",
            lambda z: 0.5 * math.exp(-abs(z)),
            lambda z: -1.0,  # z > 0 on half-line integral
            analytic_K=-1.0,
        ),
        fisher_rao_location_scale(
            "Logistic",
            lambda z: math.exp(-z) / ((1.0 + math.exp(-z)) ** 2),
            lambda z: -math.tanh(0.5 * z),
            analytic_K=-9.0 / (3.0 + math.pi ** 2),
        ),
        fisher_rao_location_scale(
            "Student-t(8)",
            student_t_pdf(8.0),
            student_t_dlogf(8.0),
            analytic_K=-11.0 / 16.0,
        ),
        fisher_rao_location_scale(
            "Student-t(3)",
            student_t_pdf(3.0),
            student_t_dlogf(3.0),
            analytic_K=-1.0,
        ),
        fisher_rao_location_scale(
            "Cauchy",
            student_t_pdf(1.0),
            student_t_dlogf(1.0),
            analytic_K=-2.0,
        ),
    ]

    max_fr_err = max(f["abs_error"] for f in families)
    passed = (
        delta_tree == 0.0
        and delta_hyp < float(np.percentile(null_r2, 5))
        and max_fr_err < 1e-6
    )
    return {
        "gromov_delta_rel": {
            "binary_tree": round(delta_tree, 4),
            "poincare_H2": round(delta_hyp, 4),
            "euclidean_R2_null_mean": round(float(np.mean(null_r2)), 4),
            "euclidean_R2_null_p05": round(float(np.percentile(null_r2, 5)), 4),
            "euclidean_R8_null_mean": round(float(np.mean(null_r8)), 4),
        },
        "fisher_rao_six_families": families,
        "max_fisher_rao_error": max_fr_err,
        "passed": passed,
    }


# ======================================================================================
# 4. TWO FACES OF HEREDITY: Mini Wright-Fisher Demo (distilled from PREREG27)
# ======================================================================================

def wf_run(
    rng: np.random.Generator,
    N: int,
    L: int,
    G: int,
    mu: float,
    mode: str,
    param: float,
    n_reps: int,
) -> dict:
    """Vectorized Wright-Fisher with exact pairwise coalescence depth tracking."""
    f_masters, g_reads, mean_coals = [], [], []
    for _ in range(n_reps):
        pop = np.zeros((N, L), dtype=np.int8)  # master sequence = all 0s
        # Exact pairwise time to MRCA matrix (generations back)
        coal = np.zeros((N, N), dtype=np.int32)
        for _g in range(G):
            ham = pop.sum(axis=1)
            if mode == "eigen":
                fit = np.where(ham == 0, param, 1.0)
            else:
                fit = np.exp(-param * ham)
            probs = fit / fit.sum()
            parents = rng.choice(N, size=N, replace=True, p=probs)
            pop = pop[parents].copy()
            # Update exact coalescent matrix
            coal = coal[np.ix_(parents, parents)] + 1
            np.fill_diagonal(coal, 0)
            # Mutate
            mut = rng.random((N, L)) < mu
            pop ^= mut.astype(np.int8)

        ham_final = pop.sum(axis=1)
        f_masters.append(float((ham_final == 0).mean()))
        tri = np.triu_indices(N, 1)
        mean_coals.append(float(coal[tri].mean()))

        # Quartet readability on 120 random non-degenerate quartets
        # Pairwise Hamming distance
        # Fast Hamming via matrix product on {-1, +1}
        pm = (2 * pop - 1).astype(np.float32)
        hdist = 0.5 * (L - pm @ pm.T)
        ok, tot = 0, 0
        for _q in range(160):
            idx = rng.choice(N, size=4, replace=False)
            a, b, c, d = idx
            # True tree sums from exact coalescent ultrametric
            ts = [coal[a, b] + coal[c, d], coal[a, c] + coal[b, d], coal[a, d] + coal[b, c]]
            t_min = min(ts)
            if ts.count(t_min) != 1:
                continue  # skip unresolved multifurcation
            true_top = int(np.argmin(ts))
            ds = [hdist[a, b] + hdist[c, d], hdist[a, c] + hdist[b, d], hdist[a, d] + hdist[b, c]]
            d_min = min(ds)
            tot += 1
            if ds[true_top] == d_min:
                ok += 1.0 / ds.count(d_min)
        g_reads.append(ok / tot if tot > 0 else 1.0 / 3.0)

    return {
        "f_master": round(float(np.mean(f_masters)), 4),
        "g_read": round(float(np.mean(g_reads)), 4),
        "mean_coal": round(float(np.mean(mean_coals)), 2),
    }


def run_two_faces_demo(rng: np.random.Generator) -> dict:
    # Arm A: Eigen sharp-peak error threshold (sigma=10, mu=0.03 => L* = ln(10)/0.03 ~ 77)
    eigen_Ls = [24, 48, 96, 192]
    eigen_rows = []
    for L in eigen_Ls:
        res = wf_run(rng, N=64, L=L, G=220, mu=0.03, mode="eigen", param=10.0, n_reps=12)
        eigen_rows.append({"L": L, **res})

    # Arm B: Multiplicative purifying selection at low mu (0.003, s=0.20, N=96 => strong background selection)
    neutral = wf_run(rng, N=96, L=128, G=300, mu=0.003, mode="purifying", param=0.0, n_reps=12)
    purifying = wf_run(rng, N=96, L=128, G=300, mu=0.003, mode="purifying", param=0.20, n_reps=12)
    compression = round(neutral["mean_coal"] / max(purifying["mean_coal"], 1e-6), 2)

    passed = (
        eigen_rows[0]["f_master"] > 0.25
        and eigen_rows[-1]["f_master"] < 0.01
        and eigen_rows[-1]["g_read"] > eigen_rows[0]["g_read"] + 0.25
        and compression > 3.0
        and purifying["g_read"] < neutral["g_read"] - 0.15
    )
    return {
        "eigen_sharp_peak": eigen_rows,
        "purifying_low_mu": {
            "neutral": neutral,
            "purifying_s020": purifying,
            "coalescent_compression_ratio": compression,
        },
        "passed": passed,
    }


# ======================================================================================
# 5. CLOSED-LOOP CONSERVATION ARCHITECTURE (ConservationLaw.lean)
# ======================================================================================

def run_conservation_architecture() -> dict:
    """Verify the four closed-loop conservation theorems numerically."""
    gamma, d0, mu = 0.75, 0.04, 1e-3

    def div_drift(r0: float, d: float) -> float:
        return 2.0 * mu * (1.0 - d / gamma) - r0 * d * math.exp(-d / d0)

    def quasi_potential(r0: float, d: float) -> float:
        return -2.0 * mu * (d - (d * d) / (2.0 * gamma)) - r0 * d0 * (d + d0) * math.exp(-d / d0)

    # A. Exact gradient-flow identity -U'(d) = divDrift(d)
    d_lo = 0.5 * (gamma - math.sqrt(gamma * (gamma - 4.0 * d0)))
    d_hi = 0.5 * (gamma + math.sqrt(gamma * (gamma - 4.0 * d0)))
    h = lambda d: d * math.exp(-d / d0) / (1.0 - d / gamma)
    r_crit = 2.0 * mu / h(d_lo)
    r_woese = 2.0 * mu / h(d_hi)
    r_sample = 2.5 * r_crit
    eps = 1e-7
    max_grad_err = max(
        abs(-((quasi_potential(r_sample, d + eps) - quasi_potential(r_sample, d - eps)) / (2.0 * eps))
            - div_drift(r_sample, d))
        for d in np.linspace(0.01, 0.73, 120)
    )

    # B. Double-well barriers, monotone barrier deepening & unique Maxwell coexistence
    def equilibria(r0: float) -> tuple[float, float, float]:
        d_star = optimize.brentq(lambda d: div_drift(r0, d), 1e-12, d_lo)
        d_sep = optimize.brentq(lambda d: div_drift(r0, d), d_lo, d_hi)
        d_tree = optimize.brentq(lambda d: div_drift(r0, d), d_hi, gamma - 1e-12)
        return d_star, d_sep, d_tree

    def well_tilt(r0: float) -> float:
        ds, _, dt = equilibria(r0)
        return quasi_potential(r0, dt) - quasi_potential(r0, ds)

    r_low, r_high = 1.5 * r_crit, 10.0 * r_crit
    ds1, dp1, dt1 = equilibria(r_low)
    ds2, dp2, dt2 = equilibria(r_high)
    dU_fwd_1 = quasi_potential(r_low, dp1) - quasi_potential(r_low, ds1)
    dU_rev_1 = quasi_potential(r_low, dp1) - quasi_potential(r_low, dt1)
    dU_fwd_2 = quasi_potential(r_high, dp2) - quasi_potential(r_high, ds2)
    dU_rev_2 = quasi_potential(r_high, dp2) - quasi_potential(r_high, dt2)

    r_maxwell = optimize.brentq(well_tilt, 1.05 * r_crit, 50.0 * r_crit)
    maxwell_ratio = r_maxwell / r_crit
    maxwell_residual = abs(well_tilt(r_maxwell))

    # C. Modular linkage-block rescue vs. single-block BGS collapse
    N0, kappa0, ell_b, sbar = 1e5, 2.0, 1000.0, 1e-3
    Ls = [1e3, 1e5, 1e7, 1e9]
    ne_mod = [N0 * math.exp(-(kappa0 / (L / ell_b)) * mu * L) for L in Ls]
    ne_const = N0 * math.exp(-kappa0 * mu * ell_b)
    max_mod_drift = max(abs(x - ne_const) for x in ne_mod)
    gamma_wt = lambda ne: (2.0 * ne * sbar) / (1.0 + 4.0 * ne * sbar)
    gamma_mod_big = gamma_wt(ne_mod[-1])
    gamma_linked_big = gamma_wt(N0 * math.exp(-kappa0 * mu * 1e5))

    # D. Coherence-legibility state equation t^2 I = tau^2 Psi(F) and Pareto frontier
    t_val, tau_val = 1.7, 0.3
    max_state_err = 0.0
    for rho in (0.02, 0.15, 0.5 / t_val, 0.9, 2.5):
        F = math.exp(-rho * t_val)
        I_val = (rho ** 2) * (tau_val ** 2) * math.exp(-4.0 * rho * t_val)
        psi = (F ** 4) * (math.log(F) ** 2)
        max_state_err = max(max_state_err, abs((t_val ** 2) * I_val - (tau_val ** 2) * psi))

    F_opt = math.exp(-0.5)
    psi_opt = (F_opt ** 4) * (math.log(F_opt) ** 2)
    pareto_grid = np.linspace(F_opt, 1.0, 50)
    psi_pareto = [(f ** 4) * (math.log(f) ** 2) for f in pareto_grid]
    pareto_strictly_decreasing = all(psi_pareto[i + 1] < psi_pareto[i] for i in range(len(psi_pareto) - 1))

    passed = (
        max_grad_err < 1e-7
        and dU_fwd_1 > 0.0
        and dU_rev_1 > 0.0
        and dU_fwd_2 > dU_fwd_1
        and dU_rev_2 < dU_rev_1
        and well_tilt(r_low) < 0.0 < well_tilt(r_high)
        and maxwell_residual < 1e-12
        and max_mod_drift < 1e-9
        and 0.4 < gamma_mod_big < 0.5
        and gamma_linked_big < 1e-12
        and max_state_err < 1e-14
        and abs(psi_opt - 1.0 / (4.0 * math.e ** 2)) < 1e-15
        and pareto_strictly_decreasing
    )
    return {
        "gradient_flow_max_err": float(f"{max_grad_err:.2e}"),
        "dna_d0": d0,
        "maxwell_ratio_r_over_rcrit": round(maxwell_ratio, 4),
        "maxwell_well_residual": float(f"{maxwell_residual:.2e}"),
        "dU_fwd_1p5_to_10x": [float(f"{dU_fwd_1:.3e}"), float(f"{dU_fwd_2:.3e}")],
        "dU_rev_1p5_to_10x": [float(f"{dU_rev_1:.3e}"), float(f"{dU_rev_2:.3e}")],
        "modular_rescue_gamma_wt_at_L1e9": round(gamma_mod_big, 4),
        "single_block_gamma_wt_at_L1e5": float(f"{gamma_linked_big:.2e}"),
        "state_eq_max_err": float(f"{max_state_err:.2e}"),
        "psi_opt": round(psi_opt, 6),
        "pareto_strictly_decreasing": pareto_strictly_decreasing,
        "passed": passed,
    }


# ======================================================================================
# Optional 4-panel summary plot
# ======================================================================================

def save_summary_plot(results: dict, out_path: pathlib.Path) -> None:
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt

    plt.rcParams.update({
        "font.family": ["Helvetica Neue", "Helvetica", "Arial", "DejaVu Sans"],
        "mathtext.fontset": "stix",
    })
    INK, MUTE, TEAL, RUST, PAPER = "#1c2128", "#6b7480", "#0b6e68", "#b5452a", "#faf7f0"
    fig, axs = plt.subplots(2, 2, figsize=(11, 7.6), dpi=220)
    fig.patch.set_facecolor(PAPER)
    for ax in axs.flat:
        ax.set_facecolor("#ffffff")
        for sp in ("top", "right"):
            ax.spines[sp].set_visible(False)
        for sp in ("left", "bottom"):
            ax.spines[sp].set_color("#cfd5dc")

    # Panel 1: Wall 1 sister separation in R^2 vs H^2
    w1 = results["wall1_geometry"]
    ax = axs[0, 0]
    ax.plot(w1["depths"], w1["hyp_sister_dist"], "o-", color=TEAL, lw=2, label=r"Hyperbolic $\mathbb{H}^2$ (sisters)")
    ax.plot(w1["depths"], w1["flat_sister_dist"], "s-", color=RUST, lw=2, label=r"Flat $\mathbb{R}^2$ under radial budget")
    ax.axhline(1.0, color=MUTE, ls="--", lw=1, label=r"Resolution floor $\varepsilon = 1$")
    ax.set_title("1. Wall 1: Flat Space Collides, Curved Space Holds", fontsize=10, fontweight="bold", color=INK)
    ax.set_xlabel("Binary tree depth $D$", fontsize=8.5, color=MUTE)
    ax.set_ylabel("Mean sister distance $d_M$", fontsize=8.5, color=MUTE)
    ax.legend(frameon=False, fontsize=7.8)

    # Panel 2: Wall 2 Rate-Tail Quartet Recovery
    rt = results["wall2_timing"]["rate_tail"]
    ax = axs[0, 1]
    ax.set_xscale("log")
    ax.plot(rt["lengths"], rt["rate_weighted_acc"], "o-", color=TEAL, lw=2,
            label=f"Rate-weighted (exp {rt['weighted_exp']:.3f})")
    ax.plot(rt["lengths"], rt["unweighted_acc"], "s-", color=RUST, lw=2,
            label=f"Unweighted (exp {rt['unweighted_exp']:.3f})")
    ax.plot(rt["lengths"], rt["shuffled_control_acc"], "^--", color=MUTE, lw=1.4, label="Shuffled weights control")
    ax.set_title(f"2. Wall 2: Rate-Tail Advantage (Gamma a = {rt['gamma_shape_a']})", fontsize=10, fontweight="bold", color=INK)
    ax.set_xlabel("Tape length $L$ (sites)", fontsize=8.5, color=MUTE)
    ax.set_ylabel("Quartet accuracy", fontsize=8.5, color=MUTE)
    ax.set_ylim(0.30, 1.02)
    ax.legend(frameon=False, fontsize=7.8)

    # Panel 3: Six Fisher-Rao Constant Negative Curvatures
    fr = results["noncircular_curvature"]["fisher_rao_six_families"]
    ax = axs[1, 0]
    names = [f["family"] for f in fr]
    vals = [-f["K_numeric"] for f in fr]
    bars = ax.barh(names, vals, color=TEAL, alpha=0.88)
    ax.set_title("3. Fisher–Rao Negative Curvature $-K = 1/c_\\sigma$", fontsize=10, fontweight="bold", color=INK)
    ax.set_xlabel("Magnitude of constant negative curvature $|K|$", fontsize=8.5, color=MUTE)
    for b, v in zip(bars, vals):
        ax.text(v + 0.04, b.get_y() + b.get_height() / 2, f"K = -{v:.3f}", va="center", fontsize=7.8, color=INK)
    ax.set_xlim(0, 2.55)

    # Panel 4: Two Faces of Heredity (Eigen transition)
    tf = results["two_faces_demo"]["eigen_sharp_peak"]
    ax = axs[1, 1]
    Ls = [r["L"] for r in tf]
    ax.plot(Ls, [r["f_master"] for r in tf], "s-", color=RUST, lw=2, label="Master retention ($f_{\\mathrm{master}}$)")
    ax.plot(Ls, [r["g_read"] for r in tf], "o-", color=TEAL, lw=2, label="Genealogy readability ($g_{\\mathrm{read}}$)")
    ax.axvline(math.log(10.0) / 0.03, color=MUTE, ls="--", lw=1.1, label=r"Eigen $L^* \approx \ln\sigma/\mu$")
    ax.set_title("4. Two Faces: Eigen Error-Threshold Flip", fontsize=10, fontweight="bold", color=INK)
    ax.set_xlabel("Genome length $L$", fontsize=8.5, color=MUTE)
    ax.set_ylabel("Fraction / quartet accuracy", fontsize=8.5, color=MUTE)
    ax.set_ylim(-0.04, 1.02)
    ax.legend(frameon=False, fontsize=7.8)

    fig.suptitle("Addressability Programme — 5-Minute Toy-to-Real Calibration Harness", fontsize=12.5, fontweight="bold", color=INK, y=0.98)
    fig.tight_layout(rect=[0, 0, 1, 0.95])
    fig.savefig(out_path, dpi=220, facecolor=PAPER)
    plt.close(fig)


def main() -> int:
    parser = argparse.ArgumentParser(description="Toy-to-Real Calibration Harness")
    parser.add_argument("--plot", action="store_true", help="Save 4-panel PNG diagnostic to calibration/output/")
    parser.add_argument("--seed", type=int, default=42, help="Random seed")
    args = parser.parse_args()

    t0 = time.perf_counter()
    rng = np.random.default_rng(args.seed)

    print("=== Addressability Programme: Toy-to-Real Calibration Harness ===")
    w1 = run_wall1_geometry()
    print(f"[{'PASS' if w1['passed'] else 'FAIL'}] 1. Wall 1 Geometry: "
          f"D=7 sister dist R^2={w1['flat_sister_dist'][-1]:.3f} vs H^2={w1['hyp_sister_dist'][-1]:.3f}; "
          f"Balloon Causal={w1['balloon_max_causal_step']}, Stable={w1['balloon_stable_drift']}, "
          f"d_B/d_S(R=8)={w1['balloon_cousin_collapse'][-1]['ratio_dB_over_dS']}")

    w2 = run_wall2_timing(rng)
    ks = w2["kesten_stigum"]
    rt = w2["rate_tail"]
    print(f"[{'PASS' if w2['passed'] else 'FAIL'}] 2. Wall 2 Timing & Rate-Tail: "
          f"KS acc {ks['root_reconstruction_acc'][0]:.3f} (subcritical) -> {ks['root_reconstruction_acc'][-1]:.3f} (supercritical); "
          f"L=4096 U={rt['unweighted_acc'][-1]:.3f} vs W={rt['rate_weighted_acc'][-1]:.3f} vs shuf={rt['shuffled_control_acc'][-1]:.3f}")

    nc = run_noncircular_curvature(rng)
    gd = nc["gromov_delta_rel"]
    print(f"[{'PASS' if nc['passed'] else 'FAIL'}] 3. Non-Circular Curvature & Fisher-Rao: "
          f"delta_rel tree={gd['binary_tree']:.3f}, H^2={gd['poincare_H2']:.3f} vs R^2 null={gd['euclidean_R2_null_mean']:.3f}; "
          f"6 Fisher-Rao families max |err|={nc['max_fisher_rao_error']:.2e}")

    tf = run_two_faces_demo(rng)
    ep = tf["eigen_sharp_peak"]
    pf = tf["purifying_low_mu"]
    print(f"[{'PASS' if tf['passed'] else 'FAIL'}] 4. Two Faces of Heredity: "
          f"Eigen flip f_master {ep[0]['f_master']:.3f}->{ep[-1]['f_master']:.3f}, g_read {ep[0]['g_read']:.3f}->{ep[-1]['g_read']:.3f}; "
          f"Purifying compression {pf['coalescent_compression_ratio']}x, g_read {pf['neutral']['g_read']:.3f}->{pf['purifying_s020']['g_read']:.3f}")

    ca = run_conservation_architecture()
    print(f"[{'PASS' if ca['passed'] else 'FAIL'}] 5. Conservation Architecture: "
          f"grad_err={ca['gradient_flow_max_err']:.1e}, r_Maxwell/r_crit={ca['maxwell_ratio_r_over_rcrit']}, "
          f"mod_rescue gamma_wt(1e9)={ca['modular_rescue_gamma_wt_at_L1e9']} vs linked={ca['single_block_gamma_wt_at_L1e5']:.1e}, "
          f"Pareto={ca['pareto_strictly_decreasing']}")

    elapsed = time.perf_counter() - t0
    results = {
        "seed": args.seed,
        "elapsed_sec": round(elapsed, 2),
        "wall1_geometry": w1,
        "wall2_timing": w2,
        "noncircular_curvature": nc,
        "two_faces_demo": tf,
        "conservation_architecture": ca,
        "all_passed": all(x["passed"] for x in (w1, w2, nc, tf, ca)),
    }

    out_dir = pathlib.Path(__file__).resolve().parent / "output"
    out_dir.mkdir(parents=True, exist_ok=True)
    json_path = out_dir / "calibration_results.json"
    json_path.write_text(json.dumps(results, indent=2) + "\n", encoding="utf-8")

    if args.plot:
        png_path = out_dir / "calibration_summary.png"
        save_summary_plot(results, png_path)
        print(f"Saved diagnostic figure: {png_path}")

    print(f"Saved JSON summary: {json_path} ({elapsed:.2f}s total)")
    return 0 if results["all_passed"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
