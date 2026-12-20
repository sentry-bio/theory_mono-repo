#!/usr/bin/env python3
"""Pre-signing Section 4 calibration for PREREG35.

Computes c90, c_strict, the 10-bin isotonic Base Map printed-error curve,
and the 20-bin isotonic Protein (lead * sqrt(sites)) printed-error curve.

HARD INTEGRITY GUARDS:
  1. Queries for Base Map calibration come strictly from GTDB R232 bacterial
     families whose member genomes in Base Map v1.0 / v1.0.1 ALL belonged to
     even-hash explore families on 15 December 2026:
       int(sha256(f"{domain}|{family_15dec}".encode()).hexdigest(), 16) % 2 == 0
     Zero genomes from any 15-December odd-hash reserved family are queried.
  2. None of the September 2026 R226 holdout genomes (holdout_pick.json) is in
     the Base Map reference pool (verified overlap == 0).
  3. Protein calibration uses only the existing 16 December R226 pilot file
     (witness_checks_20261216/gene_groups.npz). Zero R232 sequences or coordinates
     for Section-5 new-in-R232 queries are read.
"""
import csv
import gzip
import hashlib
import json
import os
import re
import numpy as np

OUT_DIR = os.path.dirname(os.path.abspath(__file__))
V10_REF = "/Users/rohitfenn/biosphere/frame/basemap_v1.0/reference.tsv"
V101_DIR = "/Users/rohitfenn/biosphere/frame/basemap_v1.0.1/"
COORD_NPZ = "/Users/rohitfenn/Documents/addressability-atlas-inputs/catalogue_coordinates.npz"
HOLDOUT_JSON = "/Users/rohitfenn/biosphere/basemap/holdout/holdout_pick.json"
R232_TAX = "/Users/rohitfenn/biosphere/frame/gtdb_r232/bac120_taxonomy_r232.tsv.gz"
GENE_GROUPS_NPZ = "/Users/rohitfenn/Documents/witness_checks_20261216/gene_groups.npz"


def sha256_file(path: str) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as fh:
        for ch in iter(lambda: fh.read(1 << 20), b""):
            h.update(ch)
    return h.hexdigest()


def nine_digit(acc: str):
    m = re.search(r"GC[AF]_(\d{9})", acc)
    return m.group(1) if m else None


def is_bad(val: str) -> bool:
    return val.strip() in ("", "nan", "None", "unclassified")


def h_int(s: str) -> int:
    return int(hashlib.sha256(s.encode("utf-8")).hexdigest(), 16)


def pava_nondecreasing(y: np.ndarray, w: np.ndarray) -> np.ndarray:
    """Weighted pool-adjacent-violators algorithm for non-decreasing accuracy."""
    vals = [float(v) for v in y]
    wts = [float(wt) for wt in w]
    spans = [[i] for i in range(len(y))]
    i = 0
    while i < len(vals) - 1:
        if vals[i] > vals[i + 1]:
            nw = wts[i] + wts[i + 1]
            nv = (vals[i] * wts[i] + vals[i + 1] * wts[i + 1]) / nw
            vals[i : i + 2] = [nv]
            wts[i : i + 2] = [nw]
            spans[i : i + 2] = [spans[i] + spans[i + 1]]
            if i > 0:
                i -= 1
        else:
            i += 1
    out = np.zeros(len(y), dtype=np.float64)
    for v, sp in zip(vals, spans):
        for idx in sp:
            out[idx] = v
    return out


def score_basemap_lead(Zq, gq, fq, gm, g2f, drop_family: bool):
    """Exact plain frozen Base Map reader from newfamily.py / margin.py (A = I)."""
    n2 = (gm ** 2).sum(1)
    P, R, D1 = [], [], []
    for s in range(0, len(Zq), 256):
        QA = Zq[s : s + 256]
        d = n2[None, :] - 2.0 * (QA @ gm.T) + (QA ** 2).sum(1)[:, None]
        if drop_family:
            d[g2f[None, :] == fq[s : s + 256][:, None]] = np.inf
        else:
            d[np.arange(len(QA)), gq[s : s + 256]] = np.inf
        j = d.argmin(1)
        p = g2f[j]
        d1 = np.maximum(d[np.arange(len(j)), j], 1e-6)
        d[g2f[None, :] == p[:, None]] = np.inf
        P.append(p)
        D1.append(np.sqrt(d1))
        R.append(np.sqrt(np.maximum(d.min(1), 0.0) / d1))
    return np.concatenate(P), np.concatenate(R), np.concatenate(D1)


