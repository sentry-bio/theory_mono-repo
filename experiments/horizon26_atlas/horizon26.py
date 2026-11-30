"""PREREG26: 4-mer Atlas genealogical horizon, ancestor-aware collapse depth, and Archaea diagnostic.

Uses the frozen 136-D whitened 4-mer base map (catalogue_coordinates.npz, NO learned projection)
and GTDB r220 reference trees (bac120_r220.tree, ar53_r220.tree).

Usage (from experiments/horizon26_atlas):
    python3 horizon26.py
"""
import hashlib
import json
import os
import sys
import time
import numpy as np
from scipy.stats import spearmanr

HERE = os.path.dirname(os.path.abspath(__file__))
ATLAS_SCRIPTS = os.path.join(os.path.dirname(HERE), "closure", "atlas")
sys.path.insert(0, ATLAS_SCRIPTS)
import atlas_data as AD  # noqa: E402

INPUTS = "/Users/rohitfenn/Documents/addressability-atlas-inputs"
AD.A = INPUTS


def sha(path):
    return hashlib.sha256(open(path, "rb").read()).hexdigest()


def load_raw_domain(dom, Z_acc, Z_z):
    """Join frozen raw 136-D z (NO domain projection) to GTDB r220 tree."""
    tree_path = os.path.join(INPUTS, f"{'bac120' if dom == 'bac' else 'ar53'}_r220.tree")
    T = AD.build(tree_path)
    leaf_of = {AD.core(T["name"][v]): v for v in np.flatnonzero(T["is_leaf"])}
    rows, leaves, seen = [], [], set()
    for i, a in enumerate(Z_acc):
        v = leaf_of.get(AD.core(str(a)))
        if v is not None and v not in seen:
            rows.append(i)
            leaves.append(v)
            seen.add(v)
    rows = np.array(rows, dtype=np.int64)
    leaves = np.array(leaves, dtype=np.int64)
    X = Z_z[rows].astype(np.float64)
    # Build leaf_to_idx mapping
    node_to_idx = np.full(len(T["parent"]), -1, dtype=np.int64)
    node_to_idx[leaves] = np.arange(len(leaves), dtype=np.int64)
    return X, leaves, T, node_to_idx


def build_subtree_lists(T, node_to_idx):
    """Post-order traversal returning children list and matched-leaf lists (with distances to node) for every node."""
    N = len(T["parent"])
    children = [[] for _ in range(N)]
    for v in range(1, N):
        children[T["parent"][v]].append(v)
    # Compute topological post-order iteratively
    order = []
    stack = [0]
    while stack:
        u = stack.pop()
        order.append(u)
        for c in children[u]:
            stack.append(c)
    order.reverse()
    # Store matched leaf indices (into X) and counts per node
    leaf_idx_under = [None] * N
    for u in order:
        if not children[u]:
            idx = node_to_idx[u]
            leaf_idx_under[u] = np.array([idx], dtype=np.int32) if idx >= 0 else np.empty(0, dtype=np.int32)
        else:
            parts = [leaf_idx_under[c] for c in children[u] if len(leaf_idx_under[c]) > 0]
            leaf_idx_under[u] = np.concatenate(parts) if parts else np.empty(0, dtype=np.int32)
    return children, leaf_idx_under


def isotonic_decreasing(y, w):
    """Weighted pool-adjacent-violators for monotone NON-INCREASING sequence."""
    blocks = [[float(yi), float(wi), 1] for yi, wi in zip(y, w)]
    i = 0
    while i < len(blocks) - 1:
        if blocks[i][0] < blocks[i + 1][0]:
            w_tot = blocks[i][1] + blocks[i + 1][1]
            v_new = (blocks[i][0] * blocks[i][1] + blocks[i + 1][0] * blocks[i + 1][1]) / w_tot
            blocks[i] = [v_new, w_tot, blocks[i][2] + blocks[i + 1][2]]
            blocks.pop(i + 1)
            if i > 0:
                i -= 1
        else:
            i += 1
    out = []
    for val, _, cnt in blocks:
        out.extend([val] * cnt)
    return np.array(out)


def crossing_depth(t_vals, y_iso, level):
    """Interpolated crossing depth (in log t) where monotone-decreasing y_iso crosses `level`."""
    if len(t_vals) < 2:
        return None
    if y_iso[0] < level or y_iso[-1] > level:
        return None
    for i in range(len(t_vals) - 1):
        if y_iso[i] >= level >= y_iso[i + 1]:
            if abs(y_iso[i] - y_iso[i + 1]) < 1e-12:
                return float(t_vals[i])
            frac = (y_iso[i] - level) / (y_iso[i] - y_iso[i + 1])
            return float(np.exp(np.log(t_vals[i]) + frac * (np.log(t_vals[i + 1]) - np.log(t_vals[i]))))
    return None


