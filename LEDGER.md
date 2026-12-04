# Master Epistemic Ledger — The Addressability Programme

**Release date:** 24 November 2026 · **Authors:** Rohit Fenn & Amit Fenn (Sentry Bio)  
**Automated audits:** `python3 build/check_ledger.py` · `python3 build/check_bands.py` · `python3 build/check_record.py`

This single top-level ledger fuses the **formal provenance** (Paper I, the Structured Note, and the Lean 4 kernel `sentry-bio/addressability-limit`), the **pre-registered empirical record** (`registrations/README.md`, `PREREG00–27`, 31 verdict rows), the **unregistered datum validation measurements** (`BASEMAP_v1.0_REPORT.md`), and the **BRF2026 datum specification** (`brf2026/BRF2026_spec_sheet.tex`, `bands.yaml`). Its purpose is to enforce the derivation-versus-demonstration firewall and resolve Duhem–Quine ambiguity explicitly: whenever an empirical test fails, this ledger traces whether the discrepancy hit a machine-checked theorem, a named external hypothesis, a defective measurement estimator, or a genuine physical residual.

> *"A firewall with no live, refutable instance on the far side is insulation, not rigor."*

---

## Five Evidentiary Kinds (Never Mixed)

Harmonized across `theory_mono-repo` (`CLAUDE.md`, `bands.yaml`) and conforming implementations:

| Kind | Formal/Empirical Tag | Where It Lives | Verification Standard |
|---|---|---|---|
| **Proved** | `[LEAN]` | `lean-modules/ActiveGeometry/`, kernel `sentry-bio/addressability-limit` | Machine-checked in Lean `4.34.0-rc1` against pinned Mathlib; zero `sorry`; `#print axioms` restricted strictly to `{propext, Classical.choice, Quot.sound}` |
| **Registered** | `HELD` / `PARTIAL` / `NOT_AS_REGISTERED` / `REPORTED` | `registrations/`, `experiments/` | Written, dated, and SHA-256 hashed (`RECORD_HASHES.tsv`) before data read; verdict scored strictly by registered rule; readings kept separate |
| **Measured, not registered** | `[MEASURED]` | Datum validation runs (Base Map v1.0 report) | Reproducible from scripts and hashed data, but with no prior registration; never conflated with **Registered** |
| **Stated** | `[HYP]` / `[CITED]` / `[OPEN]` | Papers, the Note, named Lean hypotheses | Argued or cited from classical literature (`[HYP]` has a `[LEAN]` reduction from an explicit typed hypothesis; `[OPEN]` is never used as a premise) |
| **Engineered** | `[ENG]` | Conforming implementation repository | Running code (`bstack`, `BAR`, `datum/`); its claims are its conformance tests against `bands.yaml` |

---

## Part I — Formal Bedrock Registry (`Proved` & `Stated`)

Every mathematical claim imported by Paper II or licensing a band of `BRF2026` traces to a row below.

