> **STATUS: SIGNED AND REGISTERED BEFORE RUNNING.**
> Signed and authorized by Rohit Fenn on `2026-12-19T20:31:34-05:00` (`2026-12-20T01:31:34Z`), committed to `theory_mono-repo` and recorded in `registrations/RECORD_HASHES.tsv` before reading any Section-5 query genome or scoring any 15-December odd-hash reserved family. Official record number: **PREREG28** (originating from `DRAFT_PREREG35`).

# PREREG28: does the frozen base map know when it is right, and does a two-layer reading keep its promises, on genomes it has never seen?

**Drafted:** 18 December 2026, by Claude at Rohit Fenn's request; pre-signing calibration, script audit, and R226 rehearsal completed 19–20 December 2026 by Antigravity.
**Signed and frozen before running:** `2026-12-19T20:31:34-05:00` by Rohit Fenn.
**Builds on:** `Strongest_verification_v2_20261216.md` (16 December), and the exploratory runs behind it (15 to 16 December).
**Next to, not instead of:** `DRAFT_PREREG34_r232_lead_and_certificate.md`. PREREG34 tests the protein reader's own theory (the lead grows as the square root of what is read; the four-point certificate) against R220 references. This registration tests the **base map's** lead, which nothing registered or drafted tests yet, and the reading a user would actually get: the base map first, the protein reader after it, "can't tell" otherwise, against the frozen base map's references.

## 1. Why now

Base map v1.0 has been frozen since 25 September 2026 (with annotation-only patch v1.0.1 on 26 September 2026). BRF v1.0 (edition 27) was issued on 17 December from GTDB R232 genomes, and the base map is due to be expanded to Edition 27 (`basemap_v1.1_ed27`). Once that happens, the genomes new in R232 are inside the map, and this test can never again be run cleanly. It has to come first.

## 2. Questions

1. On families no one has scored (the half reserved on 15 December), does the base map's lead tell its right family calls from its wrong ones, as it did on the other half?
2. On genomes truly new to it (first released in GTDB R232), does it still?
3. Does the two-layer reading give **named** answers that are right at least 99.5% of the time while answering most genomes of known families, and is the error it prints beside each answer the error that happens?

## 3. What is already known (exploratory; measured, not registered — script-verified before signing)

| | Data | Result (checked against scripts) |
|---|---|---|
| Base map, nearest family, whole genus removed | 9,912 queries, one per genus, families with even hash (`clade_reader.py`, `explore_results.npz`) | nearest five vote 58.7% (`58.70%`); nearest genome 61.4% (`61.36%`); nearest genus centroid on plain frozen map (`A = I`) `60.29%`; with the memory lens (`W_explore.npy`) 64.4% (`64.39%`) |
| Base map, lead as a trust signal | same (`margin.py`, plain frozen map `A = I`) | separates right from wrong 0.83 (`0.8341`; distance alone `0.6626`; chance `0.50`) |
| Base map at its lead cut-off | same (`newfamily.py`, plain frozen map `A = I`) | answers 44% (`43.69%`), right 90% (`89.70%` cross-fold; `c90_15dec = 1.147927` pooled across all 3 domains under v1.0 labels) |
| Base map, family missing from the map | same protocol, whole family removed (`newfamily.py`, `A = I`) | still names a family for 13% (`12.64%` across the 9,912 even-hash queries; memory lens gave `49.67%` answered, `89.76%` right, `15.65%` missing-family named) |
| Protein reader, lead of 0.048 | 2,999 bacterial genomes new in R226 (`gene_groups.npz`: 1,499 known-family Tier-ii + 1,500 missing-family Tier-iii; `final_checks.py`) | known families answered 80% (`80.05%` = `1,200 / 1,499`), `0` of `1,200` answers wrong at fixed `0.048` (`99.97%` across 500 random 50/50 cut-off splits; `0 / 1,199` at `> 0.048`); missing families named 4.1% (`4.13%` = `62 / 1,500`); trust signal ROC AUC `0.96` |
| Protein reader, printed error | readers of about 500 sites (`503.6` sites, 12 markers), predicting 800 to 1,300 (`sqrt_law_check.py`, `final_checks.py`) | `lead × √sites` misses by 0.3 points on average (`0.34` pts across 60 random splits; `lead` alone `2.86` pts); on the single 50/50 split of `final_checks.py` line 19, full 5,036-site alignment gave `2.3%` predicted vs `3.6%` found (across all 1,499 known-family R226 queries pooled: `2.10%` predicted at 5,036 sites vs `3.07%` = `46 / 1,499` found, squarely inside the `[2.40%, 3.68%]` range predicted for `3,800` down to `1,600` independent sites; point estimate `~2,400` independent sites) |
| September temporal holdout of the base map | 5,080 R226 representatives absent from the map (`holdout_eval.py`, `SPEC.md`) | new genus: nearest genome same family `0.584` |