def sample_and_score_quartets(X, leaves, T, children, leaf_idx_under, tau_lo, tau_hi, seed):
    """Part 1: Sample depth-balanced quartets across 12 log-spaced depth bins in [0.02, 2.0] and score 4-point."""
    rng = np.random.default_rng(seed)
    edges_bins = np.geomspace(0.02, 2.0, 13)  # 12 bins
    N = len(T["parent"])
    depth = T["depth"]
    blen = T["blen"]
    parent = T["parent"]

    # Collect candidate internal edges (u -> parent[u]) with blen[u] in [tau_lo, tau_hi]
    # where u has >= 2 child subtrees with leaves, and parent[u] has a sibling subtree with leaves, and parent[parent[u]] exists
    cands = []
    for u in range(1, N):
        tau = blen[u]
        if tau < tau_lo or tau > tau_hi:
            continue
        ch_u = [c for c in children[u] if len(leaf_idx_under[c]) > 0]
        if len(ch_u) < 2:
            continue
        p = parent[u]
        if p <= 0:
            continue
        # Sister subtrees of u under p
        sis = [c for c in children[p] if c != u and len(leaf_idx_under[c]) > 0]
        if not sis:
            continue
        # Need outgroup above p as well (from parent[p]'s other children, or another sister if polytomy)
        gp = parent[p]
        out = [c for c in children[gp] if c != p and len(leaf_idx_under[c]) > 0] if gp >= 0 else []
        if not out:
            continue
        # Approximate depth of leaves under u relative to u
        lv_u = leaf_idx_under[u]
        d_u = depth[leaves[lv_u]] - depth[u]
        t_approx = float(np.median(d_u))
        if t_approx < 0.01 or t_approx > 3.0:
            continue
        cands.append((u, p, ch_u, sis, out, float(tau)))

    rng.shuffle(cands)
    per_bin = [[] for _ in range(12)]
    CAP = 300

    for u, p, ch_u, sis, out, tau in cands:
        if all(len(b) >= CAP for b in per_bin):
            break
        # Pick 2 distinct child subtrees of u for A, B; 1 sister for C; 1 outgroup for D
        cA, cB = rng.choice(len(ch_u), size=2, replace=False)
        lvA = leaf_idx_under[ch_u[cA]]
        lvB = leaf_idx_under[ch_u[cB]]
        lvC = leaf_idx_under[sis[rng.integers(len(sis))]]
        lvD = leaf_idx_under[out[rng.integers(len(out))]]
        # Try up to 4 draws per edge to get a depth-balanced quartet
        for _ in range(4):
            ia = int(lvA[rng.integers(len(lvA))])
            ib = int(lvB[rng.integers(len(lvB))])
            ic = int(lvC[rng.integers(len(lvC))])
            id_ = int(lvD[rng.integers(len(lvD))])
            la = float(depth[leaves[ia]] - depth[u])
            lb = float(depth[leaves[ib]] - depth[u])
            lc = float(depth[leaves[ic]] - depth[p])
            ld = float(depth[leaves[id_]] - depth[p])  # distance from p to D (via gp)
            # True path length from p to D is depth[D] + depth[p] - 2*depth[lca(p, D)]
            gp = parent[p]
            ld_true = float(depth[leaves[id_]] + depth[p] - 2.0 * depth[gp])
            tips = np.array([la, lb, lc, ld_true])
            if tips.min() <= 1e-6:
                continue
            if tips.max() / tips.min() > 2.0:
                continue
            t_mean = float(tips.mean())
            bi = int(np.searchsorted(edges_bins, t_mean, side="right") - 1)
            if 0 <= bi < 12 and len(per_bin[bi]) < CAP:
                per_bin[bi].append((ia, ib, ic, id_, t_mean, tau))
                break

    # Score Euclidean 4-point on raw 136-D X
    bins_out = []
    for bi in range(12):
        qs = per_bin[bi]
        if not qs:
            bins_out.append(dict(bin=bi, lo=float(edges_bins[bi]), hi=float(edges_bins[bi+1]), n=0))
            continue
        ok = 0
        ts, taus = [], []
        for ia, ib, ic, id_, tm, tau in qs:
            va, vb, vc, vd = X[ia], X[ib], X[ic], X[id_]
            dab = np.linalg.norm(va - vb)
            dcd = np.linalg.norm(vc - vd)
            dac = np.linalg.norm(va - vc)
            dbd = np.linalg.norm(vb - vd)
            dad = np.linalg.norm(va - vd)
            dbc = np.linalg.norm(vb - vc)
            s0 = dab + dcd
            s1 = dac + dbd
            s2 = dad + dbc
            ok += int(s0 < s1 and s0 < s2)
            ts.append(tm)
            taus.append(tau)
        bins_out.append(dict(
            bin=bi, lo=float(edges_bins[bi]), hi=float(edges_bins[bi+1]),
            n=len(qs), t_mean=float(np.mean(ts)), tau_mean=float(np.mean(taus)),
            acc=ok / len(qs),
        ))

    pop = [b for b in bins_out if b["n"] >= 30]
    t_pop = np.array([b["t_mean"] for b in pop])
    y_pop = np.array([b["acc"] for b in pop])
    w_pop = np.array([b["n"] for b in pop])
    y_iso = isotonic_decreasing(y_pop, w_pop) if len(pop) >= 2 else y_pop
    rho = float(spearmanr(t_pop, y_pop).statistic) if len(pop) >= 3 else None
    return dict(
        bins=bins_out,
        n_total=sum(b["n"] for b in bins_out),
        spearman_rho=rho,
        t_080=crossing_depth(t_pop, y_iso, 0.80),
        t_075=crossing_depth(t_pop, y_iso, 0.75),
        t_060=crossing_depth(t_pop, y_iso, 0.60),
    )


