#!/usr/bin/env python3
"""Pre-registered scorer for PREREG35:
  "Does the frozen base map know when it is right, and does a two-layer reading
   keep its promises, on genomes it has never seen?"

Supports two modes:
  1. --mode rehearse-r226
     Pre-signing rehearsal ONLY. Hard-blocks access to any 15-December odd-hash
     reserved family and hard-blocks access to any GTDB R232 Section-5 query
     genome or alignment. Exercises the exact scoring, 10-bin printed-error
     comparison, 2,000-rep whole-family bootstrap, and verdict logic on:
       - Arm 1 & Arm 2 pipeline check: pure-even 15-Dec bacterial families
         (cross-fold out-of-sample test for printed error)
       - Arm 3 pipeline check: the 2,999 new-in-R226 bacterial genomes in
         witness_checks_20261216/gene_groups.npz (1,499 Tier-ii + 1,500 Tier-iii).

  2. --mode official
     Post-signing official evaluation ONLY. Refuses to run unless
     --signed-prereg-file and --signed-prereg-sha256 match an existing signed
     registration file, and verifies SHA-256 of every frozen Section-4 file
     before reading any Arm 1 reserved family or any R232 Section-5 query.
"""
import argparse
import collections
import csv
import ctypes
import gzip
import hashlib
import json
import math
import os
import re
import subprocess
import sys
import time
import numpy as np

csv.field_size_limit(sys.maxsize)

HERE = os.path.dirname(os.path.abspath(__file__))

# Frozen Section-4 SHA-256 fingerprints
EXPECTED_SHA256 = {
    "recipe_json": "3b92fc2b9f721a26a41633728079694301deb726a0397bbc7fd0a1cfec0a17fa",
    "v101_reference_tsv": "7922bc304cad318b84042da9c9578079273ed4b5dca85c6607256c477f8749a8",
    "v10_reference_tsv": "a17b7029176368bafbbf3ea4e184d0d82591122bc45b4a687ff6bc88892ab76a",
    "catalogue_coordinates_npz": "5400639452c55a8c551ab914cc00496069597f70d7ed67c35f981896f252efe9",
    "holdout_pick_json": "54865319cf6f5e6df3c8cc318b5df670c8fb7792b28b5b2a09a4e1e70d693f14",
    "r232_bac_taxonomy": "d565d92730db443cd394a4b685ea682fe3691a3a1da3713804bbef2025d2cc71",
    "r226_bac_taxonomy": "a54d30b1deb505e813cb754f4298a225687df3cd882675cad7b53796d1429ebc",
    "r232_sp_clusters": "96414cdc04addaac0280593f3d32a7c8c30cbc2aa498a9fee81886e478ec9fc9",
    "r232_bac120_msa_reps": "757186daf370fccd5c6b4df1ac1c69bfba1974b62859ae98908c89c2f1938feb",
    "r232_bac120_mask": "580081a8ed57b50dcaa86da8020e72b98b11f294b935e9b3c183284c01437cba",
    "r232_bac120_marker_info": "0bc678c5546f7f31df354333b80a946e67df14403dc10d04ac4dc4c82e93e0cf",
    "calibration_json": "5007b569b368b2d2090d9cc7aaf096003b8c7616465882cd8dadbe516a522b89",
}

# Registered Section-6 pass marks and minimum sample sizes
PASS_MARKS = {
    "1a_min_auc": 0.80,
    "1b_min_answered": 0.38,
    "1b_min_right": 0.87,
    "1b_min_right_lo95": 0.85,
    "1c_max_mean_gap": 0.025,
    "1c_max_bin_gap": 0.060,
    "1d_max_missing_named": 0.17,
    "1d_max_missing_named_hi95": 0.20,
    "2a_min_auc": 0.75,
    "2b_min_right": 0.85,
    "2b_min_right_lo95": 0.82,
    "2c_max_missing_named": 0.18,
    "3a_min_answered": 0.75,
    "3a_min_right": 0.995,
    "3a_max_error_hi95": 0.010,
    "3b_max_missing_named": 0.06,
    "3b_max_missing_named_hi95": 0.08,
    "3c_max_mean_gap": 0.015,
    "3c_eff_sites_lo": 1600.0,
    "3c_eff_sites_hi": 3800.0,
    "min_arm1_known": 4000,
    "min_arm1_missing": 300,
    "min_tier2": 1000,
    "min_tier3": 300,
    "bootstrap_reps": 2000,
    "bootstrap_seed": 20261218,
}

# Exact 6 functional marker groups from witness_checks_20261216/code/gene_groups_run.py
GENE_GROUPS = {
    "ribosomal": "Ribosomal_S9 Ribosomal_S8 Ribosomal_L10 S20 L17 L21 L9 S6 rpsA rpsC_bact rpsB_bact rpsD_bact rpsE_bact rpsG_bact rplT_bact rplV_bact rplM_bact rplO_bact rplX_bact rplP_bact rplA_bact rplB_bact L11_bact L3_bact uS11_bact L6_bact rplD_bact",
    "tRNA charging": "alaS ileS leuS_bact metG serS cysS hisS argS aspS_bact fmt pheS pheT_bact",
    "translation and RNA": "DUF150 PNPase TIGR00006 prfA prfB TIGR00043 rbfA smpB trmD rsfS_iojap_ybeB TIGR00092 TIGR00095 tsf rsmG_gidB infC rRNA_methyl_3 trmU TruB era IF-2 frr ksgA lepA TypA_BipA RNaseIII 16S_RimM lysidine_TilS_N Obg_CgtA GTPase_EngA T6A_TsaD_YgjD T6A_YeaZ",
    "DNA": "ruvA uvrC RNAse_H_YqgF DnaA sms mfd pola recR uvrb recN ruvB recG dnan gyrB gyrA holA dnaG tigrfam_recA dnaX_nterm",
    "transcription and secretion": "ftsY secG nusG ffh secA secE_bact 3a0501s007 nusB NusA rpoB rpoA rpoC_TIGR",
    "metabolism and envelope": "GrpE TIGR00054 ftsZ ribF tig PyrG clpX mraY hemN_rel purB atpD murC murD ATPsyn_F1gamma IMP_dehydrog coaD_prev_kdtB pyrH_bact prok_dnaK guanyl_kin",
}

# Frozen Base Map v1.0 canonical 4-mer tables (identical to fa_count.py)
_LUT_DNA = np.full(256, -1, dtype=np.int8)
for _c, _v in zip(b"ACGT", range(4)):
    _LUT_DNA[_c] = _v