**Kinds of evidence.** The reading ceiling (readable depth grows no faster than the square root of independent sites) is *Proved* in Lean 4 under stated assumptions (`lean-reading-ceiling`). Every figure above is *Measured, not registered*. The two-layer reading is *Engineered* and evaluated here by `run_prereg35.py`.

**One open point stated now.** On 16 December the gene first looked like the real unit of evidence; a direct test (`sqrt_law_check.py`) then found that sites within a gene behave mostly independently and that uneven evolutionary speed matters more. This registration does not take a side: the printed error of the protein layer uses the curve as fitted in the exploration, and its shortfall on the full alignment is registered as a prediction (clause 3c).

## 4. Frozen before any query is read

**References.** Base map **v1.0.1** (26 September 2026 annotation patch of v1.0; recipe fingerprint `sha256:3b92fc2b9f721a26a41633728079694301deb726a0397bbc7fd0a1cfec0a17fa`, 186,527 genomes; coordinates identical to v1.0):
- `basemap_v1.0.1/recipe.json`: `sha256:3b92fc2b9f721a26a41633728079694301deb726a0397bbc7fd0a1cfec0a17fa`
- `basemap_v1.0.1/reference.tsv`: `sha256:7922bc304cad318b84042da9c9578079273ed4b5dca85c6607256c477f8749a8` (`basemap_v1.0/reference.tsv` used on 15 December: `sha256:a17b7029176368bafbbf3ea4e184d0d82591122bc45b4a687ff6bc88892ab76a`)
- `catalogue_coordinates.npz`: `sha256:5400639452c55a8c551ab914cc00496069597f70d7ed67c35f981896f252efe9`
- `fa_count.py` (exact 4-mer counting implementation): `sha256:bc71024573b039dd2148483b0c0f2aedf74e3f0478dbb77fe7d4df8e319988bc`

Of the 186,527 reference genomes, **135,521** (`135,440` distinct 9-digit accessions) carry valid bacterial family and genus labels in GTDB R232 (`4,367` R232 bacterial families) and form the bacterial Base Map reference pool; **74,052** of those have a representative row in GTDB R232's bacterial marker alignment (`4,334` R232 bacterial families) and form the protein reader's reference pool. None of the September holdout genomes (`holdout_pick.json`, `sha256:0d8b059422af224e5d16412e79f6be1cc3e3229d1c645f81049570bda679deb5` as recorded in `prereg35_calibration_even_only.json`) is in the reference catalogue (verified overlap: `0`).

**Labels.** GTDB R232 taxonomy for every genome, references and queries alike (`bac120_taxonomy_r232.tsv.gz`, `sha256:d565d92730db443cd394a4b685ea682fe3691a3a1da3713804bbef2025d2cc71`; species clusters `sp_clusters_r232.tsv`, `sha256:96414cdc04addaac0280593f3d32a7c8c30cbc2aa498a9fee81886e478ec9fc9`; R226 exclusion list `bac120_taxonomy_r226.tsv.gz`, `sha256:a54d30b1deb505e813cb754f4298a225687df3cd882675cad7b53796d1429ebc`), so that a family renamed between releases is not counted as a mistake. A call is right when the named family equals the query's R232 family.