def ledoit_wolf_precision(X_centered):
    """Closed-form Ledoit–Wolf shrinkage toward scaled identity, returning inverse covariance (d x d)."""
    n, d = X_centered.shape
    S = (X_centered.T @ X_centered) / max(n, 1)
    mu = np.trace(S) / d
    # Oracle Approximating Shrinkage (OAS) / LW closed form
    trS2 = np.sum(S * S)
    num = (1.0 - 2.0 / d) * trS2 + (np.trace(S) ** 2)
    den = (n + 1.0 - 2.0 / d) * (trS2 - (np.trace(S) ** 2) / d)
    alpha = float(np.clip(num / max(den, 1e-12), 0.05, 1.0)) if den > 1e-12 else 1.0
    Sig = (1.0 - alpha) * S + alpha * mu * np.eye(d)
    return np.linalg.inv(Sig)


def score_split_readers(VA, VB, rng):
    """Score pairwise 4-pt, LOO Euclidean centroid, LOO shrinkage-Mahalanobis centroid, and size-matched centroid."""
    nA, nB = len(VA), len(VB)
    V = np.vstack([VA, VB])
    side = np.array([True] * nA + [False] * nB)

    # 1. Pairwise 4-point (100 random quartets)
    nq = 100
    a1 = rng.integers(0, nA, nq); a2 = (a1 + rng.integers(1, nA, nq)) % nA
    b1 = rng.integers(0, nB, nq); b2 = (b1 + rng.integers(1, nB, nq)) % nB
    dab = np.linalg.norm(VA[a1] - VA[a2], axis=1)
    dcd = np.linalg.norm(VB[b1] - VB[b2], axis=1)
    dac = np.linalg.norm(VA[a1] - VB[b1], axis=1)
    dbd = np.linalg.norm(VA[a2] - VB[b2], axis=1)
    dad = np.linalg.norm(VA[a1] - VB[b2], axis=1)
    dbc = np.linalg.norm(VA[a2] - VB[b1], axis=1)
    acc_4pt = float(((dab + dcd < dac + dbd) & (dab + dcd < dad + dbc)).mean())

    # 2. LOO Euclidean centroid
    sA, sB = VA.sum(0), VB.sum(0)
    ok_euc = 0
    for i in range(nA):
        cA = (sA - VA[i]) / (nA - 1); cB = sB / nB
        ok_euc += int(np.sum((VA[i] - cA) ** 2) < np.sum((VA[i] - cB) ** 2))
    for i in range(nB):
        cA = sA / nA; cB = (sB - VB[i]) / (nB - 1)
        ok_euc += int(np.sum((VB[i] - cB) ** 2) < np.sum((VB[i] - cA) ** 2))
    acc_euc = ok_euc / (nA + nB)

    # 3. LOO shrinkage-Mahalanobis centroid (pooled within-clade LW covariance)
    cA_all, cB_all = VA.mean(0), VB.mean(0)
    Xc = np.vstack([VA - cA_all, VB - cB_all])
    Prec = ledoit_wolf_precision(Xc)
    ok_lw = 0
    for i in range(nA):
        cA = (sA - VA[i]) / (nA - 1); cB = sB / nB
        dA = VA[i] - cA; dB = VA[i] - cB
        ok_lw += int(float(dA @ Prec @ dA) < float(dB @ Prec @ dB))
    for i in range(nB):
        cA = sA / nA; cB = (sB - VB[i]) / (nB - 1)
        dA = VB[i] - cA; dB = VB[i] - cB
        ok_lw += int(float(dB @ Prec @ dB) < float(dA @ Prec @ dA))
    acc_lw = ok_lw / (nA + nB)

    # 4. Size-matched LOO Euclidean centroid (10 leaves per side if available, else min(nA,nB))
    m = min(10, nA, nB)
    iA = rng.choice(nA, m, replace=False)
    iB = rng.choice(nB, m, replace=False)
    MA, MB = VA[iA], VB[iB]
    msA, msB = MA.sum(0), MB.sum(0)
    ok_m = 0
    for i in range(m):
        ok_m += int(np.sum((MA[i] - (msA - MA[i]) / (m - 1)) ** 2) < np.sum((MA[i] - msB / m) ** 2))
        ok_m += int(np.sum((MB[i] - (msB - MB[i]) / (m - 1)) ** 2) < np.sum((MB[i] - msA / m) ** 2))
    acc_matched = ok_m / (2 * m)

    return acc_4pt, acc_euc, acc_lw, acc_matched


