# PREREG27 — The Two Faces of Heredity: Type Maintenance (Eigen) vs. Genealogy Readability (Kesten–Stigum)

Written and frozen before running (2026-11-21).

## Question closed

Paper II §5.4 and §7.2 item (5) identify a structural duality between the **forward face** of heredity
(maintaining a type against mutation, governed by Eigen's error threshold — a *product* over sites,
$\sigma (1-\mu)^L > 1$, so genome length $L$ hurts maintenance) and the **backward face** (keeping
genealogy readable, governed by Kesten–Stigum / quartet signal — a *sum* over sites, so length $L$ helps
readability, while purifying selection *erases* genealogy by pulling lineages back to the master sequence).
Paper II explicitly leaves this as an untested structural identification pending a Wright–Fisher run across
landscapes.

## Model (fixed before running)

Exact discrete-generation Wright–Fisher population of constant size `N = 128` haploid genomes of length `L`
over a 4-letter alphabet `{0, 1, 2, 3}`, with independent per-site Jukes–Cantor mutation probability `mu` per
generation (uniform over the 3 other letters), tracked with the **exact parent-child genealogy** for
`G = 600` generations (burn-in to stationarity + coalescent depth).

Two landscapes around a fixed master sequence $x^* = 0^L$:
1. **Sharp-peak (Eigen) landscape:** Fitness $W(x) = \sigma$ if $x = x^*$ (zero Hamming distance), else $W(x) = 1$,
   with master advantage $\sigma = 10.0$. Exact Eigen error threshold: $\mu_{\mathrm{Eigen}}(L) = 1 - \sigma^{-1/L}
   \approx (\ln 10) / L$.
2. **Multiplicative purifying landscape:** $W(x) = \exp(-s \cdot d_H(x, x^*))$, sweeping per-site selection
   coefficient $s \in \{0.0, 0.005, 0.02, 0.05, 0.15, 0.40\}$ (`s = 0` is exact neutrality).

## Observables (measured on the exact same final population, averaged over `R = 25` independent replicates)

- **Forward face — Type maintenance (`M_type`):**
  - On the sharp-peak landscape: exact master-sequence frequency $f_0 = \mathrm{Pr}(x = x^*)$ (and near-peak
    fraction $f_{\le 10\%} = \mathrm{Pr}(d_H(x, x^*) \le 0.1 L)$).
  - On the multiplicative landscape: mean site-wise conservation $1 - \mathbb{E}[d_H(x, x^*)] / (0.75 L) \in [0, 1]$
    (`1.0` = perfect master sequence; `0.0` = random equilibrium).
- **Backward face — Genealogy readability (`G_read`):**
  - From the true recorded Wright–Fisher coalescent tree of the `N = 128` extant individuals, sample up to
    `200` nontrivial quartets `(A, B | C, D)` whose internal branch length $\tau \ge 2$ generations and whose
    tip depth $t$ spans the coalescent tree.
  - Score exact four-point quartet recovery on Hamming distances between the extant genomes (`d_H(A,B)+d_H(C,D) < min(...)`,
    ties counted as `1/3` chance).

## Registered Experiments & Verdicts

1. **Arm 1 — Opposite action of genome length $L$ (Sharp-peak landscape at fixed $\mu = 0.03$, sweeping $L \in \{16, 32, 64, 128, 256, 512\}$):**
   At $\mu = 0.03$ and $\sigma = 10$, the Eigen threshold sits at $L^* = \ln(10) / 0.03 \approx 76.7$ sites.
   - **TF1:** As $L$ increases from `16` to `512`, (a) sharp-peak master-sequence maintenance $f_0$ drops from
     `>= 0.40` (at $L = 16$) to `<= 0.02` (at $L = 256, 512$), while (b) neutral (`s = 0`) genealogy recovery
     `G_read` increases monotonically from `<= 0.65` (at $L = 16$) to `>= 0.90` (at $L = 512$).

2. **Arm 2 — Purifying selection erases genealogy (Multiplicative landscape at fixed $L = 256, \mu = 0.005$, sweeping $s \in \{0.0, 0.005, 0.02, 0.05, 0.15, 0.40\}$):**
   - **TF2:** At $s = 0$ (neutral), conservation is low (`<= 0.20`) and genealogy recovery is high (`>= 0.85`).
     As $s$ rises to `0.40`, conservation rises to `>= 0.90` while genealogy recovery drops by at least `0.25`
     (demonstrating the intermediate "maintained type, unreadable genealogy" regime!).

3. **Arm 3 — Four-quadrant phase map (`L = 128`, sweeping $\mu \in \{0.0005, 0.002, 0.008, 0.03, 0.10\}$ and $s \in \{0.0, 0.05, 0.30\}$):**
   - **TF3:** All four quadrants of `(conservation, G_read)` are cleanly realized with margins:
     - Q1 (maintained `>= 0.70`, readable `>= 0.75`)
     - Q2 (maintained `>= 0.70`, unreadable `<= 0.55`) — the purifying-selection erasure regime
     - Q3 (lost `<= 0.30`, readable `>= 0.75`) — neutral / quasispecies regime
     - Q4 (lost `<= 0.30`, unreadable `<= 0.55`) — high-mutation erasure regime

Overall verdict: **TWO FACES SEPARATED** if TF1, TF2, and TF3 all pass.