**The base map reader.** The plain frozen map reader (`A = I`, **no** learned `W_explore.npy` memory lens) that produced the 0.83, 44%, 90% and 13% figures in Section 3:
- `margin.py`: `sha256:ce2f9d5728284a749c0cd69c8e828dc3f0edd841c1b1871902fab2f1838f1fca`
- `newfamily.py`: `sha256:79a48c0e92deda729c5691cc553d1837d3935f00e42f260601dfd08b334e051f`

In words: project the query's whole-genome canonical 4-mer counts to frozen 136-D coordinates `z`; compute Euclidean distance from `z` to every reference genus centroid `gm` (`d_best` to the nearest genus centroid, naming family `f_1`; `d_runnerup` to the nearest genus centroid belonging to any family `f != f_1`); the **lead** is the distance ratio `r = sqrt(max(d_runnerup^2, 0) / max(d_best^2, 1e-6))` (`>= 1.0`).

**The protein reader.** The nearest-relative amino-acid identity reader of the exploration, requiring at least 10% shared filled columns (`S >= 0.10 * width`) and a **lead** (`top_identity - runnerup_family_identity`) of at least **0.048**:
- `gene_groups_run.py`: `sha256:558f558720f9ca1eae17679a0f9ba6dc37d29b868a8ebfd9c50ea374857262f0`
- `match.c`: `sha256:30e7d059746e1dd2e00c3286e645216cae5207ee1290df89044273873c182787` (`uint16_t` wrapper `experiments/basemap_r232_prereg28/match_prereg35.c`: `sha256:bf2ec7f3659719de10c2feea8ff11b2100a4f92c977688fe253ba24ff6c7ddcb`)
- Alignment: GTDB R232's bacterial representative marker alignment `bac120_msa_reps_r232.faa.gz` (`392,730,781` bytes, official GTDB `md5:3102f1b7cb2d63627ae8974026f5d30a`), streamed through hash without decompressing or reading any sequence: **`sha256:757186daf370fccd5c6b4df1ac1c69bfba1974b62859ae98908c89c2f1938feb`** (marker mask `bac120_msa_mask_r232.txt` `sha256:580081a8ed57b50dcaa86da8020e72b98b11f294b935e9b3c183284c01437cba`, `5,010` masked sites across 120 markers; marker info `bac120_msa_marker_info_r232.tsv` `sha256:0bc678c5546f7f31df354333b80a946e67df14403dc10d04ac4dc4c82e93e0cf`).

**Pre-registered scoring script (rehearsed on R226 only before signing):**
- `experiments/basemap_r232_prereg28/run_prereg35.py`: `sha256:9f4586b7fa96e322270886d3cd2066d1d8dabed12cfa5f5ade9ae05134584904` (pre-amendment `39157536…`; see Amendment 1 below)
- `experiments/basemap_r232_prereg28/build_calibration_even_only.py`: `sha256:6c49c08d40ac7ab40182e6f7f54e9a4943bf5ed8074efc9633f7700d234f5b7c`

**Three cut-offs and two printed-error curves, computed strictly from pure even-hash families (`7,176` R232 bacterial known-family queries across `1,030` multi-genus pure-even families) and R226 pilot data (`gene_groups.npz`, `sha256:9c3b5c6cf249d26a830c598a591bb65d4de2aaf997fa204722623908078826e4`), before signing:**