def run_splits(X, leaves, T, children, leaf_idx_under, dom, seed):
    """Part 2: Ancestor-aware vs pairwise horizon across internal tree splits."""
    rng = np.random.default_rng(seed)
    edges_bins = np.geomspace(0.05, 2.0, 11)  # 10 bins
    min_side = 10 if dom == "bac" else 6
    CAP_BIN = 40
    CAP_LEAVES = 60
    N = len(T["parent"])
    depth = T["depth"]

    cands = []
    for u in range(1, N):
        ch = [c for c in children[u] if len(leaf_idx_under[c]) >= min_side]
        if len(ch) < 2:
            continue
        # Take two largest child clades
        ch.sort(key=lambda c: -len(leaf_idx_under[c]))
        lvA, lvB = leaf_idx_under[ch[0]], leaf_idx_under[ch[1]]
        dA = float(np.mean(depth[leaves[lvA]] - depth[u]))
        dB = float(np.mean(depth[leaves[lvB]] - depth[u]))
        t_split = 0.5 * (dA + dB)
        bi = int(np.searchsorted(edges_bins, t_split, side="right") - 1)
        if 0 <= bi < 10:
            cands.append((bi, t_split, lvA, lvB))

    rng.shuffle(cands)
    per_bin = [[] for _ in range(10)]
    for bi, t_split, lvA, lvB in cands:
        if len(per_bin[bi]) < CAP_BIN:
            per_bin[bi].append((t_split, lvA, lvB))

    bins_out = []
    for bi in range(10):
        sp = per_bin[bi]
        if not sp:
            bins_out.append(dict(bin=bi, lo=float(edges_bins[bi]), hi=float(edges_bins[bi+1]), n=0))
            continue
        ts, p4s, eucs, lws, mats = [], [], [], [], []
        for t_split, lvA, lvB in sp:
            iA = rng.choice(lvA, CAP_LEAVES, replace=False) if len(lvA) > CAP_LEAVES else lvA
            iB = rng.choice(lvB, CAP_LEAVES, replace=False) if len(lvB) > CAP_LEAVES else lvB
            a4, ae, al, am = score_split_readers(X[iA], X[iB], rng)
            ts.append(t_split); p4s.append(a4); eucs.append(ae); lws.append(al); mats.append(am)
        bins_out.append(dict(
            bin=bi, lo=float(edges_bins[bi]), hi=float(edges_bins[bi+1]), n=len(sp),
            t_mean=float(np.mean(ts)),
            pairwise_4pt=float(np.mean(p4s)),
            centroid_euc=float(np.mean(eucs)),
            centroid_lw=float(np.mean(lws)),
            centroid_matched=float(np.mean(mats)),
        ))

    pop = [b for b in bins_out if b["n"] >= 5]
    t_pop = np.array([b["t_mean"] for b in pop])
    w_pop = np.array([b["n"] for b in pop])
    summary = dict(bins=bins_out, n_total=sum(b["n"] for b in bins_out))
    for k in ("pairwise_4pt", "centroid_euc", "centroid_lw", "centroid_matched"):
        y = np.array([b[k] for b in pop])
        yi = isotonic_decreasing(y, w_pop) if len(pop) >= 2 else y
        summary[k] = dict(
            spearman_rho=float(spearmanr(t_pop, y).statistic) if len(pop) >= 3 else None,
            t_080=crossing_depth(t_pop, yi, 0.80),
            t_075=crossing_depth(t_pop, yi, 0.75),
        )
    return summary


