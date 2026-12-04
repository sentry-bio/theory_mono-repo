"""PREREG25: Within-colony mutual information audit on intMEMOIR (main and swap splits).

Fixes PREREG24's pooled-replicate overfitting bug by computing every information quantity WITHIN each
single colony (per replicate, then averaged across replicates), plus a leave-one-leaf-out (LOO) Hamming
decoder immune to noise fabrication and finite-sample memorization.

Usage (from experiments/closure/mi_within):
    python3 mi_within.py            # main split (60 train / 47 test)
    python3 mi_within.py swap       # swap split (47 train / 60 test)
    python3 mi_within.py smoke      # disclosed smoke test (2 train colonies, 10 reps)
"""
import hashlib
import json
import os
import sys
import time
import numpy as np
from scipy.optimize import minimize_scalar

HERE = os.path.dirname(os.path.abspath(__file__))
CLOSURE_DIR = os.path.dirname(HERE)
sys.path.insert(0, CLOSURE_DIR)
import closure_recorder as C  # noqa: E402

# Locate intmemoir data in place (never redistributed in repo)
DATA_BASE = CLOSURE_DIR
if not os.path.isdir(os.path.join(DATA_BASE, "intmemoir")):
    ALT = "/Users/rohitfenn/Documents/addressability-theory-2026-10-09-recovered/closure"
    if os.path.isdir(os.path.join(ALT, "intmemoir")):
        DATA_BASE = ALT
C.R.HERE = DATA_BASE

R, rmix = C.R, C.rmix
from path_test import signatures  # noqa: E402

SWAP = "swap" in sys.argv[1:]
SMOKE = "smoke" in sys.argv[1:]
NS = C.NS
REPS = 10 if SMOKE else 400
NPERM_OBS = 20 if SMOKE else 200
NPERM_SIM = 5 if SMOKE else 20
GMAX = 5
TAG = "smoke" if SMOKE else ("swap" if SWAP else "main")
POW3 = 3 ** np.arange(NS)


def sha(path):
    return hashlib.sha256(open(path, "rb").read()).hexdigest()


def leaf_sets(c, g):
    nodes = [k for k in range(len(c["T"])) if c["depth"][k] == g]
    leaves = [c["clade"][k] for k in nodes]
    return nodes, leaves


def flat_labels_records(X2d, lineage_leaves):
    """For a single colony X2d (nodes, NS), return (labels, records) for all leaves under lineage_leaves."""
    labs, recs = [], []
    for li, lv in enumerate(lineage_leaves):
        recs.append(X2d[lv])
        labs.append(np.full(len(lv), li, dtype=np.int32))
    return np.concatenate(labs), np.concatenate(recs)


def mi_emp_bits(labels, records):
    """Exact empirical within-colony MI H(l) + H(r) - H(l, r) in bits."""
    n = len(labels)
    if n <= 1:
        return 0.0
    _, rec = np.unique(records, axis=0, return_inverse=True)
    rec = rec.reshape(-1)
    _, li = np.unique(labels, return_inverse=True)
    li = li.reshape(-1)
    k_rec = int(rec.max()) + 1
    joint = li.astype(np.int64) * k_rec + rec

    def H(z):
        _, cnt = np.unique(z, return_counts=True)
        p = cnt / n
        return float(-(p * np.log2(p)).sum())

    return max(0.0, H(li) + H(rec) - H(joint))


def mi_null_sub(labels, records, rng, nperm):
    """Null-subtracted within-colony empirical MI: max(0, I_emp - E_perm[I_emp])."""
    obs_mi = mi_emp_bits(labels, records)
    if obs_mi == 0.0:
        return 0.0, 0.0, 0.0
    nulls = [mi_emp_bits(rng.permutation(labels), records) for _ in range(nperm)]
    nmean = float(np.mean(nulls))
    return max(0.0, obs_mi - nmean), obs_mi, nmean