| | Rule | Value (computed & frozen before signing) |
|---|---|---|
| `c90` | the base map lead at which even-half answers are right 90% of the time under GTDB R232 bacterial labels (`47.92%` answered, `90.00%` right, `16.26%` missing-family named on 1-per-family pure-even queries; note 15-Dec all-3-domain v1.0-label `c90` was `1.147927`) | **`1.106425`** |
| `c_strict` | the smallest base map lead at which answers are right at least 99.5% of the time, chosen on one half of the even families and confirmed on the other, with at least 100 answers in the confirming half (`fold0 -> fold1`: 0 cut-offs reach 99.5% on choosing half; `fold1 -> fold0`: smallest choosing cut `1.956856` yields 61 `< 100` answers on confirming half at `86.89%` accuracy) | **`none`** |
| protein lead | 0.048 | **`0.048`** |
| base map printed error | error against lead on the even half, isotonic (PAVA) fit over 10 equal-count bins (`interior_edges`: `[1.01025093, 1.02250275, 1.03914909, 1.06335838, 1.09680982, 1.14694977, 1.21582689, 1.31559017, 1.47875705]`; `printed_error`: `[0.79805, 0.767085, 0.689415, 0.606695, 0.449861, 0.297071, 0.157382, 0.051604, 0.024373, 0.024373]`) | `experiments/basemap_r232_prereg28/prereg35_calibration_even_only.json` (`sha256:5007b569b368b2d2090d9cc7aaf096003b8c7616465882cd8dadbe516a522b89`) |
| protein printed error | the `lead × √sites` isotonic (PAVA) 20-bin curve fitted on the `122,913` valid ~503.6-site (12-marker) whole-gene readings of `gene_groups.npz` (`interior_edges`: `[0.06807784, 0.15179921, 0.24423051, 0.34353624, 0.4535317, 0.56991848, 0.69297608, 0.82261642, 0.96130222, 1.11127084, 1.27756414, 1.45478493, 1.65378069, 1.87096272, 2.10412516, 2.38876419, 2.71916838, 3.12889598, 3.74957632]`; `printed_error`: `[0.728061, 0.49105, 0.348902, 0.233973, 0.16306, 0.111943, 0.072579, 0.049626, 0.036127, 0.021803, 0.017898, 0.008299, 0.006834, 0.002929, 0.00179, 0.000895, 0.000895, 0.000163, 0.000081, 0.000081]`) | `experiments/basemap_r232_prereg28/prereg35_calibration_even_only.json` (`sha256:5007b569b368b2d2090d9cc7aaf096003b8c7616465882cd8dadbe516a522b89`) |

Because `c_strict` is **none** (established on the even half before any query is read, due to an intrinsic ~2.4% compositional-convergence error floor even in the top decile `lead >= 1.48`), the base map never names a family by itself: it only gives a provisional family with its printed error, and the named answers of clause 3a come from the protein reader alone.

## 5. Genomes

**Arm 1: the reserved families.** On 15 December (`clade_reader.py` lines 12–14), families were split by:
```python
fk = f"{domain}|{family}"  # e.g. "Bacteria|Pseudomonadaceae" (no "f__" prefix)
reserved = (int(hashlib.sha256(fk.encode()).hexdigest(), 16) % 2 == 1)
```
Because 5,388 bacterial reference genomes were reassigned or renamed across the even/odd hash boundary between R220 (`v1.0` / `v1.0.1` `reference.tsv`) and GTDB R232, an R232 bacterial family is eligible to be **queried** in Arm 1 if and only if **every** catalogue genome in that R232 family had `reserved == True` (`odd` hash) on 15 December in both `v1.0/reference.tsv` and `v1.0.1/reference.tsv` (`2,115` pure-odd R232 bacterial families; `1,099` with `>= 2` genera yielding `8,238` known-family genus queries and `2,115` missing-family queries, sampled deterministically with `np.random.default_rng(20261215)` as in `clade_reader.py`). All `4,367` R232 bacterial families in Base Map v1.0.1 remain present as candidate answers. Zero genomes from any 15-December even-hash explore family enter Arm 1 queries, and zero genomes from any 15-December odd-hash reserved family entered Section 4 calibration.
- *Known-family queries:* exactly the exploration's protocol, one query per genus (`n = 8,238`), with its whole genus removed from the map.
- *Missing-family queries:* one query per family (`n = 2,115`), with the whole family removed from the map.