def domain_variogram_and_anisotropy(X, leaves, T, seed):
    """Part 3: Raw 136-D variogram & covariance anisotropy (effective rank) for Bacteria vs Archaea."""
    rng = np.random.default_rng(seed)
    n = len(X)
    # Sample 60,000 random pairs + local pairs along tree
    i1 = rng.integers(0, n, 60000)
    j1 = rng.integers(0, n, 60000)
    m = i1 != j1
    i1, j1 = i1[m], j1[m]
    tau = AD.patristic(T, leaves[i1], leaves[j1])
    d2 = np.sum((X[i1] - X[j1]) ** 2, axis=1)
    edges = np.geomspace(0.01, 3.0, 17)
    vbins = []
    for k in range(len(edges) - 1):
        mk = (tau >= edges[k]) & (tau < edges[k + 1])
        if mk.sum() >= 30:
            vbins.append(dict(
                t_mean=float(np.exp(np.log(tau[mk]).mean())),
                n=int(mk.sum()),
                msd=float(d2[mk].mean()),
            ))
    # Domain covariance effective rank
    sub = X[rng.choice(n, min(n, 5000), replace=False)]
    Sig = np.cov(sub.T)
    tr = float(np.trace(Sig))
    tr2 = float(np.sum(Sig * Sig))
    eff_rank = (tr * tr) / max(tr2, 1e-12)
    evals = np.linalg.eigvalsh(Sig)[::-1]
    top10_frac = float(evals[:10].sum() / max(evals.sum(), 1e-12))
    return dict(n_genomes=n, total_var=tr, eff_rank=eff_rank, top10_var_frac=top10_frac, variogram=vbins)