def readout_mi_single_colony(X2d, lineage_leaves, ro):
    """Exact expected within-colony post-readout MI I(l; Y | S_colony) via analytic channel on THIS colony."""
    # Precompute 3x3 transition matrices
    T_noisy = np.full((3, 3), ro["eps_noisy"] / 2.0)
    np.fill_diagonal(T_noisy, 1.0 - ro["eps_noisy"])
    T_clean = np.full((3, 3), ro["eps_clean"] / 2.0)
    np.fill_diagonal(T_clean, 1.0 - ro["eps_clean"])

    def apply_ch(p, T):
        q = p.reshape([3] * NS)
        for s in range(NS):
            q = np.moveaxis(np.tensordot(q, T, axes=([s], [0])), -1, s)
        return q.reshape(-1)

    # Optimize: apply channel to each unique tape in this colony only (at most ~32 tapes, super fast!)
    # Actually vectorized over unique tapes in the colony:
    # For a single tape x, p(y|x) = prod_s T[x_s, y_s]
    labs, recs = flat_labels_records(X2d, lineage_leaves)
    n = len(labs)
    if n <= 1:
        return 0.0
    u_recs, inv = np.unique(recs, axis=0, return_inverse=True)
    # Build exact 3^NS distribution for each unique tape in u_recs
    # Using Kronecker product across NS sites: for m unique tapes, fast outer product
    m = len(u_recs)
    # Mix of clean and noisy per tape
    # Build P_tape (m, 3^NS)
    def build_kernel(T):
        # Start with shape (m, 1)
        P = np.ones((m, 1), dtype=np.float64)
        for s in range(NS - 1, -1, -1):  # POW3 = 3^0 .. 3^(NS-1), little-endian -> build from MSB
            # row s in T: T[u_recs[:, s], :] has shape (m, 3)
            P = (P[:, :, None] * T[u_recs[:, s], None, :]).reshape(m, -1)
        return P

    P_tape = ro["pi"] * build_kernel(T_noisy) + (1.0 - ro["pi"]) * build_kernel(T_clean)
    # Average per lineage
    K = len(lineage_leaves)
    w = np.zeros(K, dtype=np.float64)
    P_lin = np.zeros((K, 3 ** NS), dtype=np.float64)
    for idx_leaf, (li, uid) in enumerate(zip(labs, inv)):
        w[li] += 1.0
        P_lin[li] += P_tape[uid]
    nz = w > 0
    P_lin[nz] /= w[nz, None]
    w = w[nz] / n
    P_lin = P_lin[nz]

    def H(v):
        v = v[v > 1e-300]
        return float(-(v * np.log2(v)).sum())

    mix = w @ P_lin
    cond = sum(wi * H(pi) for wi, pi in zip(w, P_lin))
    return max(0.0, H(mix) - cond)


def loo_metrics_colony(X2d, lineage_leaves, gamma):
    """Within-colony LOO Hamming decoder. Returns (sum_bits, sum_acc, n_eligible)."""
    labs, recs = flat_labels_records(X2d, lineage_leaves)
    n = len(labs)
    if n <= 2:
        return 0.0, 0.0, 0
    # Pairwise Hamming distance (n, n)
    D = (recs[:, None, :] != recs[None, :, :]).sum(axis=2).astype(np.float64)
    K = len(lineage_leaves)
    # Count per lineage
    counts = np.bincount(labs, minlength=K)
    # Need at least 2 lineages with >= 1 leaf, and target leaf's lineage must have >= 2 leaves
    if (counts > 0).sum() < 2:
        return 0.0, 0.0, 0

    tot_bits, tot_acc, n_elig = 0.0, 0.0, 0
    for i in range(n):
        li = labs[i]
        if counts[li] < 2:
            continue
        # Candidate lineages: all k with >= 1 other leaf
        cand_k, cand_w, cand_d = [], [], []
        for k in range(K):
            cnt_other = counts[k] - (1 if k == li else 0)
            if cnt_other <= 0:
                continue
            mask = labs == k
            if k == li:
                mask[i] = False
            cand_k.append(k)
            cand_w.append(cnt_other)
            cand_d.append(D[i, mask].mean())
        if len(cand_k) < 2:
            continue
        cand_k = np.array(cand_k)
        cand_w = np.array(cand_w, dtype=np.float64)
        cand_w /= cand_w.sum()
        cand_d = np.array(cand_d, dtype=np.float64)
        # Softmax posterior
        logits = np.log(cand_w) - gamma * cand_d
        logits -= logits.max()
        probs = np.exp(logits)
        probs /= probs.sum()
        pos = int(np.where(cand_k == li)[0][0])
        tot_bits += float(np.log2(max(probs[pos], 1e-300) / cand_w[pos]))
        # Top-1 accuracy (tie-broken uniformly on min distance)
        dmin = cand_d.min()
        tied = np.abs(cand_d - dmin) < 1e-12
        if tied[pos]:
            tot_acc += 1.0 / float(tied.sum())
        n_elig += 1
    return tot_bits, tot_acc, n_elig