| ID | Claim / Result | Kind | Bucket | Lean Module & Declarations (or Citation) | Axiom Audit | Downstream Consumers |
|---|---|---|---|---|---|---|
| `F01` | **Packing converse & min form** ($\beta \le c\,h_{\mathrm{pack}}$, finite-depth & asymptotic) | **Proved** | `[LEAN]` | `Packing.lean` (kernel) + `CoarseConverse.lean`: `card_le_packingCount`, `history_card_le_packingCount`, `distinguishable_le_min`, `logCard_div_radius_le_packingRate`, `convergent_rate_addressability_limit` | Kernel CI + `CoarseConverse_axioms.log` (`propext`, `Classical.choice`, `Quot.sound`) | Paper I §2; Paper II §1; Note §2; BRF2026 Base map, Novelty |
| `F02` | **Block capacity endpoint & monotonicity** ($C_{\mathrm{block}} = c\,h_{\mathrm{pack}}$, obligation/family monotonicity) | **Proved** | `[LEAN]` | `Constrained.lean` (kernel): `capacity_block_eq_packing`, `structured_addressability_limit` | Kernel CI | Paper I §2–3; Note §2; BRF2026 Base map |
| `F03` | **Balloon host separation** (metric-ULF relational capacity $C_{\mathrm{rel}}(B)=0 < \log 2 = C_{\mathrm{block}}(B)$) | **Proved** | `[LEAN]` | `Balloon.lean` (kernel); `lean-modules/ActiveGeometry/BalloonCapacity.lean`, `BalloonPacking.lean`: `metricULF_not_relational_pos`, `balloon_packingRate_tendsto`, `balloon_capacity_strict` | `lean-modules/axcheck/BalloonCapacityAx.lean`, `BalloonPackingAx.lean` | Paper I §3; Note §3 |
| `F04` | **Coarse packing converse & bounded-geometry scale invariance** ($\beta \le c\,h_{\mathrm{pack}}(\varepsilon')$ for all $\varepsilon'$; Euclidean $C_{\mathrm{rel}} = 0$) | **Proved** | `[LEAN]` | `lean-modules/ActiveGeometry/CoarseConverse.lean`: `coarse_packing_converse`, `balloon_coarse_entropy_zero`, `packingRate_scale_invariant` | `lean-modules/axcheck/CoarseConverseAx.lean` | Paper I §3.4; Paper II §1; Note §3; BRF2026 Base map, Conformal gate |
| `F05` | **Persistent rung** ($c\,h_{\mathrm{pack}}(2\varepsilon) \le C_{\mathrm{pers}} \le c\,h_{\mathrm{pack}}(\varepsilon)$; equality under bounded geometry) | **Proved** | `[LEAN]` | `lean-modules/ActiveGeometry/Persistent.lean`: `achievable_stable_persistent`, `capacity_stable_between`, `capacity_stable_eq_packing_of_boundedGeometry` | `lean-modules/axcheck/Persistent_axioms.log` | Paper I §3.2; Note §3 |
| `F06` | **Causal rung & sharp four-rung separation on $B$** (causality = upper Lipschitz half; $C_{\mathrm{rel}}(B)=0 < \log 2 = C_{\mathrm{Stable}\,0 \wedge \mathrm{Causal}\,3} = C_{\mathrm{caus}} = C_{\mathrm{pers}} = C_{\mathrm{block}}$) | **Proved** | `[LEAN]` | `lean-modules/ActiveGeometry/CausalSeparation.lean`: `causal_upper_lipschitz`, `balloonCausalCode_stable`, `balloonCausalCode_causal`, `balloon_four_rung_separation` | `lean-modules/axcheck/CausalSeparation_axioms.log` | Paper I §3.3; Paper II §1; Note §3 |
| `F07` | **Clock-ULF isometry universality** ($C_{\text{clock-ULF},\,\mathrm{Rel}(1,0)}(c) = c\,h_{\mathrm{pack}}$ in every proper host) | **Proved** | `[LEAN]` | `lean-modules/ActiveGeometry/ClockUniversality.lean`: `thinnedBlockSource_ulf`, `clock_ulf_isometry_capacity` | `lean-modules/axcheck/ClockUniversality_axioms.log` | Paper I §3.5; Note §5 |
| `F08` | **Clock-ULF tree universality** ($\sup_{D\ge 1} C_{\text{clock-ULF trees},\,\mathrm{Rel}(D,0)}(c) = c\,h_{\mathrm{pack}}$ in every proper host) | **Proved** / **Stated** | `[HYP]` | `lean-modules/ActiveGeometry/ClockUniversality.lean`: `fourPoint_of_ultrametric`, `MetricRamsey` (Bartal–Linial–Mendel–Naor 2005; Mendel–Naor 2007), `clock_ulf_tree_universality` | `lean-modules/axcheck/ClockUniversality_axioms.log` | Paper I §3.5; Note §5; BRF2026 Witness |
| `F09` | **Hyperbolic equality** ($C^{\mathrm{wt}}_{\mathrm{rel}}(\mathbb{H}^n_\kappa) = c(n-1)\sqrt{\kappa}$, zero relational tax in $\mathbb{H}^n_\kappa$) | **Stated** | `[CITED]` | Paper I §3.6 via Skenderi (2026, *J. Topology*, DOI 10.1112/topo.70087); positivity in homogeneous classes via Tessera (2008) / Kerr (2022) | Paper proof; formalization open (`O-M3`) | Paper I §3.6; Note §4–5; BRF2026 Backbone |
| `F10` | **Rigidity of exact saturation** (maximal separated net $\implies$ quasi-isometry) | **Proved** | `[LEAN]` | `lean-modules/ActiveGeometry/Rigidity.lean`: `maximal_separated_isNet`, `quasiIsometric_of_net` | `lean-modules/axcheck/RigidityAx.lean` | Paper I §3.7; BRF2026 Backbone |
| `F11` | **Distance reader's window & identity edge** ($N p^L \le \delta$; Kesten–Stigum line $\beta > 2\rho$) | **Proved** / **Stated** | `[LEAN]` / `[HYP]` | `lean-modules/ActiveGeometry/Window.lean`: `identity_sites`, `identified_of_sites`, `identified_mono`, `readable_branch_lower`, `readable_depth_le`, `window`; exactness via named hypothesis `ReconstructionThreshold` (Evans–Kenyon–Peres–Schulman 2000; Mossel 2001) | `lean-modules/axcheck/WindowAx.lean` | Paper I §4; Paper II §3; BRF2026 Containment & Sextant |
| `F12` | **Rate-tail exponent hierarchy & The Addressability Corridor** ($1/(2(a+1)) < 1/(a+2)$; corridor $2\rho < \beta \le C$; curvature–forgetting floor $\sqrt{\kappa} > 2\rho/(c(n-1))$; 3-phase trichotomy) | **Proved** | `[LEAN]` | `lean-modules/ActiveGeometry/RateTail.lean`: `censusRatio_eq`, `unweightedExp_lt_weightedExp`, `unweighted_depth_bound`, `weighted_depth_bound`, `corridor_nonempty_iff`, `corridor_empty_of_zero_capacity`, `hyperbolic_curvature_floor`, `hyperbolic_kappa_lower_bound`, `realized_corridor_subset`, `phase_trichotomy` | `lean-modules/axcheck/RateTail_axioms.log` | Paper I §4; Paper II §1, §5; Paper III; BRF2026 Sextant, Conformal gate |
| `F13` | **Polynomial room of compositions** ($a^L$ ordered states vs. $\le (L+2)^{a^k}$ $k$-mer spectra) | **Proved** | `[LEAN]` | `lean-modules/ActiveGeometry/Heredity.lean`: `card_spectra_le`, `histories_le_composition_room`, `eventually_spectrum_not_injective` | `lean-modules/axcheck/HeredityAx.lean` | Paper I §4; Paper II §3.3; BRF2026 Base map, Novelty, Chimera |
| `F14` | **Five-factor efficiency audit** ($\eta = \eta_{\mathrm{avail}}\eta_{\mathrm{write}}\eta_{\mathrm{ret}}\eta_{\mathrm{coll}}\eta_{\mathrm{read}}$, each $\le 1$) | **Proved** | `[LEAN]` | `lean-modules/ActiveGeometry/AuditFactors.lean`: `Chain.efficiency_eq_product`, `factors_le_one`, `efficiency_le_one`, `log_card_chain` | `lean-modules/axcheck/AuditFactorsAx.lean` | Paper II §4; BRF2026 Audit |
| `F15` | **Rate-algebra & normalized state-equation face** (downstream algebra of $\beta \le c\,h_{\mathrm{pack}}$) | **Proved** | `[LEAN]` | `Capacity.lean`, `StateEquation.lean` (kernel): `normalized_state_equation` (explicitly *not* a Lyapunov theorem) | Kernel CI | Paper I §2; Note §6 |

---

## Part II — Pre-Registered Empirical Registry (`Registered`: `PREREG00–27`, 31 Verdict Rows)

All 31 verdict rows from `registrations/README.md` (25 September – 21 November 2026). Every registration precedes its data; tamper-evident hashes live in `registrations/RECORD_HASHES.tsv`.

| Row | Reg ID | Date | Domain / Question | Tile | Registered Verdict (exact) | Separated Headline Reading | Source |
|---:|---|---|---|---|---|---|---|
| 1 | `00` | 25 Sep | Hippocampal filling fraction | `REPORTED` | η ≈ 0.38 at the Fisher-optimal 0.41; saturation rejected | Near-optimal sparse coding regime | `registrations/PREREG00_hippocampus_2026-09-25.md` |
| 2 | `01` | 25 Sep | Atlas round 1 | `PARTIAL` | D3 failed; D4 partial; D5 not confirmed | Initial Atlas curvature/window probes | `registrations/PREREG01_atlas_round1.md` |
| 3 | `02` | 26 Sep | Atlas round 2 | `PARTIAL` | clade subspaces sufficient; window rules failed; the encoder reads composition | Identified 4-mer base map as composition reader | `registrations/PREREG02_atlas_round2.md` |
| 4 | `03` | 26 Sep | Synthetic harness | `PARTIAL` | H1, H2, H4–H6 passed; H3 failed its absolute clause | Synthetic rate-window machinery verified | `registrations/PREREG03_harness.md` |
| 5 | `04` | 26 Sep | Recorder law (intMEMOIR) | `PARTIAL` | R1, R2 failed; R3 passed (RESULTS_PREREG04) | Engineering efficiency ~1/5 of ceiling | `registrations/PREREG04_recorder.md` |
| 6 | `05` | 28 Sep | Fusion (recorders) | `NOT_AS_REGISTERED` | refuted | Fusion hypothesis rejected | `registrations/PREREG05_fusion.md` |
| 7 | `06` | 28 Sep | Path entropy (recorders) | `HELD` | path entropy beat the marginal baseline | Path structure carries lineage information | `registrations/PREREG06_path.md` |
| 8 | `07` | 28 Sep | Tree-aware writer | `HELD` | supported | Tree-aware writing approaches structured bound | `registrations/PREREG07_parsimony.md` |
| 9 | `08` | 28 Sep | Packing law (recorders) | `PARTIAL` | passed at ε = 1; failed at ε = 0, 2 | Scale-specific packing match at ε = 1 | `registrations/PREREG08_packing.md` |
| 10 | `09` | 28 Sep | Confirmation suite | `PARTIAL` | Atlas bacteria confirmed; archaea failed; recorder readout model failed out of sample (results inside the file) | Exposed Archaea discrepancy & readout gap | `registrations/PREREG09_confirmation.md` |
| 11 | `10` | 28 Sep | CRISPR arrays as tapes | `NOT_AS_REGISTERED` | not supported: arrays are erasure-limited | Spacer deletion caps CRISPR depth | `registrations/PREREG10_crispr.md` |
| 12 | `11` | 30 Sep | Genus rate heterogeneity (the drop) | `PARTIAL` | not derived in bacteria; partial in archaea | Heterogeneity alone does not derive drop | `registrations/PREREG11_drop.md` |
| 13 | `12` | 30 Sep | Relaxed clock (12, 12a) | `PARTIAL` | partial; 12a's training gate failed | Clock relaxation insufficient on training gate | `registrations/PREREG12_clock.md` |
| 14 | `13` | 30 Sep | Stationary heritable rate | `NOT_AS_REGISTERED` | training gate failed; the Atlas derivation closed | Closed Atlas composition derivation | `registrations/PREREG13_ou.md` |
| 15 | `14` | 4 Oct | Hippocampal bridge (DANDI / hc-31) | `PARTIAL` | refuted on DANDI and hc-31; the fine-resolution sign law held in 18 of 19 tracks | Global bridge failed; local sign law 18/19 | `registrations/PREREG14_bridge.md` |
| 16 | `15` | 8 Oct | Harness horizon | `PARTIAL` | sequence arm: every prediction within 3%; composition arm failed as registered | Sequence law exact to 3% in simulation | `registrations/PREREG15_horizon.md` |
| 17 | `15b` | 8 Oct | Four-letter tightness | `PARTIAL` | on the line for four letters (substantive); registered verdict not reached on a q = 2 control cell | 4-letter alphabet hits theoretical line | `registrations/PREREG15b_tightness.md` |
| 18 | `16` | 8 Oct | The wedge | `PARTIAL` | identity–genealogy rules within 7%; composition-level rules failed on level, explained exactly post hoc | Identity vs. genealogy separation within 7% | `registrations/PREREG16_wedge.md` |
| 19 | `17` | 9 Oct | Composition's worth (new seeds) | `NOT_AS_REGISTERED` | NOT PREDICTED (length-ratio band); level 24/24 within 3 SE, decay and letter-count value held | Composition worth 1–2 aligned sites | `registrations/PREREG17_composition_worth.md` |
| 20 | `18` | 9 Oct | Growth-class gate on KEGG metric | `REPORTED` | S1 CERTIFIED POLYNOMIAL on v3.5's own sample; S2 indeterminate | Functional KEGG host is polynomial | `registrations/PREREG18_gate.md` |
| 21 | `19` | 9 Oct | Test B, misspecification control | `REPORTED` | INCONCLUSIVE; the window-vote discriminator passed by its letter and failed in substance | Motivated exact block-structure test | `registrations/PREREG19_testB.md` |
| 22 | `19b` | 9 Oct | Block structure vs. site-permutation null | `HELD` | BLOCK DISCRIMINATOR WORKS (mixing 94–100% blocked, heterotachy 4–6%) | Cleanly separates lateral mixing from misspecification | `registrations/RESULTS_PREREG19_and_19b.md` |
| 23 | `20` | 9 Oct | Closure test of the five-factor audit | `REPORTED` | recorder arm CLOSURE LOCATED on both splits; Atlas arm reported (η ≈ 0.01; availability binds; retention one at genus depth; residual = compaction beyond the image) | State-level audit closes on both systems | `registrations/PREREG20_closure.md` |
| 24 | `21` | 9 Oct | Composition's horizon (ancestor-aware) | `PARTIAL` | HORIZON READ in bacteria (H1, H2 pass; line rule without contrast); FAIL in archaea | Centroid reader 0.90 at family depth (Bacteria) | `registrations/PREREG21_horizon.md` |
| 25 | `22` | 14 Oct | Two-reader rate-spectrum horizon (synthetic) | `HELD` | LAW CONFIRMED IN SIMULATION: V1–V5 passed (exact curves within 2.5% unweighted / 8.4% weighted; slopes within 0.017 of the exact curve; a = ∞ slope 0.190 vs 3/16) | Parameter-free rate-tail law exact in simulation | `registrations/PREREG22_two_reader_horizon.md` |
| 26 | `23` | 14 Oct | Rate-class test on GTDB r232 bac120 | `NOT_AS_REGISTERED` | NOT SUPPORTED AS REGISTERED: every cell UNRESOLVED (the 0.90 success level lies below the shallowest quartets; a depth-independent failure floor of ~25%) | Readability rises with L; exponents untested on bac120 | `registrations/PREREG23_rate_class_real_alignment.md` |
| 27 | `24` | 14 Oct | Audit in mutual information (intMEMOIR) | `NOT_AS_REGISTERED` | NOT AS REGISTERED: MI1, MI2 and MI4 pass; MI3 closure FAILS on both splits (−0.35 to −0.98 bits) | **Pooled-colony estimator retired by PREREG25 synthetic control** | `registrations/PREREG24_mi_closure.md` |
| 28 | `23b` | 14 Oct | Rate-tail law on vertebrate mitogenomes (RefSeq 237) | `NOT_AS_REGISTERED` | NOT SUPPORTED AS REGISTERED: the registered draw kept 3 quartets (tree–taxonomy conflicts), no cell resolved; secondary analyses S1/S2 (43/256 quartets) unresolved in every cell | Parameter-free prediction within 0.025 for L ≤ 512; W beats U (+0.08 to +0.125); reader-dependent floor 0.19 → 0.09 on short internal edges | `registrations/PREREG23b_mitogenome_rate_tail.md` |
| 29 | `25` | 21 Nov | Within-colony MI audit (intMEMOIR, both splits) | `PARTIAL` | NOT AS REGISTERED on both splits (W1 DPI ordered, W2 readout hurts LOO, and W4_ns within-colony MI closure all PASS on both splits; W3 and W4_acc miss) | Null-subtracted MI closes g = 1–4 (+0.034 to −0.166); raw MI closes 0.7–3%; LOO closes g = 3–4, isolating −0.09 g = 1 residual | `registrations/PREREG25_mi_within_colony.md` |
| 30 | `26` | 21 Nov | 4-mer Atlas horizon & Archaea diagnostic (raw 136-D) | `PARTIAL` | NOT AS REGISTERED (A1 PASSES all 4 clauses; A2/A3 fail as registered; `centroid_lw` retired for in-sample covariance leak) | Pairwise horizon t_0.75 = 0.105 subst/site (ρ = −0.929); raw LOO Euclidean centroids hold 0.85–0.92 to t = 1.45; Archaea 2× anisotropic (eff. rank 33.2 vs 67.3) | `registrations/PREREG26_atlas_horizon.md` |
| 31 | `27` | 21 Nov | Two Faces of Heredity (Wright–Fisher) | `PARTIAL` | NOT AS REGISTERED (each arm missed one threshold margin by 0.01–0.04; readings establish mechanism) | Sharp-peak Eigen flip flips both faces (master 0.318→0.000, genealogy 0.334→0.771); purifying selection compresses coalescent 11.6×, realizing Q2 at low μ (0.95→0.34) and rescuing high μ (0.56→0.996) | `registrations/PREREG27_two_faces.md` |

### Datum Validation Measurements (`Measured, not registered`)

These metrics come from the Base Map v1.0 report (25 September 2026, recipe fingerprint `sha256:3b92fc2b9f721a26a41633728079694301deb726a0397bbc7fd0a1cfec0a17fa`, 186,527 reference genomes). They are reproducible from hashed data but had no prior registration; they remain labelled **`Measured, not registered`** until replicated under pre-registration on GTDB r232:

| Band(s) | Measurement | Kind | Open Audit Note |
|---|---|---|---|
| **Base map** | 96.7% same-genus witness agreement (113,747 quartets); 91.6% family / 86.1% genus nearest; 95.3% witness on 5,080 unseen GTDB r226 genomes; deep quartets 54% / 47% vs. 33% chance | **Measured, not registered** | Two figures flagged 4 Nov for check against `validation.json`: package size (`208 MB` stated vs. `~238 MB` summed) and in-catalogue same-genus (`89.4%` holdout prose vs. `86.1%` table) |
| **Containment** | Two DNA-disjoint halves land on the same genome or species 98.9% (99.7% same genus) | **Measured, not registered** | No ledger row yet; awaits registered replication |
| **Backbone** | GTDB marker-protein tree preserves 93% of branching in 2-D hyperbolic chart, 98% in 8-D | **Measured, not registered** | No ledger row yet; awaits registered replication |
| **Novelty** | Median distance to nearest catalogue genome: `0.62` in-catalogue → `2.55` new species → `4.51` new genus → `4.98` new family (`6.36` Archaea new family) | **Measured, not registered** | No ledger row yet; awaits registered replication |

### Retired Estimators & Disclosed Process Audits

| Item | Registration | Defect Identified | Disposition |
|---|---|---|---|
| Pooled-colony MI estimator | `PREREG24` | Pooling 400 independent colonies over $3^{10}=59{,}049$ states targets marginal MI (identically `0.000` on a symmetric binary tree) yet yields `+1.309` bits fake in-sample MI and `−0.948 ± 0.069` bits out-of-sample on fresh draws from the *exact same model* | **Retired.** Replaced by strictly within-colony estimator in `PREREG25` (passes synthetic self-check to `0.02–0.04` log-error) |
| Pooled Ledoit–Wolf Mahalanobis arm (`centroid_lw`) | `PREREG26` | Computed pooled precision matrix across all $n \le 120 < d = 136$ leaves before holding out test leaf $i$, leaking labels (`acc = 0.999–1.000`) | **Retired.** Excluded from all claims; only leak-free LOO Euclidean centroid (`centroid_eucl`) reported |
| Truth-set taxonomy/tree intersection rule | `PREREG23b` | Registered intersection kept only 3 quartets (recorded before any reader output); secondary draws S1/S2 disclosed separately | **Disclosed.** Primary verdict scored `NOT SUPPORTED AS REGISTERED`; S2 readings reported separately |
| Clock-time correction (9 Oct) & file overwrite/restore (8 Oct) | `PREREG15, 19b, 20, 21` | Header times off by +1–1.5 h corrected to `run.log` timestamps; parallel-session `PREREG15` restored byte-for-byte before data read | **Disclosed on record** in `registrations/README.md` |

---

## Part III — BRF2026 Datum Band & Falsifier Matrix (Mirrored in `bands.yaml`)

Direct cross-link between every component of `brf2026/BRF2026_spec_sheet.tex` (Draft 0.2), its formal bedrock, its empirical support, and its explicit falsifier.

| BRF2026 Component | Claimed Operating Band | Formal IDs | Empirical Support | Explicit Falsifier |
|---|---|---|---|---|
| **Base map** | Genus & family neighbourhoods (pairwise $t_{0.75}=0.105$ subst/site); clade centroids to phylum depth; silent on deep pairwise branching | `F01`, `F02`, `F04`, `F13` (**Proved**) | `01, 02, 09, 17, 20, 21, 26` (**Registered**) + Base Map v1.0 (**Measured, not registered**) | Deep-quartet recovery rising with genome length; pairwise composition reader resolving splits past $t_{0.75}=0.105$ at $\tau\in[0.05,0.20]$ |
| **Containment** | Species and below ($k$-mer sets) | `F11` (**Proved**) | Datum validation 98.9% (**Measured, not registered**) | Identity failing at a faster clock (impossible under `F11`; would indicate reader defect) |
| **Backbone** | Marker-protein branching in hyperbolic chart ($\mathbb{H}^n_\kappa$) | `F09` (**Stated**), `F10` (**Proved**) | Datum validation 93% 2-D / 98% 8-D (**Measured, not registered**) | Bounded-valence genealogy the chart cannot hold at backbone growth rate; saturated chart non-tree-like at reader scale |
| **Witness** | Region-by-region split verification (independent marker quartets) | `F08` (`fourPoint_of_ultrametric` **Proved**; Buneman **Stated**) | `19, 19b` (**Registered**: 94–100% mixing blocked, 4–6% heterotachy) | Witness disagreeing with backbone on taxonomy-concordant splits above stated error |
| **Sextant** | Aligned markers; depth set by length $L$ and rate-tail shape $a$ | `F11`, `F12` (**Proved**) | `22, 23, 23b` (**Registered**) | Observed $t^*(L)$ outside $\pm 20\%$ of parameter-free prediction at resolved $L \ge 128$; rate-weighted reader failing to beat shuffled control past depth $3a/8$ |
| **Conformal gate** | Refuse placement beyond measured horizon | `F04`, `F12` (**Proved**); Paper II §8 (**Stated**) | `18` (**Registered**: KEGG certified polynomial; 13/13 synthetic) | Gate returning placement past measured horizon with stated confidence |
| **Novelty** | Out-of-catalogue identity distance | `F01`, `F02`, `F13` (**Proved**) | Datum validation `0.62 → 2.55 → 4.51 → 4.98` (**Measured, not registered**) | Novelty distance failing to plateau at depth (would contradict composition saturation) |
| **Chimera** | Lateral mixing detection via block structure | `F13` (**Proved**); Paper II §3.4/3.6 (**Stated**) | `19b` (**Registered**) | Chimeras detected by floor alone at discriminator's rate |
| **Audit** | Five-factor efficiency decomposition ($\eta \le 1$) | `F14` (**Proved**) | `04–09, 20, 24` (retired), `25` (**Registered**) | Within-colony information audit factor $> 1$; closure locating no stage |

---

## Part IV — Named Open Frontier

What remains genuinely open as of 24 November 2026:

| ID | Kind | Open Question / Task | Location |
|---|---|---|---|
| `O-M1` | **Stated** (`[OPEN]`) | **Fixed-distortion and retentive clock-ULF tree separation** (sharpened Question 3.4: fixed $D$ in high-girth expanders; nested retentive unbounded-valence trees) | Paper I §3.5 (`q:sep`); Note §5 |
| `O-M2` | **Stated** (`[OPEN]`) | **Best-reader window** matching Paper I's information-theoretic bound (closing the gap between distance readers and ML/BP readers) | Paper I §4; Paper II §7.1 |
| `O-M3` | **Stated** (`[OPEN]`) | **Skenderi formalization** of hyperbolic equality $C_{\mathrm{rel}}(\mathbb{H}^n_\kappa) = c(n-1)\sqrt{\kappa}$ in Lean 4 | Paper I §3.6; Note §4–5 |
| `O-M4` | **Stated** (`[OPEN]`) | **Persistent rung outside bounded geometry** (whether $C_{\mathrm{pers}} = C_{\mathrm{block}}$ fails in a proper non-bounded-geometry host) | Paper I §3.2; Note §3 |
| `O-E1` | Empirical | **Third rate-class test on real alignments** (resolving depth exponents $1/(2(a+1))$ vs. $1/(a+2)$ free of short-internal-edge floor) | Paper II §7.2(1); BRF2026 Open Item 2 |
| `O-E2` | Empirical | **First-division (`g = 1`) intMEMOIR editing dynamics** explaining the localized `−0.09` sister-clade LOO residual isolated by PREREG25 | Paper II §4.2, §7.2(2) |
| `O-E3` | Empirical | **Anisotropic archaeal kernel calibration** (nested-CV shrinkage / whitened-PCA family kernel matching Archaea's 2× lower effective rank) | Paper II §5.2, §7.2(3); BRF2026 Open Item 1 |
