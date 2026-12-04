# RESULTS — PREREG26, 4-mer Atlas genealogical horizon, ancestor-aware collapse, and Archaea diagnostic (21 November 2026)

Registration and script (`horizon26.py`) frozen in `run.log` before reading test outputs. Data: frozen 136-D
whitened 4-mer base map (`catalogue_coordinates.npz`, 186,527 genomes, raw coordinates with **no** domain-specific
learned projection) joined to GTDB r220 `bac120_r220.tree` (77,330 matched genomes) and `ar53_r220.tree`
(5,867 matched genomes).

## Verdict of record (scored strictly by registered rules)

**NOT AS REGISTERED (A1 PASSED; A2 and A3 FAILED as registered; one self-audited estimator defect retired).**

| Verdict | Outcome | Summary |
|---|---|---|
| **A1** Pairwise 4-mer horizon vs. `0.20` neutral prediction (`bac`, $\tau \in [0.05, 0.20]$) | **PASS** (all 4 clauses) | Shallow ($t=0.079$) `0.872 >= 0.85`; Spearman $\rho = -0.929 \le -0.85$; crosses `0.75` at **`t = 0.105`** subst/site (`∈ [0.10, 0.35]`, `t_0.80 = 0.093`); deep ($t = 1.04$) `0.436 < 0.55`. |
| **A2** Ancestor-aware centroid extends horizon and collapses below `0.80` (`bac` splits) | **FAIL** (collapse clause) | `centroid_euc` beats `pairwise_4pt` in **10/10** depth bins (`t = 0.06` to `1.45`), but **never collapses below `0.80`** (`0.854–0.923` even at $t = 1.45$ subst/site!), so no `0.80` crossing exists on `bac120`. |
| **A3** Archaea monotonicity + centroid + Ledoit–Wolf gain | **FAIL** (monotonicity; `centroid_lw` retired) | Raw `centroid_euc` beats `pairwise_4pt` in 10/10 bins (`0.86–0.92`), but archaeal splits do not decay monotonically (`rho > -0.70`). **Self-audit retirement:** `centroid_lw` fit its pooled 136-D covariance on the full split before leaving out leaf $i$ ($n \le 120 < d = 136$), leaking labels (`acc = 0.999–1.000`); `A3_lw` is **retired and not claimed**. |

## Readings (kept separate from verdicts)

### 1. Pairwise 4-mer quartet horizon on raw frozen coordinates (closing BRF2026 Open Item 1)

On `bac120_r220.tree` (`n = 1,846` depth-balanced quartets with internal edge $\tau \in [0.05, 0.20]$, mean
$\tau \approx 0.075$ subst/site, raw 136-D Euclidean distance):

| Depth bin (subst/site) | $n$ | Mean $t$ | Mean $\tau$ | 4-point recovery |
|---|---:|---:|---:|---:|
| `[0.063, 0.093)` | 39 | 0.079 | 0.062 | **0.872** |
| `[0.093, 0.136)` | 214 | 0.118 | 0.069 | **0.701** |
| `[0.136, 0.200)` | 300 | 0.171 | 0.073 | **0.573** |
| `[0.200, 0.294)` | 300 | 0.245 | 0.081 | **0.593** |
| `[0.294, 0.431)` | 300 | 0.354 | 0.080 | **0.453** |
| `[0.431, 0.632)` | 300 | 0.516 | 0.087 | **0.470** |
| `[0.632, 0.928)` | 300 | 0.742 | 0.087 | **0.420** |
| `[0.928, 1.363)` | 78 | 1.041 | 0.081 | **0.436** |

The pairwise 4-mer horizon sits at **$t_{0.75} = 0.105$ subst/site** ($t_{0.80} = 0.093$; falling to `0.57` by
$t = 0.17$ and `0.45` by $t = 0.35$) — roughly half the idealized neutral `0.20` subst/site prediction (which
assumed `156` independent neutral 4-mer channels and $\delta = 0.10$, whereas real bacterial genomes have
effective rank `67.3` and mean edge $\tau = 0.075$ in this band). On Archaea (`n = 880` quartets), recovery
drops similarly (`0.649` at $t = 0.169$, `0.495` at $t = 0.244$, `0.450` at $t = 0.540$, `0.400` at $t = 1.10$).

### 2. Why the ancestor-aware clade centroid does not collapse on binary splits (Paper II §7.2 item 3)

Across `368` bacterial internal splits ($t = 0.06$ to $1.45$ subst/site, up to 60 leaves/side), leak-free LOO
Euclidean clade-centroid accuracy (`centroid_euc`) beats pairwise four-point in every single bin and stays at
**`0.854–0.923`** all the way to phylum-scale splits ($t = 1.45$); even subsampled to just 10 leaves per clade
(`centroid_matched`), it stays at `0.83–0.89` through $t = 1.08$ and only dips to `0.762` at $t = 1.45$. On
Archaea (`312` splits), `centroid_euc` likewise stays at **`0.860–0.920`** through $t = 1.55$ (`centroid_matched`
`0.855–0.898`). Thus on dense GTDB trees, composition's broadcast line ($\beta = 2\theta$) does not bind even
at deep binary clade splits when a clade-centroid reader averages over $\ge 10$ leaves — confirming that the
pairwise reader's `~0.11` subst/site collapse is a **reader** horizon, not an information-theoretic erasure of
all compositional clade signal.

### 3. Diagnosis of Archaea's PREREG09 / PREREG21 failure (closing BRF2026 Open Item 2)

On the **identical** raw 136-D frozen base map `z` (without Bacteria's domain-specific projection `P`):
- **Bacteria (`n = 77,330`):** total variance `53.40`, **effective rank `67.3`**, top-10 eigenvalues = **`25.4%`** of variance.
- **Archaea (`n = 5,867`):** total variance `57.28`, **effective rank `33.2`**, top-10 eigenvalues = **`44.5%`** of variance.

Archaea is **twice as anisotropic** as Bacteria in the global 136-D whitened 4-mer space (nearly half of all
archaeal variance lies in 10 dominant compositional modes, e.g. thermophilic/halophilic GC and purine-loading
axes), while its raw clade-centroid separability (`0.88–0.92`) actually *matches or exceeds* Bacteria. The
PREREG09 and PREREG21 archaeal failures were therefore a failure of the **family Gaussian kernel model** (which
projected isotropic/pooled assumptions onto an anisotropic domain), not a failure of the frozen 4-mer base map
to separate archaeal clades.