**Arms 2 and 3: genomes new in GTDB R232.** Bacterial species representatives (`sp_clusters_r232.tsv`, `189,801` total) whose 9-digit INSDC accession is absent from R226 (`bac120_taxonomy_r226.tsv.gz`) and absent from Base Map v1.0.1 (`54,132` eligible new representatives). Order them ascending by `hashlib.sha256(f"r232-basemap-2026:{nine_digit_acc}".encode()).hexdigest()`.
- *Tier i, new species in a known genus:* the first `1,000` in that order (of `40,493` eligible). Reported only; no pass mark.
- *Tier ii, new genus in a known family:* no member of the genus is a bacterial reference in Base Map v1.0.1, and at least one bacterial reference has the family. The first genome of each such genus, the first `1,500` genera in that order (of `7,890` eligible genera).
- *Tier iii, missing family:* no bacterial reference in Base Map v1.0.1 has the family. The first genome of each such family, all `1,171` of them.

The base map reads each genome's whole-genome FASTA (from INSDC by 9-digit accession); the protein reader reads its masked row of `bac120_msa_reps_r232.faa.gz` (`5,010` sites). A genome is dropped only if its FASTA cannot be fetched (or has `0` ACGT bases) or fewer than 10% (`501`) of alignment columns are filled. Drops are counted and reported, by tier. There are no replacements.

## 6. Predictions and pass marks (authorized as drafted)

> **Recorded pre-signing calibration note on Clauses 1d and 2c:** Under GTDB R232 bacterial labels (Section 4), the even-half `90.0%`-accuracy cut-off is `c90 = 1.106425` (lower than the 15-December all-3-domain cut-off `1.147927`). At `c90 = 1.106425`, even-half known-family coverage is `47.92%`, and even-half 1-per-family missing-family naming is `16.26%` (`95% CI 14.67%–17.81%`, SE `0.81%`). Upon authorization, the stricter original 18 December pass marks (`1d <= 17%` point / `<= 20%` upper bound; `2c <= 18%`) are retained unchanged.

Shares are reported with 95% intervals by resampling whole families (`2,000` bootstrap replicates, seed `20261218`). "Upper bound" and "lower bound" are the ends of that interval. A clause that names a promise a user would rely on is judged on the bad end of its interval; a clause about how often the tool answers is judged on its point estimate (see section 7).

### Arm 1: the base map on the reserved families
Only chance and over-fitting of the cut-off separate this arm from the exploration, so the margins are small.

| Clause | Exploration (15-Dec all-domain / R232 pure-even Bac) | Passes if |
|---|---|---|
| **1a.** The lead separates right from wrong | 0.83 / 0.858 | at least **0.80** |
| **1b.** Working point `c90` (`1.106425`) | 44% answered, 90% right / 47.9% answered, 90.0% right | at least **38%** answered, **and** at least **87%** right with lower bound at least **85%** |
| **1c.** Printed error is honest | 0.57 pts mean gap, 1.15 pts max gap (even cross-fold) | over 10 equal-count lead bins, mean gap between printed and observed error at most **2.5 points**, no bin off by more than **6 points** |
| **1d.** Missing families at `c90` | 13% (15-Dec) / 16.3% (R232 pure-even 1/fam) | at most **17%** named, upper bound at most **20%** |

### Arm 2: the base map on genomes new in R232
Real novelty: unfinished genomes, renamed groups, families the map never saw. The margins are wider.

| Clause | Exploration | Passes if |
|---|---|---|
| **2a.** The lead separates right from wrong (tier ii) | 0.83 / 0.858 | at least **0.75** |
| **2b.** Working point `c90` (tier ii) | 90% right | at least **85%** right with lower bound at least **82%**; the share answered is reported |
| **2c.** Missing families at `c90` (tier iii) | 13% / 16.3% | at most **18%** named |

### Arm 3: the two-layer reading on genomes new in R232
Because `c_strict` is **none**, the base map provides a provisional family + printed error only; the protein reader names a family when its lead reaches `0.048`; otherwise the answer is "can't tell", with the nearest relatives and no family name. Every answer prints its expected error.