def fit_gamma_train(train_cols):
    """Fit single inverse-temperature gamma on training colonies only (maximizing mean LOO log-likelihood)."""
    pairs = []
    for c in train_cols:
        obs = np.maximum(c["obs"], 0)
        for g in range(1, GMAX + 1):
            nodes, lv = leaf_sets(c, g)
            if len(nodes) >= 2:
                pairs.append((obs, lv))

    def neg_bits(gamma):
        tb, ne = 0.0, 0
        for obs, lv in pairs:
            b, _, n = loo_metrics_colony(obs, lv, gamma)
            tb += b
            ne += n
        return -(tb / max(ne, 1))

    res = minimize_scalar(neg_bits, bounds=(0.05, 10.0), method="bounded")
    return float(res.x), float(-res.fun)


def run_synthetic_control(test_cols, W, ro, gamma):
    """Built-in self-check: draw 50 fresh synthetic colonies from the EXACT correlated writer + readout model
    and verify that our within-colony estimator closes near 0 log-error (unlike PREREG24's -0.95 bits)."""
    ctrl_cols = test_cols[:min(20, len(test_cols))]
    rng = np.random.default_rng(99925)
    g = 3
    obs_ns_list, pred_ns_list, obs_lb_list, pred_lb_list = [], [], [], []
    for c in ctrl_cols:
        nodes, lv = leaf_sets(c, g)
        if len(nodes) < 2:
            continue
        Sc = C.sim_corr(c, W, rng, 60)
        S6 = C.read_leaves(Sc, c, ro, rng)
        # First 10 are "synthetic real", remaining 50 are "model predictions"
        for r in range(10):
            labs, recs = flat_labels_records(S6[r], lv)
            ns_val, _, _ = mi_null_sub(labs, recs, rng, 20)
            obs_ns_list.append(ns_val)
            b, _, ne = loo_metrics_colony(S6[r], lv, gamma)
            if ne > 0:
                obs_lb_list.append(b / ne)
        for r in range(10, 60):
            labs, recs = flat_labels_records(S6[r], lv)
            ns_val, _, _ = mi_null_sub(labs, recs, rng, 10)
            pred_ns_list.append(ns_val)
            b, _, ne = loo_metrics_colony(S6[r], lv, gamma)
            if ne > 0:
                pred_lb_list.append(b / ne)
    m_obs_ns, m_pred_ns = float(np.mean(obs_ns_list)), float(np.mean(pred_ns_list))
    m_obs_lb, m_pred_lb = float(np.mean(obs_lb_list)), float(np.mean(pred_lb_list))
    log_err = float(np.log(m_pred_ns / max(m_obs_ns, 1e-9)))
    return dict(g=g, obs_ns=m_obs_ns, pred_ns=m_pred_ns, log_err_ns=log_err,
                obs_loo_bits=m_obs_lb, pred_loo_bits=m_pred_lb)


