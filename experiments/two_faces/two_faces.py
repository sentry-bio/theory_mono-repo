"""PREREG27: The Two Faces of Heredity — Wright–Fisher simulation across landscapes.

Measures forward type maintenance (Eigen error threshold / purifying conservation) and backward genealogy
readability (true-coalescent quartet recovery) on the exact same evolving populations.

Usage (from experiments/two_faces):
    python3 two_faces.py
"""
import hashlib
import json
import os
import time
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
N_POP = 128
N_GEN = 600
REPS = 25


def sha(path):
    return hashlib.sha256(open(path, "rb").read()).hexdigest()


def run_wf(L, mu, landscape, param, rng):
    """Run one Wright–Fisher replicate of N_POP genomes of length L for N_GEN generations.
    Tracks exact parent indices at every generation to recover exact pairwise coalescent times."""
    # Start all at master sequence 0^L
    seqs = np.zeros((N_POP, L), dtype=np.int8)
    parents_hist = np.empty((N_GEN, N_POP), dtype=np.int16)

    for g in range(N_GEN):
        # Compute Hamming distance to master 0^L
        d = (seqs != 0).sum(axis=1)
        if landscape == "neutral":
            w = np.ones(N_POP, dtype=np.float64)
        elif landscape == "sharp":
            w = np.where(d == 0, param, 1.0)
        elif landscape == "mult":
            logw = -param * d
            logw -= logw.max()
            w = np.exp(logw)
        else:
            raise ValueError(landscape)
        p = w / w.sum()
        par = rng.choice(N_POP, size=N_POP, replace=True, p=p).astype(np.int16)
        parents_hist[g] = par
        child = seqs[par].copy()
        # Mutate independently at rate mu (Jukes-Cantor: uniform over 3 other letters)
        mut = rng.random((N_POP, L)) < mu
        if mut.any():
            nm = int(mut.sum())
            child[mut] = (child[mut] + rng.integers(1, 4, size=nm, dtype=np.int8)) % 4
        seqs = child

    # Forward metrics
    d_final = (seqs != 0).sum(axis=1)
    f_master = float((d_final == 0).mean())
    f_near = float((d_final <= 0.1 * L).mean())
    conservation = float(np.clip(1.0 - d_final.mean() / (0.75 * L), 0.0, 1.0))

    # Exact pairwise coalescent times (in generations ago, up to N_GEN)
    anc = np.arange(N_POP, dtype=np.int16)
    coal = np.full((N_POP, N_POP), N_GEN, dtype=np.int16)
    np.fill_diagonal(coal, 0)
    # Track which pairs haven't coalesced yet: fast backward trace
    # At each generation backward, map current lineage ids to parent ids
    for step in range(1, N_GEN + 1):
        anc = parents_hist[N_GEN - step, anc]
        # Find pairs that just coalesced
        same = (anc[:, None] == anc[None, :]) & (coal == N_GEN)
        if same.any():
            coal[same] = step
        if np.all(anc == anc[0]):
            break

    # Pairwise Hamming distance matrix
    H = (seqs[:, None, :] != seqs[None, :, :]).sum(axis=2).astype(np.float64)

    # Sample up to 200 nontrivial true quartets from the exact ultrametric coalescent matrix `coal`
    # For 4 leaves (a,b,c,d), their ultrametric coal distances give a true quartet AB|CD iff
    # coal(a,b) + coal(c,d) + 2*tau <= min(coal(a,c)+coal(b,d), coal(a,d)+coal(b,c)), with tau >= 2 gens
    ok, nq = 0.0, 0
    for _ in range(1500):
        if nq >= 200:
            break
        q = rng.choice(N_POP, size=4, replace=False)
        a, b, c, d_ = int(q[0]), int(q[1]), int(q[2]), int(q[3])
        c0 = int(coal[a, b]) + int(coal[c, d_])
        c1 = int(coal[a, c]) + int(coal[b, d_])
        c2 = int(coal[a, d_]) + int(coal[b, c])
        cs = sorted([(c0, (a, b, c, d_)), (c1, (a, c, b, d_)), (c2, (a, d_, b, c))], key=lambda x: x[0])
        # Ultrametric internal branch tau = (cs[1][0] - cs[0][0]) / 2
        if cs[1][0] - cs[0][0] < 4:  # tau < 2 generations
            continue
        # Require coal within the MRCA < N_GEN so true topology is known
        if cs[1][0] >= 2 * N_GEN:
            continue
        A, B, C_, D = cs[0][1]
        h0 = H[A, B] + H[C_, D]
        h1 = H[A, C_] + H[B, D]
        h2 = H[A, D] + H[B, C_]
        mn = min(h0, h1, h2)
        ties = int(h0 == mn) + int(h1 == mn) + int(h2 == mn)
        if h0 == mn:
            ok += 1.0 / ties
        nq += 1

    g_read = (ok / nq) if nq >= 20 else None
    return dict(f_master=f_master, f_near=f_near, conservation=conservation,
                g_read=g_read, nq=nq, mean_coal=float(coal[np.triu_indices(N_POP, 1)].mean()))