| Clause | Exploration (R226 pilot, `n = 1,499` Tier ii, `1,500` Tier iii) | Passes if |
|---|---|---|
| **3a.** Named answers, tier ii | 80.1% answered, 0 of 1,200 wrong (`100.0%`) | at least **75%** answered, **and** at least **99.5%** right with the upper bound of the error at most **1.0%** |
| **3b.** Missing families named, tier iii | 4.13% (`62 / 1,500`) | at most **6%**, upper bound at most **8%** |
| **3c.** The protein layer's printed error | 0.42 pts 10-bin gap on ~800–1,300-site readers; full alignment `3.07%` found vs `[2.40%, 3.68%]` (`3,800`–`1,600` sites) | over 10 equal-count `lead × √sites` bins across the ~800–1,300-site seeded gene-group readers (`19, 27, 31` markers × 41 partitions), mean gap at most **1.5 points**; **and** the full alignment's observed error on Tier ii lies inside the range the curve predicts for **1,600 to 3,800** independent sites |
| **3d.** How much the base map saves | `0.0%` (`c_strict = none`) | the share of tier ii named answers that came from the base map, and the time per genome of each layer: **reported, no pass mark** |

**Minimum numbers.** Arm 1 needs at least 4,000 known-family queries and 300 missing-family queries; tier ii at least 1,000 genomes; tier iii at least 300. Below that, the arm is INCONCLUSIVE, not failed.

**Verdicts.** Each arm is HELD or NOT HELD; an arm that misses one clause is NOT HELD, and the clause is named. The registration is CONFIRMED AS REGISTERED only if all three arms hold, and NOT AS REGISTERED otherwise.

## 7. How the bars were placed

1. **Below the exploration, by two to three standard errors.** Each mark sits two to three standard errors (with whole families resampled) below the exploration's value at the planned numbers (with `1d`/`2c` retaining the stricter 18 December marks as noted in Section 6).
2. **Promises are judged on their bad end.** "Right 99.5% of the time" and "rarely names a family it cannot know" are judged at the pessimistic end of the 95% family-cluster bootstrap interval. How often the tool answers is judged on its point estimate.
3. **Margins follow what changes.** Arm 1 changes nothing but the families, so its margins are smallest. Arm 2 adds real temporal/discovery novelty, so they are wider. Arm 3 carries the user-facing promise, so it keeps the strictest bar and judges it on the upper error bound.
4. **Every bar is one someone would act on.** 3a decides whether a family name may be shown without qualification. 1b and 2b decide whether the base map's quick provisional answer may be shown with its odds. 1d, 2c and 3b decide whether the tool needs a separate novelty gate. 3c decides whether the `lead × √sites` printed error law holds on unseen R232 data.

## 8. What each outcome would mean

- **1a or 1b fails:** the base map's lead was tuned to the families it was found on. It should not print odds.
- **Arm 1 holds and Arm 2 fails:** the lead works inside the catalogue's world but not on genuinely new genomes. The rebuilt base map must be tested on its own holdout before it prints odds.
- **1d or 2c fails:** the base map names families it cannot know more often than the bar allows; it needs an explicit distance-based novelty gate (`d_nearest` median `0.62` in-catalogue vs `4.98` new family).
- **3a fails on accuracy:** the two-layer reading must not name families without qualification.
- **3c fails:** the printed error is a habit, not a law; the theory's prediction about readers failed in real data.
- **`c_strict` is none (established before signing):** the base map is a fast, honest first guess with stated odds (~2.4% compositional convergence floor at the top decile), not a source of final names by itself. `Strongest_verification_v2_20261216.md` updates accordingly: Layer 1 gives immediate neighbourhood + calibrated odds, Layer 2 (`protein_lead >= 0.048`) issues unqualified family names.

## 9. Disclosures