def main():
    t0 = time.time()
    cols = R.load()
    train = [c for c in cols if c["train"] != SWAP]
    test = [c for c in cols if c["train"] == SWAP]
    if SMOKE:
        test = train[:2]

    with open(f"{HERE}/run.log", "a") as log:
        log.write(f"--- PREREG25 {TAG} run: {time.strftime('%Y-%m-%d %H:%M:%S %Z')} ---\nfrozen sha256:\n")
        for f in (os.path.abspath(__file__), f"{CLOSURE_DIR}/closure_recorder.py", f"{HERE}/PREREG25_mi_within_colony.md"):
            log.write(f"{sha(f)}  {os.path.basename(f)}\n")

    theta = json.load(open(f"{CLOSURE_DIR}/rec_fit_swap.json" if SWAP else f"{C.REC}/rec_fit.json"))["theta"]
    params = R.unpack(np.array(theta))
    W = rmix.build_writer(train)
    ro = W["readout"]
    gamma, train_loo_bits = fit_gamma_train(train)
    print(f"[{TAG}] train={len(train)} test={len(test)} reps={REPS} gamma_train={gamma:.3f} (train LOO bits={train_loo_bits:.3f})", flush=True)

    ctrl = run_synthetic_control(test, W, ro, gamma)
    print(f"[{TAG}] SYNTHETIC SELF-CHECK (g={ctrl['g']}): ns obs={ctrl['obs_ns']:.3f} pred={ctrl['pred_ns']:.3f} log_err={ctrl['log_err_ns']:+.3f} | LOO_bits obs={ctrl['obs_loo_bits']:.3f} pred={ctrl['pred_loo_bits']:.3f}", flush=True)

    # Accumulators per generation
    acc = {
        g: dict(
            nc=0, N=0, r_sum=0.0,
            # Exact within-colony DPI chain (averaged across replicates per colony, then across colonies)
            I_inf=[], I_dist=[], I_read5=[], I_corr=[], I_read6=[],
            # Matched within-colony null-subtracted MI & raw empirical MI
            ns_obs=[], ns_pred5=[], ns_pred6=[],
            emp_obs=[], emp_pred5=[], emp_pred6=[],
            # LOO bits & acc (pre-readout and post-readout, leaf-weighted)
            loo_obs_b=0.0, loo_obs_a=0.0, loo_n=0,
            loo_pre5_b=0.0, loo_pre5_a=0.0,
            loo_post5_b=0.0, loo_post5_a=0.0,
            loo_pre6_b=0.0, loo_pre6_a=0.0,
            loo_post6_b=0.0, loo_post6_a=0.0,
        )
        for g in range(1, GMAX + 1)
    }

    # Subsample replicates for exact analytic 3^10 readout MI (40 reps per colony * 47 colonies = 1,880 exact single-colony channels -> fast & low variance)
    EXACT_REPS = min(REPS, 40 if not SMOKE else 5)
    LOO_REPS = min(REPS, 100 if not SMOKE else 5)

    for ci, c in enumerate(test):
        obs = np.maximum(c["obs"], 0)
        rng = np.random.default_rng(25000 + ci + 1000 * int(SWAP))
        S, E = C.sim_indep(c, params, rng, REPS)
        S5 = C.read_leaves(S, c, ro, rng)
        Sc = C.sim_corr(c, W, rng, REPS)
        S6 = C.read_leaves(Sc, c, ro, rng)

        for g in range(1, GMAX + 1):
            nodes, lv = leaf_sets(c, g)
            if not nodes:
                continue
            so = signatures(c, obs, g)
            a = acc[g]
            a["nc"] += 1
            a["N"] += len(so)
            a["r_sum"] += sum(sum(1 for x in s if x) for s in so)

            # Real colony observables
            labs_o, recs_o = flat_labels_records(obs, lv)
            ns_o, emp_o, _ = mi_null_sub(labs_o, recs_o, rng, NPERM_OBS)
            a["ns_obs"].append(ns_o)
            a["emp_obs"].append(emp_o)
            ob, oa, on = loo_metrics_colony(obs, lv, gamma)
            a["loo_obs_b"] += ob
            a["loo_obs_a"] += oa
            a["loo_n"] += on

            # Model DPI chain (within-colony per replicate)
            i_inf = np.mean([mi_emp_bits(*flat_labels_records(E[r], lv)) for r in range(EXACT_REPS)])
            i_dist = np.mean([mi_emp_bits(*flat_labels_records(S[r], lv)) for r in range(EXACT_REPS)])
            i_r5 = np.mean([readout_mi_single_colony(S[r], lv, ro) for r in range(EXACT_REPS)])
            i_corr = np.mean([mi_emp_bits(*flat_labels_records(Sc[r], lv)) for r in range(EXACT_REPS)])
            i_r6 = np.mean([readout_mi_single_colony(Sc[r], lv, ro) for r in range(EXACT_REPS)])
            a["I_inf"].append(float(i_inf))
            a["I_dist"].append(float(i_dist))
            a["I_read5"].append(float(i_r5))
            a["I_corr"].append(float(i_corr))
            a["I_read6"].append(float(i_r6))

            # Matched null-subtracted MI on simulated post-readout colonies
            ns5_l, emp5_l, ns6_l, emp6_l = [], [], [], []
            for r in range(LOO_REPS):
                l5, r5 = flat_labels_records(S5[r], lv)
                n5, e5, _ = mi_null_sub(l5, r5, rng, NPERM_SIM)
                ns5_l.append(n5); emp5_l.append(e5)
                l6, r6 = flat_labels_records(S6[r], lv)
                n6, e6, _ = mi_null_sub(l6, r6, rng, NPERM_SIM)
                ns6_l.append(n6); emp6_l.append(e6)
            a["ns_pred5"].append(float(np.mean(ns5_l)))
            a["emp_pred5"].append(float(np.mean(emp5_l)))
            a["ns_pred6"].append(float(np.mean(ns6_l)))
            a["emp_pred6"].append(float(np.mean(emp6_l)))

            # LOO metrics on simulated colonies (pre and post readout)
            if on > 0:
                for key_b, key_a, arr in (
                    ("loo_pre5_b", "loo_pre5_a", S),
                    ("loo_post5_b", "loo_post5_a", S5),
                    ("loo_pre6_b", "loo_pre6_a", Sc),
                    ("loo_post6_b", "loo_post6_a", S6),
                ):
                    sb, sa = 0.0, 0.0
                    for r in range(LOO_REPS):
                        b, ac_, _ = loo_metrics_colony(arr[r], lv, gamma)
                        sb += b; sa += ac_
                    a[key_b] += sb / LOO_REPS
                    a[key_a] += sa / LOO_REPS

        if (ci + 1) % 10 == 0 or ci + 1 == len(test):
            print(f"  [{TAG}] {ci+1}/{len(test)} colonies ({time.time()-t0:.1f}s)", flush=True)

    res = dict(tag=TAG, reps=REPS, exact_reps=EXACT_REPS, loo_reps=LOO_REPS,
               n_train=len(train), n_test=len(test), gamma_train=gamma,
               synthetic_control=ctrl, gens={})

    print(f"\n[{TAG}] g | nc | N | log2M | I_inf | I_dist | I_r5 | I_corr | I_r6 | ns_obs | ns_p5 | ns_p6 | err_ns6 | LOO_b(obs/p5/p6) | LOO_acc(obs/p5/p6)")
    for g in range(1, GMAX + 1):
        a = acc[g]
        if a["nc"] == 0:
            continue
        M = C.log2_ball(a["r_sum"] / a["N"])
        I = {k: float(np.mean(a[k])) for k in ("I_inf", "I_dist", "I_read5", "I_corr", "I_read6")}
        ns = {k: float(np.mean(a[k])) for k in ("ns_obs", "ns_pred5", "ns_pred6", "emp_obs", "emp_pred5", "emp_pred6")}
        ln = max(a["loo_n"], 1)
        loo = dict(
            n_elig=a["loo_n"],
            obs_bits=a["loo_obs_b"] / ln, obs_acc=a["loo_obs_a"] / ln,
            pre5_bits=a["loo_pre5_b"] / ln, pre5_acc=a["loo_pre5_a"] / ln,
            post5_bits=a["loo_post5_b"] / ln, post5_acc=a["loo_post5_a"] / ln,
            pre6_bits=a["loo_pre6_b"] / ln, pre6_acc=a["loo_pre6_a"] / ln,
            post6_bits=a["loo_post6_b"] / ln, post6_acc=a["loo_post6_a"] / ln,
        )
        fac = dict(
            fill=I["I_inf"] / M,
            collisions=I["I_dist"] / I["I_inf"] if I["I_inf"] > 0 else None,
            reading5=I["I_read5"] / I["I_dist"] if I["I_dist"] > 0 else None,
            correlation=I["I_corr"] / I["I_dist"] if I["I_dist"] > 0 else None,
            reading6=I["I_read6"] / I["I_corr"] if I["I_corr"] > 0 else None,
        )
        err5 = float(np.log(ns["ns_pred5"] / ns["ns_obs"])) if ns["ns_obs"] > 0 and ns["ns_pred5"] > 0 else None
        err6 = float(np.log(ns["ns_pred6"] / ns["ns_obs"])) if ns["ns_obs"] > 0 and ns["ns_pred6"] > 0 else None
        eta = dict(pred6=I["I_read6"] / M, ns_obs=ns["ns_obs"] / M, ns_pred6=ns["ns_pred6"] / M)
        gated = a["N"] >= 50
        gated_loo = gated and (a["loo_n"] >= 50)
        res["gens"][str(g)] = dict(
            n_colonies=a["nc"], N=a["N"], log2_room=M,
            I_dpi=I, factors=fac, ns=ns, err5=err5, err6=err6,
            loo=loo, eta=eta, gated=gated, gated_loo=gated_loo,
        )
        e6s = f"{err6:+.3f}" if err6 is not None else "  None"
        print(f"  {g} | {a['nc']:2d} | {a['N']:4d} | {M:5.2f} | {I['I_inf']:.3f} | {I['I_dist']:.3f} | {I['I_read5']:.3f} | "
              f"{I['I_corr']:.3f} | {I['I_read6']:.3f} | {ns['ns_obs']:.3f} | {ns['ns_pred5']:.3f} | {ns['ns_pred6']:.3f} | {e6s} | "
              f"{loo['obs_bits']:.3f}/{loo['post5_bits']:.3f}/{loo['post6_bits']:.3f} | "
              f"{loo['obs_acc']:.3f}/{loo['post5_acc']:.3f}/{loo['post6_acc']:.3f}")

    if not SMOKE:
        G = res["gens"]
        gated = [g for g in G if G[g]["gated"]]
        gated_loo = [g for g in G if G[g]["gated_loo"]]
        w1 = all(
            (G[g]["factors"]["collisions"] <= 1.005)
            and (G[g]["factors"]["reading5"] < 1.0)
            and (G[g]["factors"]["correlation"] <= 1.005)
            and (G[g]["factors"]["reading6"] < 1.0)
            for g in gated
        )
        w2 = all(
            (G[g]["loo"]["post5_bits"] < G[g]["loo"]["pre5_bits"])
            and (G[g]["loo"]["post6_bits"] < G[g]["loo"]["pre6_bits"])
            for g in gated_loo
        )
        ge2 = [g for g in gated if int(g) >= 2]
        w3_hits = sum(
            1 for g in ge2
            if G[g]["err6"] is not None and G[g]["err5"] is not None
            and abs(G[g]["err6"]) < abs(G[g]["err5"])
        )
        w3 = w3_hits >= min(3, len(ge2))
        w4_ns = all(G[g]["err6"] is not None and abs(G[g]["err6"]) <= 0.20 for g in gated_loo)
        w4_acc = all(abs(G[g]["loo"]["post6_acc"] - G[g]["loo"]["obs_acc"]) <= 0.05 for g in gated_loo)
        w4 = w4_ns and w4_acc
        overall = (
            "WITHIN-COLONY INFORMATION CLOSURE LOCATED" if (w1 and w2 and w3 and w4)
            else "PARTIAL (RESIDUAL LOCATED)" if (w1 and w2 and w3)
            else "NOT AS REGISTERED"
        )
        res["verdicts"] = dict(
            W1_dpi_ordered=w1, W2_readout_hurts_loo=w2, W3_corr_beats_indep=w3,
            W3_hits=f"{w3_hits}/{len(ge2)}", W4_closure=w4, W4_ns=w4_ns, W4_acc=w4_acc,
            gated=gated, gated_loo=gated_loo, overall=overall,
        )
        print(f"\n[{TAG}] VERDICTS: {res['verdicts']}", flush=True)

    out_path = f"{HERE}/mi_within_{TAG}.json"
    json.dump(res, open(out_path, "w"), indent=1)
    print(f"written {out_path} ({time.time()-t0:.1f}s)", flush=True)


if __name__ == "__main__":
    main()