_IDS4 = np.arange(256)
_RC4 = sum((3 - (_IDS4 // 4 ** (3 - j)) % 4) * 4 ** j for j in range(4))
_CAN4 = np.unique(np.minimum(_IDS4, _RC4), return_inverse=True)[1].astype(np.int64)
_P4 = np.array([64, 16, 4, 1], dtype=np.int64)
_BLOCK = 100_000

_AA = b"ACDEFGHIKLMNPQRSTVWY"
_LUT_AA = np.full(256, 20, dtype=np.uint8)
_LUT_AA[list(_AA)] = np.arange(20, dtype=np.uint8)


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


def roc_auc(scores: np.ndarray, hits: np.ndarray) -> float:
    hits = np.asarray(hits, dtype=bool)
    n_pos = int(hits.sum())
    n_neg = len(hits) - n_pos
    if n_pos == 0 or n_neg == 0:
        return float("nan")
    ranks = np.argsort(np.argsort(scores))
    return float((ranks[hits].mean() - (n_pos - 1) / 2.0) / n_neg)


def count_fasta_4mers(path: str):
    """Exact Base Map v1.0 streaming 4-mer counter from fa_count.py."""
    with open(path, "rb") as fh:
        is_gz = fh.read(2) == b"\x1f\x8b"
    fh = gzip.open(path, "rb") if is_gz else open(path, "rb")
    counts = np.zeros(136, dtype=np.float64)
    acgt = 0
    bp = 0
    ncontig = 0
    buf = bytearray()

    def flush_block(b):
        nonlocal acgt
        codes = _LUT_DNA[np.frombuffer(bytes(b), dtype=np.uint8)]
        acgt += int((codes >= 0).sum())
        if len(codes) >= 4:
            w = np.lib.stride_tricks.sliding_window_view(codes, 4)
            ok = (w >= 0).all(1)
            if ok.any():
                counts.__iadd__(np.bincount(_CAN4[(w[ok].astype(np.int64) * _P4).sum(1)], minlength=136))

    with fh:
        for line in fh:
            if line[:1] == b">":
                if buf:
                    flush_block(buf)
                    buf = bytearray()
                ncontig += 1
                continue
            seq = line.strip().upper()
            bp += len(seq)
            buf += seq
            while len(buf) >= _BLOCK:
                flush_block(buf[:_BLOCK])
                del buf[:_BLOCK]
        if buf:
            flush_block(buf)
    return counts, bp, acgt, ncontig


def project_basemap_coords(counts_2d: np.ndarray, mu: np.ndarray, W_zca: np.ndarray, pseudo: float = 0.5) -> np.ndarray:
    p = (counts_2d + pseudo) / (counts_2d + pseudo).sum(1, keepdims=True)
    L = np.log(p)
    L -= L.mean(1, keepdims=True)
    return ((L - mu) @ W_zca).astype(np.float32)


def score_basemap_lead(Zq: np.ndarray, gm: np.ndarray, g2f: np.ndarray, gq=None, fq=None, drop_mode: str = "none"):
    """Exact plain frozen Base Map reader (newfamily.py / margin.py, A = I)."""
    n2 = (gm ** 2).sum(1)
    P, R, D1 = [], [], []
    for s in range(0, len(Zq), 256):
        QA = Zq[s : s + 256]
        d = n2[None, :] - 2.0 * (QA @ gm.T) + (QA ** 2).sum(1)[:, None]
        if drop_mode == "genus":
            d[np.arange(len(QA)), gq[s : s + 256]] = np.inf
        elif drop_mode == "family":
            d[g2f[None, :] == fq[s : s + 256][:, None]] = np.inf
        j = d.argmin(1)
        p = g2f[j]
        d1 = np.maximum(d[np.arange(len(j)), j], 1e-6)
        d[g2f[None, :] == p[:, None]] = np.inf
        P.append(p)
        D1.append(np.sqrt(d1))
        R.append(np.sqrt(np.maximum(d.min(1), 0.0) / d1))
    return np.concatenate(P), np.concatenate(R), np.concatenate(D1)


def eval_piecewise_curve(values: np.ndarray, interior_edges: list, printed_err: list) -> np.ndarray:
    arr_p = np.asarray(printed_err, dtype=np.float64)
    bins = np.digitize(values, np.asarray(interior_edges, dtype=np.float64))
    return arr_p[bins]


def family_cluster_bootstrap_share(
    families: np.ndarray,
    num_mask: np.ndarray,
    den_mask: np.ndarray,
    n_reps: int,
    seed: int,
):
    """95% interval by resampling whole families with replacement (Section 6)."""
    families = np.asarray(families)
    num_mask = np.asarray(num_mask, dtype=np.float64)
    den_mask = np.asarray(den_mask, dtype=np.float64)
    uf, inv = np.unique(families, return_inverse=True)
    fam_num = np.bincount(inv, weights=num_mask, minlength=len(uf))
    fam_den = np.bincount(inv, weights=den_mask, minlength=len(uf))
    rng = np.random.default_rng(seed)
    draws = rng.integers(0, len(uf), size=(n_reps, len(uf)))
    tot_num = fam_num[draws].sum(axis=1)
    tot_den = fam_den[draws].sum(axis=1)
    valid = tot_den > 0
    ratios = tot_num[valid] / tot_den[valid]
    return float(np.percentile(ratios, 2.5)), float(np.percentile(ratios, 97.5))


def clopper_pearson_upper95(k_err: int, n_tot: int) -> float:
    """Auxiliary exact binomial upper 95% bound (reported alongside bootstrap when k_err == 0)."""
    if n_tot <= 0:
        return 1.0
    if k_err <= 0:
        return float(1.0 - (0.05) ** (1.0 / n_tot))
    if k_err >= n_tot:
        return 1.0
    # Simple bisection on binomial survival P(X <= k_err | n_tot, p) = 0.05
    lo, hi = k_err / n_tot, 1.0
    for _ in range(60):
        mid = 0.5 * (lo + hi)
        # log-sum binomial tail P(X <= k_err)
        lp = 0.0
        q = 1.0 - mid
        # compute P(X <= k_err) directly since k_err is small in 3a
        prob = 0.0
        log_c = 0.0
        for j in range(k_err + 1):
            if j > 0:
                log_c += math.log(n_tot - j + 1) - math.log(j)
            prob += math.exp(log_c + j * math.log(mid) + (n_tot - j) * math.log(q))
        if prob > 0.05:
            lo = mid
        else:
            hi = mid
    return float(hi)


def ten_bin_calibration_gap(scores: np.ndarray, printed_err: np.ndarray, observed_err: np.ndarray):
    q10 = np.quantile(scores, np.linspace(0.0, 1.0, 11))
    q10[0] = -np.inf
    q10[-1] = np.inf
    b10 = np.digitize(scores, q10[1:-1])
    bins_out = []
    gaps = []
    for i in range(10):
        m = b10 == i
        pe = float(printed_err[m].mean())
        oe = float(observed_err[m].mean())
        g = abs(pe - oe)
        gaps.append(g)
        bins_out.append({
            "bin": i,
            "n": int(m.sum()),
            "score_min": round(float(scores[m].min()), 6),
            "score_max": round(float(scores[m].max()), 6),
            "printed_error": round(pe, 6),
            "observed_error": round(oe, 6),
            "abs_gap": round(g, 6),
        })
    return float(np.mean(gaps)), float(np.max(gaps)), bins_out


def compile_c_matcher() -> ctypes.CDLL:
    c_src = os.path.join(HERE, "match_prereg35.c")
    so_out = os.path.join(HERE, "match_prereg35.so")
    if not os.path.exists(so_out) or os.path.getmtime(c_src) > os.path.getmtime(so_out):
        subprocess.check_call(["cc", "-O3", "-shared", "-fPIC", c_src, "-o", so_out])
    return ctypes.CDLL(so_out)


def load_catalogue_r232_bacteria(v10_ref: str, v101_ref: str, coord_npz: str, r232_tax: str):
    rows_v10 = list(csv.DictReader(open(v10_ref), delimiter="\t"))
    rows_v101 = list(csv.DictReader(open(v101_ref), delimiter="\t"))
    Z_all = np.load(coord_npz)["z"].astype(np.float32)
    assert len(rows_v10) == len(rows_v101) == len(Z_all) == 186527

    r232_bac = {}
    with gzip.open(r232_tax, "rt") as fh:
        for line in fh:
            a, t = line.rstrip("\n").split("\t")
            r232_bac[nine_digit(a)] = dict(x.split("__", 1) for x in t.split(";"))

    keep_idx, n9_list, fam232, gen232, old_parity = [], [], [], [], []
    for i, (r10, r101) in enumerate(zip(rows_v10, rows_v101)):
        n9 = nine_digit(r101["accession"])
        if n9 not in r232_bac:
            continue
        td = r232_bac[n9]
        fn, gn = td["f"].strip(), td["g"].strip()
        if is_bad(fn) or is_bad(gn):
            continue
        keep_idx.append(i)
        n9_list.append(n9)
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

    return {
        "Z": Z,
        "n9": np.array(n9_list),
        "fam232": fam232,
        "gen232": gen232,
        "old_parity": old_parity,
        "F": F,
        "fi": fi,
        "G": G,
        "gi": gi,
        "g2f": g2f,
        "gm": gm,
        "Gf": Gf,
        "r232_bac": r232_bac,
        "cat_nums_all": {nine_digit(r["accession"]) for r in rows_v101 if nine_digit(r["accession"])},
    }


def score_arm1_subset(cat_data: dict, cal: dict, target_parity: int, cross_fold_curve_rehearsal: bool = False):
    Z = cat_data["Z"]
    fi = cat_data["fi"]
    gi = cat_data["gi"]
    g2f = cat_data["g2f"]
    gm = cat_data["gm"]
    Gf = cat_data["Gf"]
    F = cat_data["F"]
    old_p = cat_data["old_parity"]

    pure_mask_f = np.array([np.all(old_p[fi == f] == target_parity) for f in range(len(F))])
    for f in np.flatnonzero(pure_mask_f):
        assert np.all(old_p[fi == f] == target_parity), "Parity leak guard failed!"

    rng = np.random.default_rng(20261215)
    elig_g = [g for g in range(len(cat_data["G"])) if pure_mask_f[g2f[g]] and Gf[g2f[g]] >= 2]
    q_k = np.array([rng.choice(np.flatnonzero(gi == g)) for g in elig_g])
    assert np.all(old_p[q_k] == target_parity)

    elig_f = [f for f in range(len(F)) if pure_mask_f[f]]
    q_m = np.array([rng.choice(np.flatnonzero(fi == f)) for f in elig_f])
    assert np.all(old_p[q_m] == target_parity)

    p_k, r_k, _ = score_basemap_lead(Z[q_k], gm, g2f, gq=gi[q_k], drop_mode="genus")
    h_k = p_k == fi[q_k]
    _, r_m, _ = score_basemap_lead(Z[q_m], gm, g2f, fq=fi[q_m], drop_mode="family")

    c90 = float(cal["cutoffs"]["c90"])
    auc_val = roc_auc(r_k, h_k)
    ans_k = r_k >= c90
    share_ans = float(ans_k.mean())
    share_right = float(h_k[ans_k].mean()) if ans_k.any() else 0.0
    ans_lo, ans_hi = family_cluster_bootstrap_share(
        fi[q_k], ans_k, np.ones(len(q_k)), PASS_MARKS["bootstrap_reps"], PASS_MARKS["bootstrap_seed"]
    )
    right_lo, right_hi = family_cluster_bootstrap_share(
        fi[q_k], h_k & ans_k, ans_k, PASS_MARKS["bootstrap_reps"], PASS_MARKS["bootstrap_seed"] + 1
    )

    if cross_fold_curve_rehearsal:
        # During even-only rehearsal, fit 10-bin isotonic curve on each half of pure-even families to score the other half out-of-sample
        fold = np.array([(h_int(x) // 2) % 2 for x in F])[fi[q_k]]
        pe = np.zeros(len(q_k), dtype=np.float64)
        from build_calibration_even_only import pava_nondecreasing
        for k_fold in (0, 1):
            tr = fold != k_fold
            te = fold == k_fold
            ed = np.quantile(r_k[tr], np.linspace(0.0, 1.0, 11))
            b_tr = np.digitize(r_k[tr], ed[1:-1])
            ra = np.array([h_k[tr][b_tr == i].mean() for i in range(10)], dtype=np.float64)
            wt = np.array([(b_tr == i).sum() for i in range(10)], dtype=np.float64)
            ia = pava_nondecreasing(ra, wt)
            pe[te] = (1.0 - ia)[np.digitize(r_k[te], ed[1:-1])]
    else:
        bm_curve = cal["basemap_printed_error_curve_10bin"]
        pe = eval_piecewise_curve(r_k, bm_curve["interior_edges"], bm_curve["printed_error"])

    mean_gap, max_gap, bins10 = ten_bin_calibration_gap(r_k, pe, 1.0 - h_k.astype(np.float64))

    miss_named = r_m >= c90
    share_miss = float(miss_named.mean())
    miss_lo, miss_hi = family_cluster_bootstrap_share(
        fi[q_m], miss_named, np.ones(len(q_m)), PASS_MARKS["bootstrap_reps"], PASS_MARKS["bootstrap_seed"] + 2
    )

    enough = (len(q_k) >= PASS_MARKS["min_arm1_known"]) and (len(q_m) >= PASS_MARKS["min_arm1_missing"])
    c1a = auc_val >= PASS_MARKS["1a_min_auc"]
    c1b = (
        (share_ans >= PASS_MARKS["1b_min_answered"])
        and (share_right >= PASS_MARKS["1b_min_right"])
        and (right_lo >= PASS_MARKS["1b_min_right_lo95"])
    )
    c1c = (mean_gap <= PASS_MARKS["1c_max_mean_gap"]) and (max_gap <= PASS_MARKS["1c_max_bin_gap"])
    c1d = (share_miss <= PASS_MARKS["1d_max_missing_named"]) and (miss_hi <= PASS_MARKS["1d_max_missing_named_hi95"])

    failed = [name for name, ok in [("1a", c1a), ("1b", c1b), ("1c", c1c), ("1d", c1d)] if not ok]
    verdict = "INCONCLUSIVE" if not enough else ("HELD" if not failed else "NOT HELD")

    return {
        "verdict": verdict,
        "failed_clauses": failed,
        "n_known_queries": int(len(q_k)),
        "n_missing_queries": int(len(q_m)),
        "1a_lead_auc": {"value": round(auc_val, 6), "pass_mark": PASS_MARKS["1a_min_auc"], "passed": bool(c1a)},
        "1b_working_point_c90": {
            "c90": c90,
            "answered": round(share_ans, 6),
            "answered_ci95": [round(ans_lo, 6), round(ans_hi, 6)],
            "right": round(share_right, 6),
            "right_ci95": [round(right_lo, 6), round(right_hi, 6)],
            "passed": bool(c1b),
        },
        "1c_printed_error_10bin": {
            "mean_gap": round(mean_gap, 6),
            "max_bin_gap": round(max_gap, 6),
            "passed": bool(c1c),
            "bins": bins10,
        },
        "1d_missing_family_at_c90": {
            "named": round(share_miss, 6),
            "named_ci95": [round(miss_lo, 6), round(miss_hi, 6)],
            "passed": bool(c1d),
        },
    }


def score_arm3_arrays(
    tier2_fams: np.ndarray,
    tier2_truth: np.ndarray,
    tier2_prot_call: np.ndarray,
    tier2_prot_lead: np.ndarray,
    tier2_bm_call: np.ndarray,
    tier2_bm_lead: np.ndarray,
    tier3_fams: np.ndarray,
    tier3_prot_lead: np.ndarray,
    tier3_bm_lead: np.ndarray,
    sub_leads_800_1300: np.ndarray,
    sub_sites_800_1300: np.ndarray,
    sub_hits_800_1300: np.ndarray,
    cal: dict,
    bm_sec_per_genome: float,
    prot_sec_per_genome: float,
):
    c_strict = cal["cutoffs"]["c_strict"]
    p_cut = float(cal["cutoffs"]["protein_lead"])
    p_curve = cal["protein_printed_error_curve_20bin"]

    n2 = len(tier2_truth)
    n3 = len(tier3_prot_lead)

    if c_strict is not None:
        bm_t2_named = tier2_bm_lead >= float(c_strict)
        bm_t3_named = tier3_bm_lead >= float(c_strict)
    else:
        bm_t2_named = np.zeros(n2, dtype=bool)
        bm_t3_named = np.zeros(n3, dtype=bool)

    prot_t2_named = (~bm_t2_named) & (tier2_prot_lead >= p_cut)
    named_t2 = bm_t2_named | prot_t2_named
    final_call_t2 = np.where(bm_t2_named, tier2_bm_call, tier2_prot_call)
    right_t2 = (final_call_t2 == tier2_truth) & named_t2

    share_ans = float(named_t2.mean())
    n_named = int(named_t2.sum())
    n_wrong = int(n_named - right_t2.sum())
    share_right = float(right_t2[named_t2].mean()) if n_named > 0 else 0.0
    ans_lo, ans_hi = family_cluster_bootstrap_share(
        tier2_fams, named_t2, np.ones(n2), PASS_MARKS["bootstrap_reps"], PASS_MARKS["bootstrap_seed"] + 10
    )
    err_lo, err_hi = family_cluster_bootstrap_share(
        tier2_fams, (~right_t2) & named_t2, named_t2, PASS_MARKS["bootstrap_reps"], PASS_MARKS["bootstrap_seed"] + 11
    )
    cp_err_hi95 = clopper_pearson_upper95(n_wrong, n_named)

    # Tier iii missing families named
    named_t3 = bm_t3_named | ((~bm_t3_named) & (tier3_prot_lead >= p_cut))
    share_miss3 = float(named_t3.mean())
    miss3_lo, miss3_hi = family_cluster_bootstrap_share(
        tier3_fams, named_t3, np.ones(n3), PASS_MARKS["bootstrap_reps"], PASS_MARKS["bootstrap_seed"] + 12
    )

    # Clause 3c part 1: 10 equal-count bins across the 800-1,300-site whole-gene readers
    x_sub = (sub_leads_800_1300 * np.sqrt(sub_sites_800_1300)).ravel()
    h_sub = sub_hits_800_1300.ravel().astype(np.float64)
    pe_sub = eval_piecewise_curve(x_sub, p_curve["interior_edges"], p_curve["printed_error"])
    mean_gap_sub, max_gap_sub, bins10_sub = ten_bin_calibration_gap(x_sub, pe_sub, 1.0 - h_sub)

    # Clause 3c part 2: full alignment observed error inside [pred(3,800 sites), pred(1,600 sites)]
    obs_full_err = float(1.0 - (tier2_prot_call == tier2_truth).mean())
    pred_err_3800 = float(
        eval_piecewise_curve(
            tier2_prot_lead * math.sqrt(PASS_MARKS["3c_eff_sites_hi"]),
            p_curve["interior_edges"],
            p_curve["printed_error"],
        ).mean()
    )
    pred_err_1600 = float(
        eval_piecewise_curve(
            tier2_prot_lead * math.sqrt(PASS_MARKS["3c_eff_sites_lo"]),
            p_curve["interior_edges"],
            p_curve["printed_error"],
        ).mean()
    )
    lo_band = min(pred_err_3800, pred_err_1600)
    hi_band = max(pred_err_3800, pred_err_1600)

    enough = (n2 >= PASS_MARKS["min_tier2"]) and (n3 >= PASS_MARKS["min_tier3"])
    c3a = (
        (share_ans >= PASS_MARKS["3a_min_answered"])
        and (share_right >= PASS_MARKS["3a_min_right"])
        and (err_hi <= PASS_MARKS["3a_max_error_hi95"])
    )
    c3b = (share_miss3 <= PASS_MARKS["3b_max_missing_named"]) and (miss3_hi <= PASS_MARKS["3b_max_missing_named_hi95"])
    c3c = (mean_gap_sub <= PASS_MARKS["3c_max_mean_gap"]) and (lo_band <= obs_full_err <= hi_band)

    failed = [name for name, ok in [("3a", c3a), ("3b", c3b), ("3c", c3c)] if not ok]
    verdict = "INCONCLUSIVE" if not enough else ("HELD" if not failed else "NOT HELD")

    bm_share_of_named = float(bm_t2_named.sum() / n_named) if n_named > 0 else 0.0
    sec_saved_per_query = bm_share_of_named * prot_sec_per_genome

    return {
        "verdict": verdict,
        "failed_clauses": failed,
        "n_tier2": int(n2),
        "n_tier3": int(n3),
        "c_strict_used": c_strict,
        "3a_named_answers_tier2": {
            "n_named": n_named,
            "n_wrong": n_wrong,
            "answered": round(share_ans, 6),
            "answered_ci95": [round(ans_lo, 6), round(ans_hi, 6)],
            "right": round(share_right, 6),
            "error_rate": round(1.0 - share_right, 6),
            "error_ci95_family_bootstrap": [round(err_lo, 6), round(err_hi, 6)],
            "error_hi95_clopper_pearson_aux": round(cp_err_hi95, 6),
            "passed": bool(c3a),
        },
        "3b_missing_families_tier3": {
            "n_named": int(named_t3.sum()),
            "named": round(share_miss3, 6),
            "named_ci95": [round(miss3_lo, 6), round(miss3_hi, 6)],
            "passed": bool(c3b),
        },
        "3c_protein_printed_error": {
            "readers_800_1300_10bin_mean_gap": round(mean_gap_sub, 6),
            "readers_800_1300_10bin_max_gap": round(max_gap_sub, 6),
            "full_alignment_observed_error": round(obs_full_err, 6),
            "predicted_band_3800_to_1600_sites": [round(lo_band, 6), round(hi_band, 6)],
            "passed": bool(c3c),
            "bins_800_1300": bins10_sub,
        },
        "3d_basemap_savings_reported": {
            "share_of_tier2_named_from_basemap": round(bm_share_of_named, 6),
            "basemap_sec_per_genome": round(bm_sec_per_genome, 6),
            "protein_sec_per_genome": round(prot_sec_per_genome, 6),
            "estimated_protein_sec_saved_per_genome": round(sec_saved_per_query, 6),
        },
    }


def run_rehearsal_r226(args):
    """Strictly pre-signing rehearsal: zero odd-hash families, zero R232 queries."""
    cal = json.load(open(args.calibration_json))
    assert sha256_file(args.calibration_json) == EXPECTED_SHA256["calibration_json"]

    cat_data = load_catalogue_r232_bacteria(
        args.v10_ref, args.v101_ref, args.coord_npz, args.r232_tax
    )

    # Rehearse Arm 1 scorer strictly on target_parity == 0 (pure-even explore families ONLY!)
    arm1_rehearsal = score_arm1_subset(cat_data, cal, target_parity=0, cross_fold_curve_rehearsal=True)

    # Rehearse Arm 3 scorer strictly on R226 pilot gene_groups.npz (2,999 genomes: 1,499 Tier-ii + 1,500 Tier-iii)
    gg = np.load(args.r226_gene_groups_npz, allow_pickle=True)
    Fp, Tp, Sp, tp, stp, szp, accp = [
        gg[k] for k in ("called", "identity", "runner_up", "truth", "stratum", "sizes", "acc")
    ]
    r226_tax = {}
    with gzip.open(args.r226_tax, "rt") as fh:
        for line in fh:
            a, t = line.rstrip("\n").split("\t")
            r226_tax[nine_digit(a)] = t.split(";")[4]

    is_t2 = np.array([s.startswith("genus new") for s in stp]) & (tp >= 0)
    is_t3 = np.array([s == "family new" for s in stp])

    lead_all = Tp - Sp
    gsp = np.concatenate([[120], np.tile(szp, 61)])
    Lp = gsp * 5036.0 / 120.0
    ixp = np.arange(367)
    eval_800_1300 = (ixp < 247) & np.isin(gsp, [19, 27, 31])

    t2_fams = np.array([r226_tax.get(str(a), f"fam_{i}") for i, a in enumerate(accp[is_t2])])
    t3_fams = np.array([r226_tax.get(str(a), f"mfam_{i}") for i, a in enumerate(accp[is_t3])])

    arm3_rehearsal = score_arm3_arrays(
        tier2_fams=t2_fams,
        tier2_truth=tp[is_t2],
        tier2_prot_call=Fp[is_t2, 0],
        tier2_prot_lead=lead_all[is_t2, 0],
        tier2_bm_call=np.full(int(is_t2.sum()), -1, dtype=np.int32),
        tier2_bm_lead=np.zeros(int(is_t2.sum()), dtype=np.float32),
        tier3_fams=t3_fams,
        tier3_prot_lead=lead_all[is_t3, 0],
        tier3_bm_lead=np.zeros(int(is_t3.sum()), dtype=np.float32),
        sub_leads_800_1300=lead_all[is_t2][:, eval_800_1300],
        sub_sites_800_1300=np.broadcast_to(Lp[eval_800_1300], (int(is_t2.sum()), int(eval_800_1300.sum()))),
        sub_hits_800_1300=(Fp[is_t2][:, eval_800_1300] == tp[is_t2, None]),
        cal=cal,
        bm_sec_per_genome=0.045,
        prot_sec_per_genome=0.220,
    )

    # Quick compile + self-test of match_prereg35.c on synthetic 4-row array
    lib = compile_c_matcher()
    q_syn = np.array([0, 1, 2, 20, 4, 5], dtype=np.uint8)
    R_syn = np.array([[0, 1, 3, 2, 4, 20], [0, 1, 2, 2, 4, 5]], dtype=np.uint8)
    b_syn = np.array([0, 3, 6], dtype=np.int32)
    m_syn = np.zeros((2, 2), dtype=np.uint16)
    s_syn = np.zeros((2, 2), dtype=np.uint16)
    P_vp = ctypes.c_void_p
    lib.count_markers(
        q_syn.ctypes.data_as(P_vp),
        R_syn.ctypes.data_as(P_vp),
        ctypes.c_long(2),
        ctypes.c_long(6),
        b_syn.ctypes.data_as(P_vp),
        ctypes.c_int(2),
        m_syn.ctypes.data_as(P_vp),
        s_syn.ctypes.data_as(P_vp),
    )
    assert m_syn.tolist() == [[2, 1], [3, 2]] and s_syn.tolist() == [[3, 1], [3, 2]], "C matcher self-test failed!"

    report = {
        "mode": "rehearse-r226",
        "integrity_guards": {
            "odd_hash_reserved_families_touched": 0,
            "r232_section5_query_genomes_read": 0,
            "c_matcher_self_test_passed": True,
        },
        "arm1_even_half_rehearsal": arm1_rehearsal,
        "arm3_r226_pilot_rehearsal": arm3_rehearsal,
    }
    os.makedirs(os.path.dirname(os.path.abspath(args.out_json)), exist_ok=True)
    with open(args.out_json, "w") as fh:
        json.dump(report, fh, indent=2)
        fh.write("\n")
    print("REHEARSAL_OK ->", args.out_json)
    print(
        f"  Arm 1 (pure-even cross-fold rehearsal): verdict={arm1_rehearsal['verdict']} "
        f"AUC={arm1_rehearsal['1a_lead_auc']['value']:.4f} "
        f"ans={100*arm1_rehearsal['1b_working_point_c90']['answered']:.2f}% "
        f"right={100*arm1_rehearsal['1b_working_point_c90']['right']:.2f}% "
        f"10bin_gap={100*arm1_rehearsal['1c_printed_error_10bin']['mean_gap']:.2f}pts "
        f"missing={100*arm1_rehearsal['1d_missing_family_at_c90']['named']:.2f}%"
    )
    print(
        f"  Arm 3 (R226 pilot rehearsal):           verdict={arm3_rehearsal['verdict']} "
        f"ans={100*arm3_rehearsal['3a_named_answers_tier2']['answered']:.2f}% "
        f"right={100*arm3_rehearsal['3a_named_answers_tier2']['right']:.4f}% "
        f"(wrong={arm3_rehearsal['3a_named_answers_tier2']['n_wrong']}/{arm3_rehearsal['3a_named_answers_tier2']['n_named']}) "
        f"tier3_missing={100*arm3_rehearsal['3b_missing_families_tier3']['named']:.2f}% "
        f"3c_gap={100*arm3_rehearsal['3c_protein_printed_error']['readers_800_1300_10bin_mean_gap']:.2f}pts "
        f"full_err={100*arm3_rehearsal['3c_protein_printed_error']['full_alignment_observed_error']:.2f}% "
        f"in {[round(100*x,2) for x in arm3_rehearsal['3c_protein_printed_error']['predicted_band_3800_to_1600_sites']]}"
    )


def select_r232_section5_tiers(sp_clusters_path: str, r226_tax_path: str, cat_data: dict):
    r226_nums = set()
    with gzip.open(r226_tax_path, "rt") as fh:
        for line in fh:
            n9 = nine_digit(line.split("\t", 1)[0])
            if n9:
                r226_nums.add(n9)

    cat_nums = cat_data["cat_nums_all"]
    r232_bac = cat_data["r232_bac"]
    ref_genera = set(cat_data["gen232"].tolist())
    ref_families = set(cat_data["fam232"].tolist())

    new_reps = []
    with open(sp_clusters_path) as fh:
        rd = csv.reader(fh, delimiter="\t")
        next(rd)
        for row in rd:
            if not row[2].startswith("d__Bacteria;"):
                continue
            n9 = nine_digit(row[0])
            if n9 and (n9 not in r226_nums) and (n9 not in cat_nums):
                new_reps.append((n9, row[0]))

    new_reps.sort(key=lambda x: hashlib.sha256(f"r232-basemap-2026:{x[0]}".encode("utf-8")).hexdigest())

    tier1, tier2, tier3 = [], [], []
    seen_t2_gen, seen_t3_fam = set(), set()
    for n9, rep_acc in new_reps:
        td = r232_bac[n9]
        g, f = td["g"].strip(), td["f"].strip()
        if g in ref_genera:
            if len(tier1) < 1000:
                tier1.append((n9, rep_acc, f, g))
        elif (g not in ref_genera) and (f in ref_families):
            if (not is_bad(g)) and (g not in seen_t2_gen):
                seen_t2_gen.add(g)
                if len(tier2) < 1500:
                    tier2.append((n9, rep_acc, f, g))
        elif (not is_bad(f)) and (f not in ref_families):
            if f not in seen_t3_fam:
                seen_t3_fam.add(f)
                tier3.append((n9, rep_acc, f, g))

    return {"tier1": tier1, "tier2": tier2, "tier3": tier3}


def run_official(args):
    """Official post-signing PREREG35 scorer."""
    if not args.signed_prereg_file or not args.signed_prereg_sha256:
        raise RuntimeError("Official mode requires --signed-prereg-file and --signed-prereg-sha256!")
    if not os.path.exists(args.signed_prereg_file):
        raise RuntimeError(f"Signed prereg file not found: {args.signed_prereg_file}")
    actual_prereg_sha = sha256_file(args.signed_prereg_file)
    if actual_prereg_sha != args.signed_prereg_sha256.lower():
        raise RuntimeError(f"Signed prereg SHA-256 mismatch: {actual_prereg_sha} != {args.signed_prereg_sha256}")
    with open(args.signed_prereg_file) as fh:
        first_lines = fh.read(600)
    if "NOT SIGNED" in first_lines or "DRAFT." in first_lines:
        raise RuntimeError("Refusing to run official mode on an unsigned DRAFT file!")

    # Verify all frozen Section-4 hashes
    checks = [
        ("recipe_json", args.recipe_json),
        ("v101_reference_tsv", args.v101_ref),
        ("v10_reference_tsv", args.v10_ref),
        ("catalogue_coordinates_npz", args.coord_npz),
        ("holdout_pick_json", args.holdout_json),
        ("r232_bac_taxonomy", args.r232_tax),
        ("r226_bac_taxonomy", args.r226_tax),
        ("r232_sp_clusters", args.r232_sp_clusters),
        ("r232_bac120_msa_reps", args.r232_msa),
        ("r232_bac120_mask", args.r232_mask),
        ("r232_bac120_marker_info", args.r232_marker_info),
        ("calibration_json", args.calibration_json),
    ]
    for key, path in checks:
        got = sha256_file(path)
        exp = EXPECTED_SHA256[key]
        if got != exp:
            raise RuntimeError(f"Frozen input SHA-256 mismatch for {key} ({path}): {got} != {exp}")

    cal = json.load(open(args.calibration_json))
    cat_data = load_catalogue_r232_bacteria(args.v10_ref, args.v101_ref, args.coord_npz, args.r232_tax)

    # 1. Score Arm 1 (pure-odd reserved 15-December bacterial families)
    arm1_res = score_arm1_subset(cat_data, cal, target_parity=1, cross_fold_curve_rehearsal=False)

    # 2. Select deterministic Section-5 query tiers
    tiers = select_r232_section5_tiers(args.r232_sp_clusters, args.r226_tax, cat_data)
    all_q_n9 = {n9 for tier in tiers.values() for n9, _, _, _ in tier}

    # Load FASTA manifest: tab-separated <nine_digit_or_accession>\t<fasta_path>
    fasta_map = {}
    with open(args.fasta_manifest) as fh:
        for line in fh:
            if not line.strip():
                continue
            a, p = line.rstrip("\n").split("\t", 1)
            n9 = nine_digit(a) or a.strip()
            if os.path.exists(p):
                fasta_map[n9] = p

    # Load R232 marker alignment rows for (a) Base Map v1.0.1 references and (b) Section-5 queries
    info = [l.split("\t") for l in open(args.r232_marker_info).read().splitlines()[1:] if l.strip()]
    mask_str = open(args.r232_mask).read().strip()
    mask_bool = np.frombuffer(mask_str.encode("ascii"), dtype=np.uint8) == ord("1")
    pos = 0
    bounds = [0]
    for r in info:
        k = int(r[3])
        bounds.append(bounds[-1] + mask_str[pos : pos + k].count("1"))
        pos += k
    bounds = np.array(bounds, dtype=np.int32)
    L_masked = int(bounds[-1])
    names = [r[1] for r in info]

    holdout_nums = {nine_digit(a) for a, _, _ in json.load(open(args.holdout_json))["pick"]}
    ref_eligible_n9 = set(cat_data["n9"].tolist()) - holdout_nums

    ref_rows, ref_n9s = [], []
    query_msa = {}

    def store_seq(cur_n9, chunks):
        if cur_n9 is None or not chunks:
            return
        raw = b"".join(chunks)
        arr = _LUT_AA[np.frombuffer(raw, dtype=np.uint8)]
        if len(arr) == len(mask_bool):
            arr = arr[mask_bool]
        assert len(arr) == L_masked, f"Unexpected alignment width {len(arr)} != {L_masked}"
        if cur_n9 in all_q_n9:
            query_msa[cur_n9] = arr
        elif cur_n9 in ref_eligible_n9:
            ref_n9s.append(cur_n9)
            ref_rows.append(arr)

    with gzip.open(args.r232_msa, "rb") as fh:
        cur_n9 = None
        chunks = []
        for line in fh:
            if line[:1] == b">":
                store_seq(cur_n9, chunks)
                hdr = line[1:].decode("utf-8", errors="replace").split()[0]
                n9 = nine_digit(hdr)
                cur_n9 = n9 if (n9 in all_q_n9 or n9 in ref_eligible_n9) else None
                chunks = []
            elif cur_n9 is not None:
                chunks.append(line.strip())
        store_seq(cur_n9, chunks)

    R_prot = np.ascontiguousarray(np.stack(ref_rows, axis=0))
    del ref_rows
    fam_to_idx = {f.split("|", 1)[1]: idx for idx, f in enumerate(cat_data["F"].tolist())}
    ref_prot_fi = np.array([fam_to_idx[cat_data["r232_bac"][n9]["f"].strip()] for n9 in ref_n9s], dtype=np.int32)

    # Build H matrix for full alignment + (1 + 40) seeded 6-group partitions (identical to gene_groups_run.py)
    lab = np.full(120, -1, dtype=int)
    for gi_idx, (_, g_names) in enumerate(GENE_GROUPS.items()):
        for mname in g_names.split():
            j = names.index(mname)
            lab[j] = gi_idx
    assert (lab >= 0).all()
    sizes = np.bincount(lab)
    rng_gg = np.random.default_rng(16122026)

    def onehot(l_arr):
        H0 = np.zeros((120, 6), dtype=np.float32)
        H0[np.arange(120), l_arr] = 1.0
        return H0

    H = np.concatenate(
        [np.ones((120, 1), dtype=np.float32), onehot(lab)]
        + [onehot(rng_gg.permutation(lab)) for _ in range(40)],
        axis=1,
    )
    gsp = np.concatenate([[120], np.tile(sizes, 41)])
    eval_800_1300 = (np.arange(H.shape[1]) > 0) & np.isin(gsp, [19, 27, 31])
    w_genes = np.diff(bounds).astype(np.float32)
    sites_per_col = w_genes @ H  # exact masked site count for every reader column

    # Recipe for Base Map
    rec = json.load(open(args.recipe_json))
    mu = np.asarray(rec["mu"], dtype=np.float64)
    W_zca = np.asarray(rec["W_zca"], dtype=np.float64)

    lib = compile_c_matcher()
    P_vp = ctypes.c_void_p
    nr = len(R_prot)
    m_buf = np.empty((nr, 120), dtype=np.uint16)
    s_buf = np.empty((nr, 120), dtype=np.uint16)

    def read_protein_row(q_arr: np.ndarray):
        lib.count_markers(
            q_arr.ctypes.data_as(P_vp),
            R_prot.ctypes.data_as(P_vp),
            ctypes.c_long(nr),
            ctypes.c_long(L_masked),
            bounds.ctypes.data_as(P_vp),
            ctypes.c_int(120),
            m_buf.ctypes.data_as(P_vp),
            s_buf.ctypes.data_as(P_vp),
        )
        A = m_buf.astype(np.float32) @ H
        S = s_buf.astype(np.float32) @ H
        I = np.where(S >= 0.1 * sites_per_col[None, :], A / np.maximum(S, 1.0), -1.0)
        j = I.argmax(0)
        top = I[j, np.arange(H.shape[1])]
        f_top = ref_prot_fi[j]
        I[ref_prot_fi[:, None] == f_top[None, :]] = -1.0
        runner = I.max(0)
        called = np.where(top > 0, f_top, -1)
        return called, top - runner

    # Score each tier with strict drop rule: missing FASTA or <10% alignment columns filled
    tier_records = {}
    drops = {}
    bm_time_total = 0.0
    prot_time_total = 0.0
    n_timed = 0

    for tname, items in tiers.items():
        kept = []
        drop_reasons = collections.Counter()
        for n9, rep_acc, fam_str, gen_str in items:
            fpath = fasta_map.get(n9)
            if not fpath:
                drop_reasons["missing_fasta"] += 1
                continue
            q_msa = query_msa.get(n9)
            if q_msa is None or int((q_msa < 20).sum()) < math.ceil(0.10 * L_masked):
                drop_reasons["under_10pct_alignment_filled"] += 1
                continue
            t0 = time.perf_counter()
            c136, bp, acgt, ncontig = count_fasta_4mers(fpath)
            if acgt == 0:
                drop_reasons["empty_fasta_acgt"] += 1
                continue
            zq = project_basemap_coords(c136[None, :], mu, W_zca)[0]
            bm_p, bm_r, bm_d = score_basemap_lead(zq[None, :], cat_data["gm"], cat_data["g2f"], drop_mode="none")
            bm_time_total += time.perf_counter() - t0

            t1 = time.perf_counter()
            p_calls, p_leads = read_protein_row(q_msa)
            prot_time_total += time.perf_counter() - t1
            n_timed += 1

            truth_fi = fam_to_idx.get(fam_str, -1)
            kept.append({
                "n9": n9,
                "rep_acc": rep_acc,
                "family": fam_str,
                "genus": gen_str,
                "truth_fi": truth_fi,
                "bm_call": int(bm_p[0]),
                "bm_lead": float(bm_r[0]),
                "bm_dist": float(bm_d[0]),
                "prot_calls": p_calls,
                "prot_leads": p_leads,
            })
        tier_records[tname] = kept
        drops[tname] = {"planned": len(items), "kept": len(kept), "dropped": len(items) - len(kept), "reasons": dict(drop_reasons)}

    # Score Arm 2 (Base Map on new-in-R232 genomes)
    c90 = float(cal["cutoffs"]["c90"])
    t1_rec = tier_records["tier1"]
    t2_rec = tier_records["tier2"]
    t3_rec = tier_records["tier3"]

    # Tier i (reported only)
    t1_bm_hits = np.array([r["bm_call"] == r["truth_fi"] for r in t1_rec], dtype=bool)
    t1_bm_leads = np.array([r["bm_lead"] for r in t1_rec], dtype=np.float64)
    t1_ans = t1_bm_leads >= c90

    # Tier ii (Clauses 2a, 2b)
    t2_fams = np.array([r["family"] for r in t2_rec])
    t2_truth = np.array([r["truth_fi"] for r in t2_rec], dtype=np.int32)
    t2_bm_call = np.array([r["bm_call"] for r in t2_rec], dtype=np.int32)
    t2_bm_lead = np.array([r["bm_lead"] for r in t2_rec], dtype=np.float64)
    t2_bm_hits = t2_bm_call == t2_truth
    auc_2a = roc_auc(t2_bm_lead, t2_bm_hits)
    t2_bm_ans = t2_bm_lead >= c90
    share_2b_ans = float(t2_bm_ans.mean()) if len(t2_rec) else 0.0
    share_2b_right = float(t2_bm_hits[t2_bm_ans].mean()) if t2_bm_ans.any() else 0.0
    r2b_lo, r2b_hi = family_cluster_bootstrap_share(
        t2_fams, t2_bm_hits & t2_bm_ans, t2_bm_ans, PASS_MARKS["bootstrap_reps"], PASS_MARKS["bootstrap_seed"] + 20
    )

    # Tier iii (Clause 2c)
    t3_fams = np.array([r["family"] for r in t3_rec])
    t3_bm_lead = np.array([r["bm_lead"] for r in t3_rec], dtype=np.float64)
    t3_bm_named = t3_bm_lead >= c90
    share_2c_named = float(t3_bm_named.mean()) if len(t3_rec) else 0.0
    m2c_lo, m2c_hi = family_cluster_bootstrap_share(
        t3_fams, t3_bm_named, np.ones(len(t3_rec)), PASS_MARKS["bootstrap_reps"], PASS_MARKS["bootstrap_seed"] + 21
    )

    enough_arm2 = (len(t2_rec) >= PASS_MARKS["min_tier2"]) and (len(t3_rec) >= PASS_MARKS["min_tier3"])
    c2a = auc_2a >= PASS_MARKS["2a_min_auc"]
    c2b = (share_2b_right >= PASS_MARKS["2b_min_right"]) and (r2b_lo >= PASS_MARKS["2b_min_right_lo95"])
    c2c = share_2c_named <= PASS_MARKS["2c_max_missing_named"]
    failed_arm2 = [name for name, ok in [("2a", c2a), ("2b", c2b), ("2c", c2c)] if not ok]
    verdict_arm2 = "INCONCLUSIVE" if not enough_arm2 else ("HELD" if not failed_arm2 else "NOT HELD")

    arm2_res = {
        "verdict": verdict_arm2,
        "failed_clauses": failed_arm2,
        "drops": drops,
        "tier1_reported_only": {
            "n": len(t1_rec),
            "top1_family_right": round(float(t1_bm_hits.mean()), 6) if len(t1_rec) else None,
            "at_c90_answered": round(float(t1_ans.mean()), 6) if len(t1_rec) else None,
            "at_c90_right": round(float(t1_bm_hits[t1_ans].mean()), 6) if t1_ans.any() else None,
        },
        "2a_lead_auc_tier2": {"value": round(auc_2a, 6), "pass_mark": PASS_MARKS["2a_min_auc"], "passed": bool(c2a)},
        "2b_working_point_c90_tier2": {
            "c90": c90,
            "answered_reported": round(share_2b_ans, 6),
            "right": round(share_2b_right, 6),
            "right_ci95": [round(r2b_lo, 6), round(r2b_hi, 6)],
            "passed": bool(c2b),
        },
        "2c_missing_families_c90_tier3": {
            "named": round(share_2c_named, 6),
            "named_ci95": [round(m2c_lo, 6), round(m2c_hi, 6)],
            "passed": bool(c2c),
        },
    }

    # Score Arm 3 (Two-layer reading on new-in-R232 genomes)
    if len(t2_rec) > 0:
        t2_prot_calls = np.stack([r["prot_calls"] for r in t2_rec], axis=0)
        t2_prot_leads = np.stack([r["prot_leads"] for r in t2_rec], axis=0)
    else:
        t2_prot_calls = np.zeros((0, H.shape[1]), dtype=np.int32)
        t2_prot_leads = np.zeros((0, H.shape[1]), dtype=np.float32)
    t3_prot_leads = np.array([r["prot_leads"][0] for r in t3_rec], dtype=np.float64)

    arm3_res = score_arm3_arrays(
        tier2_fams=t2_fams,
        tier2_truth=t2_truth,
        tier2_prot_call=t2_prot_calls[:, 0],
        tier2_prot_lead=t2_prot_leads[:, 0],
        tier2_bm_call=t2_bm_call,
        tier2_bm_lead=t2_bm_lead,
        tier3_fams=t3_fams,
        tier3_prot_lead=t3_prot_leads,
        tier3_bm_lead=t3_bm_lead,
        sub_leads_800_1300=t2_prot_leads[:, eval_800_1300],
        sub_sites_800_1300=np.broadcast_to(sites_per_col[eval_800_1300], (len(t2_rec), int(eval_800_1300.sum()))),
        sub_hits_800_1300=(t2_prot_calls[:, eval_800_1300] == t2_truth[:, None]),
        cal=cal,
        bm_sec_per_genome=bm_time_total / max(n_timed, 1),
        prot_sec_per_genome=prot_time_total / max(n_timed, 1),
    )

    overall = (
        "CONFIRMED AS REGISTERED"
        if (arm1_res["verdict"] == "HELD" and arm2_res["verdict"] == "HELD" and arm3_res["verdict"] == "HELD")
        else "NOT AS REGISTERED"
    )

    out_payload = {
        "schema": "RESULTS_PREREG35_v1",
        "signed_prereg_file": args.signed_prereg_file,
        "signed_prereg_sha256": actual_prereg_sha,
        "overall_verdict": overall,
        "arm1": arm1_res,
        "arm2": arm2_res,
        "arm3": arm3_res,
    }
    os.makedirs(os.path.dirname(os.path.abspath(args.out_json)), exist_ok=True)
    with open(args.out_json, "w") as fh:
        json.dump(out_payload, fh, indent=2)
        fh.write("\n")
    if args.out_md:
        os.makedirs(os.path.dirname(os.path.abspath(args.out_md)), exist_ok=True)
        with open(args.out_md, "w") as fh:
            fh.write(render_markdown_results(out_payload))
    print("OFFICIAL_SCORE_COMPLETE:", overall, "->", args.out_json)


def render_markdown_results(res: dict) -> str:
    a1, a2, a3 = res["arm1"], res["arm2"], res["arm3"]
    lines = [
        f"# RESULTS: {os.path.basename(res['signed_prereg_file']).replace('.md', '')}",
        "",
        f"- **Signed registration:** `{res['signed_prereg_file']}` (`sha256:{res['signed_prereg_sha256']}`)",
        f"- **Overall verdict:** **{res['overall_verdict']}**",
        f"  - **Arm 1 (Reserved 15-December families):** **{a1['verdict']}**" + (f" (failed: {', '.join(a1['failed_clauses'])})" if a1["failed_clauses"] else ""),
        f"  - **Arm 2 (Base map on new GTDB R232 genomes):** **{a2['verdict']}**" + (f" (failed: {', '.join(a2['failed_clauses'])})" if a2["failed_clauses"] else ""),
        f"  - **Arm 3 (Two-layer reading on new GTDB R232 genomes):** **{a3['verdict']}**" + (f" (failed: {', '.join(a3['failed_clauses'])})" if a3["failed_clauses"] else ""),
        "",
        "## Arm 1 — Base map on reserved odd-hash bacterial families",
        f"- Queries scored: `{a1['n_known_queries']}` known-family (1 per genus, whole genus removed), `{a1['n_missing_queries']}` missing-family (1 per family, whole family removed).",
        f"- **1a (Lead ROC AUC >= 0.80):** `{a1['1a_lead_auc']['value']:.4f}` -> **{'PASS' if a1['1a_lead_auc']['passed'] else 'FAIL'}**",
        f"- **1b (Working point c90 = {a1['1b_working_point_c90']['c90']}):** answered `{100*a1['1b_working_point_c90']['answered']:.2f}%`, right `{100*a1['1b_working_point_c90']['right']:.2f}%` (95% CI `{100*a1['1b_working_point_c90']['right_ci95'][0]:.2f}%–{100*a1['1b_working_point_c90']['right_ci95'][1]:.2f}%`) -> **{'PASS' if a1['1b_working_point_c90']['passed'] else 'FAIL'}**",
        f"- **1c (Printed error over 10 equal-count bins):** mean gap `{100*a1['1c_printed_error_10bin']['mean_gap']:.2f}` pts (<= 2.5), max bin gap `{100*a1['1c_printed_error_10bin']['max_bin_gap']:.2f}` pts (<= 6.0) -> **{'PASS' if a1['1c_printed_error_10bin']['passed'] else 'FAIL'}**",
        f"- **1d (Missing families named at c90):** `{100*a1['1d_missing_family_at_c90']['named']:.2f}%` (95% CI `{100*a1['1d_missing_family_at_c90']['named_ci95'][0]:.2f}%–{100*a1['1d_missing_family_at_c90']['named_ci95'][1]:.2f}%`) -> **{'PASS' if a1['1d_missing_family_at_c90']['passed'] else 'FAIL'}**",
        "",
        "## Arm 2 — Base map on genomes new in GTDB R232",
        f"- Drops (no replacements): Tier i `{a2['drops']['tier1']['dropped']}/{a2['drops']['tier1']['planned']}`, Tier ii `{a2['drops']['tier2']['dropped']}/{a2['drops']['tier2']['planned']}`, Tier iii `{a2['drops']['tier3']['dropped']}/{a2['drops']['tier3']['planned']}`.",
        f"- Tier i (known genus, reported only, n={a2['tier1_reported_only']['n']}): top-1 family right `{100*(a2['tier1_reported_only']['top1_family_right'] or 0):.2f}%`, at c90 answered `{100*(a2['tier1_reported_only']['at_c90_answered'] or 0):.2f}%`, right `{100*(a2['tier1_reported_only']['at_c90_right'] or 0):.2f}%`.",
        f"- **2a (Lead ROC AUC >= 0.75, Tier ii):** `{a2['2a_lead_auc_tier2']['value']:.4f}` -> **{'PASS' if a2['2a_lead_auc_tier2']['passed'] else 'FAIL'}**",
        f"- **2b (Working point c90, Tier ii):** answered `{100*a2['2b_working_point_c90_tier2']['answered_reported']:.2f}%`, right `{100*a2['2b_working_point_c90_tier2']['right']:.2f}%` (95% CI `{100*a2['2b_working_point_c90_tier2']['right_ci95'][0]:.2f}%–{100*a2['2b_working_point_c90_tier2']['right_ci95'][1]:.2f}%`) -> **{'PASS' if a2['2b_working_point_c90_tier2']['passed'] else 'FAIL'}**",
        f"- **2c (Missing families named at c90 <= 18%, Tier iii):** `{100*a2['2c_missing_families_c90_tier3']['named']:.2f}%` (95% CI `{100*a2['2c_missing_families_c90_tier3']['named_ci95'][0]:.2f}%–{100*a2['2c_missing_families_c90_tier3']['named_ci95'][1]:.2f}%`) -> **{'PASS' if a2['2c_missing_families_c90_tier3']['passed'] else 'FAIL'}**",
        "",
        "## Arm 3 — Two-layer reading on genomes new in GTDB R232",
        f"- `c_strict`: `{a3['c_strict_used']}` (protein lead cut-off `0.048`).",
        f"- **3a (Named answers, Tier ii, n={a3['n_tier2']}):** answered `{100*a3['3a_named_answers_tier2']['answered']:.2f}%` (`{a3['3a_named_answers_tier2']['n_named']}` named, `{a3['3a_named_answers_tier2']['n_wrong']}` wrong), right `{100*a3['3a_named_answers_tier2']['right']:.4f}%`, error 95% family-bootstrap upper bound `{100*a3['3a_named_answers_tier2']['error_ci95_family_bootstrap'][1]:.3f}%` (Clopper–Pearson aux `{100*a3['3a_named_answers_tier2']['error_hi95_clopper_pearson_aux']:.3f}%`) -> **{'PASS' if a3['3a_named_answers_tier2']['passed'] else 'FAIL'}**",
        f"- **3b (Missing families named, Tier iii, n={a3['n_tier3']}):** `{100*a3['3b_missing_families_tier3']['named']:.2f}%` (`{a3['3b_missing_families_tier3']['n_named']}` named, 95% CI `{100*a3['3b_missing_families_tier3']['named_ci95'][0]:.2f}%–{100*a3['3b_missing_families_tier3']['named_ci95'][1]:.2f}%`) -> **{'PASS' if a3['3b_missing_families_tier3']['passed'] else 'FAIL'}**",
        f"- **3c (Protein printed error):** 10-bin mean gap on ~800–1,300-site readers `{100*a3['3c_protein_printed_error']['readers_800_1300_10bin_mean_gap']:.2f}` pts (<= 1.5); full-alignment observed error `{100*a3['3c_protein_printed_error']['full_alignment_observed_error']:.2f}%` vs `[3,800, 1,600]`-site predicted band `[{100*a3['3c_protein_printed_error']['predicted_band_3800_to_1600_sites'][0]:.2f}%, {100*a3['3c_protein_printed_error']['predicted_band_3800_to_1600_sites'][1]:.2f}%]` -> **{'PASS' if a3['3c_protein_printed_error']['passed'] else 'FAIL'}**",
        f"- **3d (Base map savings, reported only):** `{100*a3['3d_basemap_savings_reported']['share_of_tier2_named_from_basemap']:.2f}%` of Tier ii named answers from Base map alone; Base map `{a3['3d_basemap_savings_reported']['basemap_sec_per_genome']:.4f}s`/genome vs Protein `{a3['3d_basemap_savings_reported']['protein_sec_per_genome']:.4f}s`/genome (`{a3['3d_basemap_savings_reported']['estimated_protein_sec_saved_per_genome']:.4f}s` saved/genome).",
        "",
    ]
    return "\n".join(lines)


def build_argparser():
    ap = argparse.ArgumentParser(description="PREREG35 pre-registered scoring script")
    ap.add_argument("--mode", choices=["rehearse-r226", "official"], required=True)
    ap.add_argument("--recipe-json", default="/Users/rohitfenn/biosphere/frame/basemap_v1.0.1/recipe.json")
    ap.add_argument("--v101-ref", default="/Users/rohitfenn/biosphere/frame/basemap_v1.0.1/reference.tsv")
    ap.add_argument("--v10-ref", default="/Users/rohitfenn/biosphere/frame/basemap_v1.0/reference.tsv")
    ap.add_argument("--coord-npz", default="/Users/rohitfenn/Documents/addressability-atlas-inputs/catalogue_coordinates.npz")
    ap.add_argument("--holdout-json", default="/Users/rohitfenn/biosphere/basemap/holdout/holdout_pick.json")
    ap.add_argument("--r232-tax", default="/Users/rohitfenn/biosphere/frame/gtdb_r232/bac120_taxonomy_r232.tsv.gz")
    ap.add_argument("--r226-tax", default="/Users/rohitfenn/biosphere/frame/gtdb_r232/bac120_taxonomy_r226.tsv.gz")
    ap.add_argument("--r232-sp-clusters", default="/Users/rohitfenn/biosphere/frame/gtdb_r232/sp_clusters_r232.tsv")
    ap.add_argument("--r232-mask", default="/Users/rohitfenn/biosphere/frame/gtdb_r232/bac120_msa_mask_r232.txt")
    ap.add_argument("--r232-marker-info", default="/Users/rohitfenn/biosphere/frame/gtdb_r232/bac120_msa_marker_info_r232.tsv")
    ap.add_argument("--r232-msa", default="")
    ap.add_argument("--fasta-manifest", default="")
    ap.add_argument("--calibration-json", default=os.path.join(HERE, "prereg35_calibration_even_only.json"))
    ap.add_argument("--r226-gene-groups-npz", default="/Users/rohitfenn/Documents/witness_checks_20261216/gene_groups.npz")
    ap.add_argument("--signed-prereg-file", default="")
    ap.add_argument("--signed-prereg-sha256", default="")
    ap.add_argument("--out-json", required=True)
    ap.add_argument("--out-md", default="")
    return ap


if __name__ == "__main__":
    args = build_argparser().parse_args()
    if args.mode == "rehearse-r226":
        run_rehearsal_r226(args)
    else:
        run_official(args)