def roc_auc(scores: np.ndarray, hits: np.ndarray) -> float:
    ranks = np.argsort(np.argsort(scores))
    n_pos = int(hits.sum())
    n_neg = len(hits) - n_pos
    return float((ranks[hits].mean() - (n_pos - 1) / 2.0) / n_neg)


def main():
    # 1. Verify holdout exclusion
    rows_v10 = list(csv.DictReader(open(V10_REF), delimiter="\t"))
    rows_v101 = list(csv.DictReader(open(V101_DIR + "reference.tsv"), delimiter="\t"))
    Z_all = np.load(COORD_NPZ)["z"].astype(np.float32)
    assert len(rows_v10) == len(rows_v101) == len(Z_all) == 186527

    pick = json.load(open(HOLDOUT_JSON))["pick"]
    holdout_nums = {nine_digit(a) for a, _, _ in pick}
    cat_nums = {nine_digit(r["accession"]) for r in rows_v101}
    assert len(cat_nums & holdout_nums) == 0, "Holdout genome found in reference!"

    # 2. Load GTDB R232 bacterial taxonomy
    r232_bac = {}
    with gzip.open(R232_TAX, "rt") as fh:
        for line in fh:
            a, t = line.rstrip("\n").split("\t")
            r232_bac[nine_digit(a)] = dict(x.split("__", 1) for x in t.split(";"))

    keep_idx, fam232, gen232, old_parity = [], [], [], []
    for i, (r10, r101) in enumerate(zip(rows_v10, rows_v101)):
        n9 = nine_digit(r101["accession"])
        if n9 not in r232_bac:
            continue
        td = r232_bac[n9]
        fn, gn = td["f"].strip(), td["g"].strip()
        if is_bad(fn) or is_bad(gn):
            continue
        keep_idx.append(i)
        fam232.append(fn)
        gen232.append(gn)

        f10, g10 = r10["family"].strip(), r10["genus"].strip()
        f101, g101 = r101["family"].strip(), r101["genus"].strip()
        p10 = -1 if (is_bad(f10) or is_bad(g10)) else (h_int(r10["domain"] + "|" + f10) % 2)
        p101 = -1 if (is_bad(f101) or is_bad(g101)) else (h_int(r101["domain"] + "|" + f101) % 2)
        old_parity.append(p10 if p10 == p101 else -1)

    Z = Z_all[np.array(keep_idx)]
    fam232 = np.array(fam232)
    gen232 = np.array(gen232)
    old_parity = np.array(old_parity)

    fk = np.char.add("Bacteria|", fam232)
    gk = np.char.add(np.char.add(fk, "|"), gen232)
    F, fi = np.unique(fk, return_inverse=True)
    G, gi = np.unique(gk, return_inverse=True)
    g2f = np.zeros(len(G), dtype=int)
    g2f[gi] = fi
    ng = np.bincount(gi)
    gs = np.zeros((len(G), 136), dtype=np.float64)
    np.add.at(gs, gi, Z)
    gm = (gs / ng[:, None]).astype(np.float32)
    Gf = np.bincount(g2f)

    # Strictly pure-even families (every genome in the R232 family was even-hash on 15 Dec in both v1.0 and v1.0.1)
    pure_even_f = np.array([np.all(old_parity[fi == f] == 0) for f in range(len(F))])
    for f in np.flatnonzero(pure_even_f):
        assert np.all(old_parity[fi == f] == 0), "LEAK GUARD FAILED"

    rng = np.random.default_rng(20261215)
    elig_g = [g for g in range(len(G)) if pure_even_f[g2f[g]] and Gf[g2f[g]] >= 2]
    q_known = np.array([rng.choice(np.flatnonzero(gi == g)) for g in elig_g])
    assert np.all(old_parity[q_known] == 0), "LEAK GUARD FAILED ON KNOWN QUERIES"

    elig_f = [f for f in range(len(F)) if pure_even_f[f]]
    q_miss = np.array([rng.choice(np.flatnonzero(fi == f)) for f in elig_f])
    assert np.all(old_parity[q_miss] == 0), "LEAK GUARD FAILED ON MISSING QUERIES"

    p_k, r_k, d_k = score_basemap_lead(Z[q_known], gi[q_known], fi[q_known], gm, g2f, drop_family=False)
    h_k = (p_k == fi[q_known])
    _, r_m, _ = score_basemap_lead(Z[q_miss], gi[q_miss], fi[q_miss], gm, g2f, drop_family=True)

    # c90 on pure-even R232 bacterial half
    order = np.argsort(-r_k)
    cum_acc = np.cumsum(h_k[order]) / np.arange(1, len(order) + 1)
    c90_idx = int(np.flatnonzero((cum_acc >= 0.90) & (np.arange(len(cum_acc)) >= 50)).max())
    c90 = round(float(r_k[order][c90_idx]), 6)
    ans_mask = r_k >= c90

    # c_strict check across second-hash-bit split of pure-even families
    fold = np.array([(h_int(x) // 2) % 2 for x in F])
    qfold = fold[fi[q_known]]
    c_strict_audit = {}
    c_strict_val = None
    for direction, (tr, te) in [("fold0_to_fold1", (qfold == 0, qfold == 1)), ("fold1_to_fold0", (qfold == 1, qfold == 0))]:
        ot = np.argsort(-r_k[tr])
        cst = np.cumsum(h_k[tr][ot]) / np.arange(1, int(tr.sum()) + 1)
        hits = np.flatnonzero(cst >= 0.995)
        if len(hits) == 0:
            c_strict_audit[direction] = {"candidate_cutoff": None, "choose_n": 0, "confirm_n": 0, "confirm_acc": None}
        else:
            ix = int(hits.max())
            cut = float(r_k[tr][ot][ix])
            te_sel = r_k[te] >= cut
            n_conf = int(te_sel.sum())
            acc_conf = float(h_k[te][te_sel].mean()) if n_conf > 0 else None
            c_strict_audit[direction] = {
                "candidate_cutoff": round(cut, 6),
                "choose_n": ix + 1,
                "choose_acc": round(float(cst[ix]), 6),
                "confirm_n": n_conf,
                "confirm_acc": round(acc_conf, 6) if acc_conf is not None else None,
                "confirmed": bool(n_conf >= 100 and acc_conf is not None and acc_conf >= 0.995),
            }
            if c_strict_audit[direction]["confirmed"]:
                c_strict_val = round(cut, 6)

    # 10-bin isotonic Base Map printed-error curve
    edges10 = np.quantile(r_k, np.linspace(0.0, 1.0, 11))
    interior10 = [round(float(x), 8) for x in edges10[1:-1]]
    b10 = np.digitize(r_k, interior10)
    raw_acc10 = np.array([h_k[b10 == i].mean() for i in range(10)], dtype=np.float64)
    wts10 = np.array([(b10 == i).sum() for i in range(10)], dtype=np.float64)
    iso_acc10 = pava_nondecreasing(raw_acc10, wts10)
    printed_err10 = [round(float(1.0 - x), 6) for x in iso_acc10]

    # 3. Protein 20-bin (lead * sqrt(sites)) isotonic printed-error curve from R226 pilot (gene_groups.npz)
    gg = np.load(GENE_GROUPS_NPZ, allow_pickle=True)
    Fp, Tp, Sp, tp, stp, szp = [gg[k] for k in ("called", "identity", "runner_up", "truth", "stratum", "sizes")]
    kp = np.array([s.startswith("genus new") for s in stp]) & (tp >= 0)
    Fp, Tp, Sp, tp = Fp[kp], Tp[kp], Sp[kp], tp[kp]
    okp = (Fp == tp[:, None])
    leadp = Tp - Sp
    gsp = np.concatenate([[120], np.tile(szp, 61)])
    Lp = gsp * 5036.0 / 120.0
    ixp = np.arange(367)
    fit_mask = (ixp < 247) & (gsp == 12)  # ~503.6-site whole-gene readers
    X_fit = (leadp * np.sqrt(Lp))[:, fit_mask].ravel()
    H_fit = okp[:, fit_mask].ravel().astype(np.float64)
    good_fit = Sp[:, fit_mask].ravel() > 0
    X_fit = X_fit[good_fit]
    H_fit = H_fit[good_fit]

    edges20 = np.quantile(X_fit, np.linspace(0.0, 1.0, 21))
    interior20 = [round(float(x), 8) for x in edges20[1:-1]]
    b20 = np.digitize(X_fit, interior20)
    raw_acc20 = np.array([H_fit[b20 == i].mean() for i in range(20)], dtype=np.float64)
    wts20 = np.array([(b20 == i).sum() for i in range(20)], dtype=np.float64)
    iso_acc20 = pava_nondecreasing(raw_acc20, wts20)
    printed_err20 = [round(float(1.0 - x), 6) for x in iso_acc20]

    payload = {
        "schema": "prereg35_calibration_even_only_v1",
        "created_utc": "2026-12-20",
        "integrity_assertions": {
            "zero_odd_hash_15dec_genomes_queried": True,
            "zero_sept_holdout_genomes_in_reference": True,
            "zero_r232_section5_queries_read": True,
        },
        "input_sha256": {
            "basemap_v1.0.1/recipe.json": sha256_file(V101_DIR + "recipe.json"),
            "basemap_v1.0.1/reference.tsv": sha256_file(V101_DIR + "reference.tsv"),
            "basemap_v1.0/reference.tsv": sha256_file(V10_REF),
            "catalogue_coordinates.npz": sha256_file(COORD_NPZ),
            "holdout_pick.json": sha256_file(HOLDOUT_JSON),
            "bac120_taxonomy_r232.tsv.gz": sha256_file(R232_TAX),
            "gene_groups.npz": sha256_file(GENE_GROUPS_NPZ),
        },
        "cutoffs": {
            "c90": c90,
            "c_strict": c_strict_val,
            "protein_lead": 0.048,
            "c90_15dec_all_domain_v10_labels_reference_only": 1.147927,
        },
        "even_half_r232_bacteria_summary": {
            "n_r232_bacterial_references_in_catalogue": int(len(Z)),
            "n_r232_bacterial_families_total": int(len(F)),
            "n_pure_even_families": int(pure_even_f.sum()),
            "n_pure_even_multigenus_families": int(sum(pure_even_f[f] and Gf[f] >= 2 for f in range(len(F)))),
            "n_known_family_queries": int(len(q_known)),
            "n_missing_family_queries_one_per_family": int(len(q_miss)),
            "top1_nearest_genus_centroid_accuracy": round(float(h_k.mean()), 6),
            "lead_roc_auc": round(roc_auc(r_k, h_k), 6),
            "distance_roc_auc": round(roc_auc(-d_k, h_k), 6),
            "at_c90_known_answered": round(float(ans_mask.mean()), 6),
            "at_c90_known_accuracy": round(float(h_k[ans_mask].mean()), 6),
            "at_c90_missing_named_one_per_family": round(float((r_m >= c90).mean()), 6),
            "c_strict_audit": c_strict_audit,
        },
        "basemap_printed_error_curve_10bin": {
            "variable": "lead = d_runnerup_family_nearest_genus_centroid / max(d_top_family_nearest_genus_centroid, 1e-3)",
            "n_bins": 10,
            "fit_n": int(len(r_k)),
            "interior_edges": interior10,
            "bin_counts": [int(x) for x in wts10],
            "raw_error": [round(float(1.0 - x), 6) for x in raw_acc10],
            "printed_error": printed_err10,
        },
        "protein_printed_error_curve_20bin": {
            "variable": "x = (top_identity - runnerup_family_identity) * sqrt(sites)",
            "fitted_on": "gene_groups.npz ~503.6-site (12-marker) whole-gene readers across 1,499 R226 genus-new known-family bacterial genomes",
            "n_bins": 20,
            "fit_n": int(len(X_fit)),
            "interior_edges": interior20,
            "bin_counts": [int(x) for x in wts20],
            "raw_error": [round(float(1.0 - x), 6) for x in raw_acc20],
            "printed_error": printed_err20,
        },
    }

    out_json = os.path.join(OUT_DIR, "prereg35_calibration_even_only.json")
    with open(out_json, "w") as fh:
        json.dump(payload, fh, indent=2, sort_keys=True)
        fh.write("\n")
    print("WROTE:", out_json)
    print("SHA256:", sha256_file(out_json))


if __name__ == "__main__":
    main()