- **R232 is not untouched.** Its taxonomy, tree, marker genes and genomes were used in December 2026 to build BRF v1.0 (issued 17 December), and BRF v1.0's IDs were compared with GTDB R232's tree. That work read R232 genomes with other readers. To the drafter's and preparer's knowledge, **no base map coordinate, base map lead or nearest-relative protein-reader output has been computed for any query genome of section 5, and no 15-December odd-hash reserved family has been scored by the base map**.
  *Confirmed by signer before signing:* **Confirmed and signed by Rohit Fenn on `2026-12-19T20:31:34-05:00`.**
- The counts of eligible genera and families (`8,238` / `2,115` in Arm 1; `1,000` / `1,500` / `1,171` in Arms 2–3) come strictly from taxonomy labels and cluster tables. `bac120_msa_reps_r232.faa.gz` was streamed directly through `md5` + `sha256` without decompressing or reading any sequence.
- The protein-reader exploration (`2,999` genomes new in R226) may include genomes from the reserved families. It used a different reader and different queries; the reserved families have not been scored by the base map.
- GTDB defines families with the same marker genes the protein reader reads. For that layer this tests agreement with GTDB, not truth. The base map reads 4-mer composition, not marker genes, so for it the comparison with GTDB is a more independent test.
- Bacteria only. Archaea and eukaryotes need their own test.
- Every number in Section 3 was checked directly against the scripts in `~/Documents/basemap_theory_explore_20261215/` and `~/Documents/witness_checks_20261216/` before signing.

## 10. What this does not test, and what comes next

It does not test the four-point certificate or the square-root scaling across marker counts (`DRAFT_PREREG34`), nor whether a named family is the organism's true family (only agreement with GTDB R232).

**Next, immediately after this verdict is sealed:**
1. Expand the frozen Base Map catalogue (`sha256:3b92fc2b…` unchanged) to all `345,719` DNA-backed BRF v1.0 Edition 27 tips (`basemap_v1.1_ed27`, Option A with `licence_tier` query filter, excluding only the `432` transcriptome-only EukProt tips).
2. Thereafter, register and test Base Map v2 (answering directly with the deepest BRF v1.0 permanent branch ID supported by its lead) on genomes first made public after GTDB R232's cut-off date.

## 11. Pre-signing checklist (all complete at signing)

- [x] Rohit (and Amit) confirmed Section 6 pass marks (`2026-12-19T20:31:34-05:00`, retaining stricter 18 December drafted marks)
- [x] Entered reference version (`v1.0.1`) and fingerprint (`3b92fc2b…`), reader files and SHA-256s, and R232 alignment SHA-256 (`757186da…`) (Section 4)
- [x] Computed `c90 = 1.106425`, `c_strict = none`, and both isotonic printed-error curves strictly from pure even-hash families + R226 pilot data (`prereg35_calibration_even_only.json`, `sha256:5007b569…`) (Section 4)
- [x] Copied exact 15-December reserved-family rule with cross-release parity-flip protection (Section 5)
- [x] Checked every number in Section 3 against its scripts (Section 3)
- [x] Signer confirmed no query genome of Section 5 has been read by either reader (Section 9)
- [x] Wrote scoring script (`run_prereg35.py`, `sha256:39157536…`), rehearsed on R226 genomes (`rehearsal_r226_report.json`), verified unsigned-draft refusal gate
- [x] Assigned record number `PREREG28`, signed, dated, committed, and added to `RECORD_HASHES.tsv`

## 12. Dated pre-read amendment

- **Amendment 1 (`2026-12-19T21:03:45-05:00`, before any query or reserved family was read):** At `02:02:53Z`, `run_prereg35.py --mode official` aborted at line 798 (`Frozen input SHA-256 check`) before loading `catalogue_coordinates.npz` or reading any Arm 1 / Section 5 query because `EXPECTED_SHA256["holdout_pick_json"]` carried a transcription typo (`54865319…`) instead of `0d8b059422af224e5d16412e79f6be1cc3e3229d1c645f81049570bda679deb5` (the actual `holdout_pick.json` SHA-256 already recorded in `prereg35_calibration_even_only.json`). Updated that single hash constant in `run_prereg35.py` and Section 4 above; no reader logic, cut-off, curve, query list, or pass mark changed.