def main():
    t0 = time.time()
    with open(f"{HERE}/run.log", "a") as log:
        log.write(f"--- PREREG26 run: {time.strftime('%Y-%m-%d %H:%M:%S %Z')} ---\nfrozen sha256:\n")
        for f in (os.path.abspath(__file__), f"{HERE}/PREREG26_atlas_horizon.md"):
            log.write(f"{sha(f)}  {os.path.basename(f)}\n")

    Z = np.load(os.path.join(INPUTS, "catalogue_coordinates.npz"))
    Z_acc, Z_z = Z["accession"], Z["z"]
    print(f"Loaded frozen base map: {Z_z.shape} ({time.time()-t0:.1f}s)", flush=True)

    out = {}
    for dom in ("bac", "ar"):
        X, leaves, T, node_to_idx = load_raw_domain(dom, Z_acc, Z_z)
        children, leaf_idx_under = build_subtree_lists(T, node_to_idx)
        print(f"\n=== {dom.upper()}: {len(X)} matched genomes on GTDB r220 ({time.time()-t0:.1f}s) ===", flush=True)
        q_matched = sample_and_score_quartets(X, leaves, T, children, leaf_idx_under, 0.05, 0.20, 2601)
        q_broad = sample_and_score_quartets(X, leaves, T, children, leaf_idx_under, 0.05, 10.0, 26011)
        splits = run_splits(X, leaves, T, children, leaf_idx_under, dom, 2602)
        diag = domain_variogram_and_anisotropy(X, leaves, T, 2603)
        out[dom] = dict(quartets_matched=q_matched, quartets_broad=q_broad, splits=splits, diagnostic=diag)

        print(f"  [{dom}] Quartets (tau in [0.05,0.20], n={q_matched['n_total']}): rho={q_matched['spearman_rho']} t_080={q_matched['t_080']} t_075={q_matched['t_075']}")
        for b in q_matched["bins"]:
            if b["n"] > 0:
                print(f"    bin {b['bin']:2d} [{b['lo']:.3f},{b['hi']:.3f}) n={b['n']:3d} t={b['t_mean']:.3f} tau={b['tau_mean']:.3f} acc={b['acc']:.3f}")
        print(f"  [{dom}] Splits (n={splits['n_total']}): 4pt t_080={splits['pairwise_4pt']['t_080']} | euc t_080={splits['centroid_euc']['t_080']} | lw t_080={splits['centroid_lw']['t_080']}")
        for b in splits["bins"]:
            if b["n"] > 0:
                print(f"    bin {b['bin']:2d} [{b['lo']:.3f},{b['hi']:.3f}) n={b['n']:2d} t={b['t_mean']:.3f} 4pt={b['pairwise_4pt']:.3f} euc={b['centroid_euc']:.3f} lw={b['centroid_lw']:.3f} mat={b['centroid_matched']:.3f}")
        print(f"  [{dom}] Diag: total_var={diag['total_var']:.2f} eff_rank={diag['eff_rank']:.1f} top10_frac={diag['top10_var_frac']:.3f}", flush=True)

    # Score registered verdicts A1, A2, A3
    bm = out["bac"]["quartets_matched"]
    b_pop = [b for b in bm["bins"] if b["n"] >= 30]
    a1_shallow = any(b["t_mean"] < 0.08 and b["acc"] >= 0.85 for b in b_pop)
    a1_mono = (bm["spearman_rho"] is not None) and (bm["spearman_rho"] <= -0.85)
    a1_cross = (bm["t_075"] is not None) and (0.10 <= bm["t_075"] <= 0.35)
    a1_deep = all(b["acc"] < 0.55 for b in b_pop if b["t_mean"] >= 1.0) and any(b["t_mean"] >= 1.0 for b in b_pop)
    a1 = a1_shallow and a1_mono and a1_cross and a1_deep

    bs = out["bac"]["splits"]
    bs_pop = [b for b in bs["bins"] if b["n"] >= 5 and b["t_mean"] >= 0.10]
    a2_beats = all(b["centroid_euc"] > b["pairwise_4pt"] for b in bs_pop)
    t80_euc = bs["centroid_euc"]["t_080"]
    t80_4pt = bs["pairwise_4pt"]["t_080"]
    a2_ext = (t80_euc is not None) and (t80_4pt is not None) and (t80_euc >= 1.5 * t80_4pt)
    a2_collapse = (bs["centroid_euc"]["spearman_rho"] is not None) and (bs["centroid_euc"]["spearman_rho"] <= -0.75) and (t80_euc is not None)
    a2 = a2_beats and a2_ext and a2_collapse

    as_ = out["ar"]["splits"]
    as_pop = [b for b in as_["bins"] if b["n"] >= 5]
    a3_mono = (
        (out["ar"]["quartets_broad"]["spearman_rho"] or 0) <= -0.70
        and (as_["centroid_euc"]["spearman_rho"] or 0) <= -0.70
    )
    a3_c_beats = sum(1 for b in as_pop if b["centroid_euc"] > b["pairwise_4pt"]) >= 0.75 * len(as_pop)
    ar_deep = [b for b in as_pop if b["t_mean"] >= 0.30]
    lw_gain = float(np.mean([b["centroid_lw"] - b["centroid_euc"] for b in ar_deep])) if ar_deep else 0.0
    a3_lw = lw_gain >= 0.02
    a3 = a3_mono and a3_c_beats and a3_lw

    verdicts = dict(
        A1_pairwise_horizon=a1,
        A1_details=dict(shallow=a1_shallow, mono=a1_mono, cross=a1_cross, deep=a1_deep, t_075=bm["t_075"], t_080=bm["t_080"]),
        A2_centroid_horizon=a2,
        A2_details=dict(beats=a2_beats, ext=a2_ext, collapse=a2_collapse, t80_4pt=t80_4pt, t80_euc=t80_euc),
        A3_archaea=a3,
        A3_details=dict(mono=a3_mono, centroid_beats_4pt=a3_c_beats, lw_deep_gain=lw_gain, lw_pass=a3_lw),
        overall="HORIZON AND COLLAPSE MEASURED" if (a1 and a2) else "NOT AS REGISTERED",
    )
    out["verdicts"] = verdicts
    print(f"\nVERDICTS: {verdicts}", flush=True)
    json.dump(out, open(f"{HERE}/horizon26_results.json", "w"), indent=1)
    print(f"done ({time.time()-t0:.1f}s)", flush=True)


if __name__ == "__main__":
    main()
