# RESULTS: PREREG28_frozen_basemap_and_two_layer_reading

- **Signed registration:** `/work/prereg28/PREREG28_frozen_basemap_and_two_layer_reading.md` (`sha256:377c3595bc9636723e94a7c2e1bd94f2290f52133bf2259c69055924e1d36d55`)
- **Overall verdict:** **NOT AS REGISTERED**
  - **Arm 1 (Reserved 15-December families):** **HELD**
  - **Arm 2 (Base map on new GTDB R232 genomes):** **HELD**
  - **Arm 3 (Two-layer reading on new GTDB R232 genomes):** **NOT HELD** (failed: 3a, 3c)

## Arm 1 — Base map on reserved odd-hash bacterial families
- Queries scored: `8238` known-family (1 per genus, whole genus removed), `2115` missing-family (1 per family, whole family removed).
- **1a (Lead ROC AUC >= 0.80):** `0.8689` -> **PASS**
- **1b (Working point c90 = 1.106425):** answered `52.28%`, right `90.62%` (95% CI `88.35%–92.48%`) -> **PASS**
- **1c (Printed error over 10 equal-count bins):** mean gap `1.14` pts (<= 2.5), max bin gap `3.66` pts (<= 6.0) -> **PASS**
- **1d (Missing families named at c90):** `16.12%` (95% CI `14.66%–17.68%`) -> **PASS**

## Arm 2 — Base map on genomes new in GTDB R232
- Drops (no replacements): Tier i `14/1000`, Tier ii `31/1500`, Tier iii `74/1171`.
- Tier i (known genus, reported only, n=986): top-1 family right `91.68%`, at c90 answered `83.47%`, right `99.03%`.
- **2a (Lead ROC AUC >= 0.75, Tier ii):** `0.8490` -> **PASS**
- **2b (Working point c90, Tier ii):** answered `46.43%`, right `90.03%` (95% CI `87.24%–92.49%`) -> **PASS**
- **2c (Missing families named at c90 <= 18%, Tier iii):** `15.22%` (95% CI `13.22%–17.41%`) -> **PASS**

## Arm 3 — Two-layer reading on genomes new in GTDB R232
- `c_strict`: `None` (protein lead cut-off `0.048`).
- **3a (Named answers, Tier ii, n=1469):** answered `69.78%` (`1025` named, `0` wrong), right `100.0000%`, error 95% family-bootstrap upper bound `0.000%` (Clopper–Pearson aux `0.292%`) -> **FAIL**
- **3b (Missing families named, Tier iii, n=1097):** `4.47%` (`49` named, 95% CI `3.28%–5.74%`) -> **PASS**
- **3c (Protein printed error):** 10-bin mean gap on ~800–1,300-site readers `3.02` pts (<= 1.5); full-alignment observed error `2.52%` vs `[3,800, 1,600]`-site predicted band `[2.69%, 4.37%]` -> **FAIL**
- **3d (Base map savings, reported only):** `0.00%` of Tier ii named answers from Base map alone; Base map `0.2464s`/genome vs Protein `2.6577s`/genome (`0.0000s` saved/genome).