def run_cell(L, mu, landscape, param, seed):
    rng = np.random.default_rng(seed)
    rows = [run_wf(L, mu, landscape, param, rng) for _ in range(REPS)]
    g_vals = [r["g_read"] for r in rows if r["g_read"] is not None]
    return dict(
        L=L, mu=mu, landscape=landscape, param=param, reps=REPS,
        f_master=float(np.mean([r["f_master"] for r in rows])),
        f_near=float(np.mean([r["f_near"] for r in rows])),
        conservation=float(np.mean([r["conservation"] for r in rows])),
        g_read=float(np.mean(g_vals)) if g_vals else None,
        g_read_se=float(np.std(g_vals) / np.sqrt(len(g_vals))) if len(g_vals) > 1 else None,
        mean_coal=float(np.mean([r["mean_coal"] for r in rows])),
    )


def main():
    t0 = time.time()
    with open(f"{HERE}/run.log", "a") as log:
        log.write(f"--- PREREG27 run: {time.strftime('%Y-%m-%d %H:%M:%S %Z')} ---\nfrozen sha256:\n")
        for f in (os.path.abspath(__file__), f"{HERE}/PREREG27_two_faces.md"):
            log.write(f"{sha(f)}  {os.path.basename(f)}\n")

    # Arm 1: Sharp peak (sigma=10, mu=0.03) vs Neutral (mu=0.03), sweeping L
    print("=== ARM 1: Length L acts oppositely (mu=0.03, sigma=10) ===", flush=True)
    arm1_sharp, arm1_neut = [], []
    for idx, L in enumerate([16, 32, 64, 128, 256, 512]):
        cs = run_cell(L, 0.03, "sharp", 10.0, 27100 + idx)
        cn = run_cell(L, 0.03, "neutral", 0.0, 27200 + idx)
        arm1_sharp.append(cs); arm1_neut.append(cn)
        print(f"  L={L:3d} | sharp: f_master={cs['f_master']:.3f} cons={cs['conservation']:.3f} g_read={cs['g_read']:.3f} "
              f"| neutral: cons={cn['conservation']:.3f} g_read={cn['g_read']:.3f}", flush=True)

    # Arm 2: Purifying selection erases genealogy (L=256, mu=0.005, sweeping s)
    print("\n=== ARM 2: Purifying selection erases genealogy (L=256, mu=0.005) ===", flush=True)
    arm2 = []
    for idx, s in enumerate([0.0, 0.005, 0.02, 0.05, 0.15, 0.40]):
        c = run_cell(256, 0.005, "mult", s, 27300 + idx)
        arm2.append(c)
        print(f"  s={s:5.3f} | cons={c['conservation']:.3f} f_master={c['f_master']:.3f} "
              f"g_read={c['g_read']:.3f} mean_coal={c['mean_coal']:.1f}", flush=True)

    # Arm 3: Four-quadrant phase map (L=128)
    print("\n=== ARM 3: Four-quadrant phase map (L=128) ===", flush=True)
    arm3 = []
    k = 0
    for s in [0.0, 0.05, 0.30]:
        for mu in [0.0005, 0.002, 0.008, 0.03, 0.10]:
            c = run_cell(128, mu, "mult" if s > 0 else "neutral", s, 27400 + k)
            k += 1
            arm3.append(c)
            print(f"  s={s:4.2f} mu={mu:6.4f} | cons={c['conservation']:.3f} g_read={c['g_read']:.3f}", flush=True)

    # Score verdicts TF1, TF2, TF3
    s16, s256, s512 = arm1_sharp[0], arm1_sharp[4], arm1_sharp[5]
    n_g = [c["g_read"] for c in arm1_neut]
    tf1 = (
        (s16["f_master"] >= 0.40)
        and (s256["f_master"] <= 0.02)
        and (s512["f_master"] <= 0.02)
        and (n_g[0] <= 0.65)
        and (n_g[-1] >= 0.90)
        and all(n_g[i] <= n_g[i + 1] + 0.01 for i in range(len(n_g) - 1))
    )

    c_neut, c_strong = arm2[0], arm2[-1]
    tf2 = (
        (c_neut["conservation"] <= 0.20)
        and (c_neut["g_read"] >= 0.85)
        and (c_strong["conservation"] >= 0.90)
        and ((c_neut["g_read"] - c_strong["g_read"]) >= 0.25)
    )

    q1 = any(c["conservation"] >= 0.70 and c["g_read"] >= 0.75 for c in arm3)
    q2 = any(c["conservation"] >= 0.70 and c["g_read"] <= 0.55 for c in arm3)
    q3 = any(c["conservation"] <= 0.30 and c["g_read"] >= 0.75 for c in arm3)
    q4 = any(c["conservation"] <= 0.30 and c["g_read"] <= 0.55 for c in arm3)
    tf3 = q1 and q2 and q3 and q4

    verdicts = dict(
        TF1_length_opposite=tf1,
        TF2_selection_erases_genealogy=tf2,
        TF2_drop=float(c_neut["g_read"] - c_strong["g_read"]),
        TF3_four_quadrants=tf3,
        TF3_quadrants=dict(Q1_maint_read=q1, Q2_maint_unread=q2, Q3_lost_read=q3, Q4_lost_unread=q4),
        overall="TWO FACES SEPARATED" if (tf1 and tf2 and tf3) else "NOT AS REGISTERED",
    )
    print(f"\nVERDICTS: {verdicts} ({time.time()-t0:.1f}s)", flush=True)
    json.dump(dict(arm1_sharp=arm1_sharp, arm1_neut=arm1_neut, arm2=arm2, arm3=arm3, verdicts=verdicts),
              open(f"{HERE}/two_faces_results.json", "w"), indent=1)


if __name__ == "__main__":
    main()
