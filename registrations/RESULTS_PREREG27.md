# RESULTS — PREREG27, The Two Faces of Heredity in Wright–Fisher Populations (21 November 2026)

Registration and script (`two_faces.py`) frozen in `run.log` before running (`N = 128`, `G = 600` generations,
`R = 25` independent replicates per cell, exact parent-child coalescent genealogy).

## Verdict of record (scored strictly by registered rules)

**NOT AS REGISTERED (all three arms missed one numerical margin; the phase transition and two-edged selection
mechanism appeared cleanly and are reported as readings below).**

| Verdict | Outcome | Reason |
|---|---|---|
| **TF1** Opposite action of length $L$ ($\mu=0.03, \sigma=10$) | **FAIL** (neutral endpoints missed by 0.03) | Sharp-peak $f_0$ fell cleanly (`0.566 -> 0.318 -> 0.000` across Eigen's threshold $L^*\approx 77$, passing all sharp-peak clauses); neutral `G_read` rose monotonically (`0.688 -> 0.772 -> 0.794 -> 0.812 -> 0.854 -> 0.874`), missing the registered `<= 0.65` at $L=16$ (`0.688`) and `>= 0.90` at $L=512$ (`0.874`). |
| **TF2** Purifying selection erases genealogy ($L=256, \mu=0.005$) | **FAIL** (drop `-0.077` vs `-0.25`) | Conservation rose `0.018 -> 0.919` (`>= 0.90`), while `G_read` fell only `0.987 -> 0.911` because background selection compressed `mean_coal` 12-fold (`125.4 -> 10.8` generations), leaving enough mutations on shallow branches at $L\mu = 1.28$/gen. |
| **TF3** All four quadrants realized ($L=128$) | **FAIL** (Q4 missed by 0.01) | Q1 (`0.884 / 0.863`), Q2 (`0.997 / 0.342` and `0.989 / 0.375`), Q3 (`0.010 / 0.961`) all passed cleanly; Q4's lowest neutral cell at $\mu=0.10$ had `cons = 0.003, G_read = 0.560` (threshold `<= 0.55`). |

## Readings (the mechanism revealed by the run)

1. **Sharp-peak Eigen transition flips both faces simultaneously on the exact same population (Arm 1, $\mu = 0.03, \sigma = 10$, $L^* \approx 76.7$):**

   | Length $L$ | Sharp $f_{\mathrm{master}}$ | Sharp conservation | Sharp `G_read` | Neutral `G_read` |
   |---:|---:|---:|---:|---:|
   | 16 | **0.566** | **0.952** | **0.335** (chance) | 0.688 |
   | 32 | **0.318** | **0.949** | **0.334** (chance) | 0.772 |
   | 64 | **0.000** | **0.008** | **0.771** | 0.794 |
   | 128 | 0.000 | 0.005 | **0.830** | 0.812 |
   | 256 | 0.000 | 0.002 | **0.849** | 0.854 |
   | 512 | 0.000 | 0.004 | **0.889** | 0.874 |

   Below Eigen's error threshold ($L \le 32$), the type is maintained (`0.95`) and genealogy is completely erased
   to pure chance (`0.334` = $1/3$). Crossing the error threshold ($L = 32 \to 64$) collapses type maintenance
   to zero (`0.000`) and simultaneously switches genealogy readability ON (`0.334 -> 0.771`, rising to `0.889`
   at $L=512$).

2. **Purifying selection acts on *both* edges of Paper I's window via coalescent compression (Arms 2–3):**
   - **Background selection always erases deep time:** in Arm 2 ($L=256, \mu=0.005$), raising $s$ from `0` to
     `0.40` compresses the mean coalescent time **11.6-fold** (`125.4 -> 10.8` generations) — ancestry deeper
     than ~11 generations no longer exists in the extant tree.
   - **At low mutation rate ($\mu \le 0.002$, Arm 3, $L=128$):** purifying selection pushes the extant genealogy
     off the **lower (unwritten) edge** of the window, cleanly creating Quadrant 2 (**type maintained at
     `0.989–0.997`, genealogy unreadable at `0.342–0.375`**, against neutral `0.895–0.946`).
   - **At high mutation rate ($\mu = 0.10$, Arm 3, $L=128$):** neutrality sits near the **upper (saturation)
     edge** (`G_read = 0.560` over `~125` generations). Purifying selection ($s = 0.30$) compresses the
     coalescent depth ~10-fold, pulling the surviving shallow genealogy *back inside the window* (`G_read`
     jumps from `0.560` to **`0.996`**!), while sacrificing deep coalescent history.

   This refines Paper II §5.4: purifying selection does not uniformly destroy quartet readability at every
   mutation rate; rather, by compressing coalescent time, it **always** shortens genealogical reach in real
   generations, destroying readability below the unwritten edge (low $\mu$) and rescuing shallow readability
   above the saturation edge (high $\mu$).
