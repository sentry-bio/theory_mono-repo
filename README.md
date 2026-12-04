# The Addressability Programme (`theory_mono-repo`)

[![CI](https://github.com/sentry-bio/theory_mono-repo/actions/workflows/ci.yml/badge.svg)](https://github.com/sentry-bio/theory_mono-repo/actions/workflows/ci.yml)
[![Release](https://img.shields.io/badge/release-v0.1.0--pre-2563eb.svg)](https://github.com/sentry-bio/theory_mono-repo/releases/tag/v0.1.0-pre)
[![Lean 4](https://img.shields.io/badge/Lean%204-11%20modules%20%C2%B7%20179%20theorems%20%C2%B7%200%20sorry-047857.svg)](lean-modules/)
[![Licences](https://img.shields.io/badge/licences-MIT%20%2F%20CC--BY--4.0%20%2F%20CC--BY--SA--4.0-59636e.svg)](LICENSES.md)

The canonical record of one theory, written as four documents that share a single inequality, and of the
reference frame it licenses. Everything here is either a theorem (machine-checked in Lean 4 where the kernel
reaches, cited where it does not), a registered measurement (registration dated before its data, verdict scored
by the registered rule, readings kept separate), or a named open question. Nothing else ships.

**Authors.** Rohit Fenn and Amit Fenn (Sentry Bio). Release candidate [`v0.1.0-pre`](https://github.com/sentry-bio/theory_mono-repo/releases/tag/v0.1.0-pre) (24 November 2026).

![The Addressability Programme — Graphical Abstract](figures/graphical_abstract.png)

## Start here by role

| Who you are | First 5 minutes | Next step |
|---|---|---|
| **Mathematician / Lean 4 auditor** | Read [the mathematical brief (`structured-addressability-note_vGf.pdf`)](build/Gf/structured-addressability-note_vGf.pdf) and [`LEDGER.md`](LEDGER.md) Part I | Run `./lean-modules/ci.sh` and `python3 lean-modules/verify_ci.py --run-lake` (`11` modules, `179` theorems, `0` `sorry`, standard axioms only) |
| **Biologist / Empirical reviewer** | Open [`guide/index.html`](guide/index.html) and read [`LEDGER.md`](LEDGER.md) Part II (`31` pre-registered rows, `PREREG00–27`) | Run `python3 calibration/run_calibration.py --plot` (5-minute toy-to-real verification, zero downloads), then read [Paper II v3](build/v3/paper2_evolution_as_active_geometry_v3.pdf) |
| **Implementer / Open metrology engineer** | Read [`brf2026/BRF2026_spec_sheet.pdf`](brf2026/BRF2026_spec_sheet.pdf), [`bands.yaml`](bands.yaml), and [`GOVERNANCE.md`](GOVERNANCE.md) | Pin `bands.yaml` by release tag + SHA-256 (`python3 build/check_bands.py --check-only`) and verify all 9 conformance bands |

## The one inequality and the Addressability Corridor

Histories that are far apart must stay far apart in the record:

    D⁻¹ · d_S(u, v) − K  ≤  d_M(addr u, addr v)

At the distance of sisters this is the resolution condition that gives *identity*; at the distance of deep cousins
it is the condition that keeps *genealogy*. Combining Paper I's upper packing wall (`β ≤ C_𝒜 ≤ c · h_pack`) with
Paper II's lower Kesten–Stigum erasure wall (`2ρ < β`) yields **The Addressability Corridor** (`RateTail.lean`):

    2ρ  <  β  ≤  C_𝒜(M, c)  ≤  c · h_pack(M)

Below `2ρ`, stochastic overwriting erases deep ancestry; above `C_𝒜`, deterministic packing collisions fold deep
cousins together. Flat Euclidean hosts collapse the corridor to empty (`C_rel = 0` over bounded-valence sources);
hyperbolic hosts `ℍ^n_κ` open it only when `√κ > 2ρ / (c(n − 1))`. Paper I asks which hosts honour the inequality
at exponential census rate; Paper II asks how long a random writer honours it on a finite tape and measures the
answer under pre-registration; the note states exactly what is proved; and the BRF2026 datum specification sheet
(and machine-readable `bands.yaml`) is where the three meet an artefact.

## From theory to conforming sovereign-offline instrument

```mermaid
flowchart LR
  subgraph Proof["1. Formal & Empirical Proof Layer (Public)"]
    K["Lean 4 Kernel<br/>addressability-limit"] --> LM["11 Lean 4 Modules<br/>179 theorems · 0 sorry"]
    PR["Pre-Registered Record<br/>PREREG00-27 · 31 rows<br/>208 hashed files"]
    LM --> LED["LEDGER.md &<br/>4 Manuscripts"]
    PR --> LED
  end

  subgraph Contract["2. Machine-Readable Contract"]
    B["bands.yaml<br/>9 BRF2026 bands<br/>pinned by tag + SHA-256"]
    ST["STATUS.md / status.json<br/>5-rung ladder"]
    LED --> B --> ST
  end

  subgraph Reader["3. Sovereign-Offline Open Reader Pattern"]
    G["Genome FASTA"] --> BM["Base Map<br/>4-mer ZCA + PREREG26 horizon"]
    G --> MK["Marker Blade<br/>conserved proteins"]
    BM --> PL["Backbone Placement<br/>certified BRF26 prefix"]
    MK --> PL
    PL --> WT["Triggered Quartet Witness<br/>rooted protein-ML"]
    BM --> GT["Refusal Gate<br/>Corridor + Horizon + Witness"]
    WT --> GT
    GT --> REC["Content-Addressed Record<br/>recomputable offline"]
  end

  B -. "pins thresholds,<br/>bands & falsifiers" .-> Reader
```

## The four documents

| Document | What it is | Evidentiary standard | Canonical PDF | Source |
|---|---|---|---|---|
| **Paper I**, *The Addressability Limit* | What a medium can hold: packing converse, block identity, four-rung admissibility ladder (block, persistent, causal, relational) with sharp balloon separation, clock-ULF universality via Metric Ramsey, coarse packing converse, bounded geometry, hyperbolic equality, rigidity, distance-reader window, rate-tail hierarchy, and Addressability Corridor | Unconditional theorems; Lean certificate per theorem | [`paper1_addressability_limit_v3.pdf`](build/v3/paper1_addressability_limit_v3.pdf) | [`paper1/paper1_v3.tex`](paper1/paper1_v3.tex) |
| **Paper II**, *Evolution as Active Geometry: Descent Under the Addressability Limit* | What a lineage keeps: the window, the five-factor audit (states and within-colony MI), the 4-mer Atlas horizon and Archaea anisotropy diagnosis, the rate-tail law, the genealogy horizon, the two faces of heredity, and the complete registered record | Registered measurements, `PREREG00–27` (`31` verdict rows); imports five objects from Paper I and re-derives none | [`paper2_evolution_as_active_geometry_v3.pdf`](build/v3/paper2_evolution_as_active_geometry_v3.pdf) | [`paper2/paper2_v3.tex`](paper2/paper2_v3.tex) |
| **The note**, *The Structured Addressability Limit* | The mathematical brief: definitions, three stacked facts, persistent and causal rungs, separations and clock-ULF universality, status table of what is and is not established, Lean inventory by module | Theorems with Lean status per row | [`structured-addressability-note_vGf.pdf`](build/Gf/structured-addressability-note_vGf.pdf) | [`paper1/structured-addressability-note_vG.tex`](paper1/structured-addressability-note_vG.tex) |
| **BRF2026 datum specification sheet**, draft 0.2 | One row per component of the reference frame (`base_map`, `containment`, `backbone`, `witness`, `sextant`, `gate`, `novelty`, `chimera`, `audit`): band claimed, licensing theorem or Lean declaration, registration and number, falsifier, open items, and realisation rule | Inherits the standards above; re-issued with every realisation | [`BRF2026_spec_sheet.pdf`](brf2026/BRF2026_spec_sheet.pdf) | [`brf2026/BRF2026_spec_sheet.tex`](brf2026/BRF2026_spec_sheet.tex) |

*Archival builds:* Prior typography/structural checkpoints (`vGh` and `vGf` for Paper I, `vGf` for Paper II) and SHA-256 manifests (`V3_HASHES.txt`, `GF_HASHES.txt`) remain preserved under [`build/Gh/`](build/Gh/), [`build/Gf/`](build/Gf/), and [`build/v3/`](build/v3/).

How they cohere: Paper I takes the supremum over codes, Paper II studies the code nature runs, the note states the
mathematics without the biology, and the spec sheet says which theorem and which registration stand behind each
band of the datum. A sentence in any of them should trace to a theorem in `lean-modules/` or the kernel, or to a row
of `registrations/README.md`.

## Map of the repository

```
CLAUDE.md         Governance brief, public invariants, five evidentiary kinds, and contract rules
GOVERNANCE.md     Open metrology, sovereign-offline computability, geo-privacy & CARE/Local Contexts principles
LEDGER.md         Master Epistemic Ledger: formal 4-bucket registry + 31 empirical rows + datum validation + falsifiers
bands.yaml        Machine-readable nine-band BRF2026 contract pinned by tag + SHA-256 in conforming implementations
STATUS.md         Computed five-rung status ladder (generated by build/check_bands.py; JSON twin in status.json)
LICENSES.md       Directory-by-directory licence map (MIT, CC BY 4.0, CC BY-SA 4.0; Decision D5) + CITATION.cff
paper1/           Paper I sources (v3 release candidate, vG, vGh) and the note; texcheck.py (static checks); archive/ (v2 and additions)
paper2/           Paper II sources (v3 release candidate, vG); the rate-tail derivation; archive/ (v4 draft)
build/            make_gf.py, make_gh.py, note_inventory.py, check_{ledger,bands,record,lean_xref,public_boundary}.py;
                  v3/ (V3_HASHES.txt), Gf/ and Gh/ (GF_HASHES.txt) hold compiled sources and PDFs
brf2026/          The datum specification sheet (Draft 0.2)
lean-modules/     Standalone Lean 4 package (lean-toolchain, lakefile.toml, lake-manifest.json, ci.sh, verify_ci.py,
                  11 modules / 179 theorems), Challenges/ twins, axcheck/ logs, DECL_INDEX.json, and INTEGRATION.md addenda
registrations/    The ledger: PREREG00–27 (31 rows), RECORD_HASHES.tsv (208 hashed files), record_index.tsv
experiments/      One folder per experiment: registration, frozen scripts, run.log with clock times and hashes, results
calibration/      5-minute Toy-to-Real Calibration Harness: zero-download Python verification suite
guide/            Self-contained Interactive Field Guide: offline HTML/JS sandbox (`guide/index.html`)
figures/          Editorial vector graphical abstract (`graphical_abstract.*`) & phase diagram (`phase_diagram.*`)
docs/             Closure plan, package notes, RELEASE_CHECKLIST.md, LEAN_XREF.md, and PAPER_III_BLUEPRINT.md
```

## Reading order

1. `guide/index.html` & `figures/graphical_abstract.png` — 60-second visual and interactive entry point.
2. `LEDGER.md` (`python3 build/check_ledger.py`) — one auditable table linking every theorem, registration, and falsifier.
3. `calibration/run_calibration.py --plot` — 5-minute toy-to-real verification on your own laptop (zero downloads).
4. `brf2026/BRF2026_spec_sheet.pdf` — three pages: what the datum is and what stands behind each band.
5. Paper I (`build/v3/paper1_addressability_limit_v3.pdf`), the note (`build/Gf/structured-addressability-note_vGf.pdf`), and Paper II (`build/v3/paper2_evolution_as_active_geometry_v3.pdf`).

## Lean

The kernel lives in `sentry-bio/addressability-limit`. The modules here (`BalloonCapacity`, `BalloonPacking`,
`CoarseConverse`, `Persistent`, `CausalSeparation`, `ClockUniversality`, `Heredity`, the `Window` extension,
`RateTail`, `AuditFactors`, `Rigidity`) were compiled against that repository's pinned library (Lean 4.34.0-rc1,
Mathlib as pinned) with every theorem on `propext`, `Classical.choice`, `Quot.sound` and no `sorry`; the
axiom-check files and logs are in `lean-modules/axcheck/`. Each module ships a challenge file (the same statements
with every proof replaced by `sorry`, type-checked) and a job JSON naming theorems, definitions and permitted
axioms. `lean-modules/INTEGRATION.md` and its addenda say how they go into the kernel.

## The registered record

Every registration was written before its data were read; amendments are dated inside each file and precede the
data they concern; smoke tests are disclosed; one verdict per claim, scored by the registered rule; readings are
reported beside the verdict, never in its place. Clock times come from `date` and the run logs. The index with
every verdict is `registrations/README.md`.

## Building and verification

- **Lean 4 (standalone, Task T1):** `cd lean-modules && lake build` (or `./lean-modules/ci.sh`) builds all 11 downstream modules (179 theorems, zero `sorry`) against the pinned `sentry-bio/addressability-limit` kernel (`97e31280`) and Mathlib (`51c80a99cdb5`); `python3 lean-modules/verify_ci.py [--run-lake]` enforces zero `sorry` outside `Challenges/`, exact `Challenges/` parity, and standard axioms only.
- **Contract, ledger, record integrity & cross-references:**
  ```bash
  python3 build/check_ledger.py
  python3 build/check_bands.py --check-only
  python3 build/check_record.py
  python3 build/check_lean_xref.py --check-only
  python3 build/check_public_boundary.py
  python3 calibration/run_calibration.py
  ```
- **Manuscripts:** Compile with Tectonic 0.15 (`tectonic -X compile <file>.tex`). `build/make_gf.py` derives the Gf sources from the vG sources (typographic fixes only; aborts if any replacement misses); `build/make_gh.py` derives Paper I's structural pass; `build/note_inventory.py` regenerates the note's inventory section from Paper I's appendix table; `paper1/texcheck.py` runs static LaTeX checks.

## Data not in this repository

Public data are fetched by the scripts and are not redistributed here: GTDB (r220/r232 trees, taxonomy and marker
alignments, CC BY-SA 4.0), NCBI RefSeq mitochondrial genomes (public domain), KEGG pathway profiles, and the
intMEMOIR processed data (raphael-group, no licence stated; analysed in place). Compiled binaries (IQ-TREE 2.4.0)
and derived alignments are excluded; each experiment's `run.log` carries the hashes of what was used. The Biosphere
Atlas base map v1.0 (186,527 genomes, recipe fingerprint `3b92fc2b…`) is referenced, not stored. See
`experiments/README.md`.

## Status, 24 November 2026

- **Three new Lean 4 modules compiled, axiom-checked (`[propext, Classical.choice, Quot.sound]`, zero `sorry`), and challenge-checked:**
  - `CausalSeparation.lean`: proves causality is the upper Lipschitz half (`causal_upper_lipschitz`), and proves the sharp four-rung separation on the balloon (`balloon_four_rung_separation`: `C_rel = 0 < log 2 = C_{Stable 0 ∧ Causal 3} = C_caus = C_pers = C_block`), isolating the lower relational bound ("the one inequality") as the sole source of capacity tax.
  - `ClockUniversality.lean`: resolves Paper I's Question 3.4 in favour of universality — unconditional `(1,0)`-isometry universality over arbitrary clock-ULF sources (`clock_ulf_isometry_capacity`), plus reduction from the named `MetricRamsey` hypothesis (BLMN 2005 / Mendel–Naor 2007) to universal clock-ULF ultrametric (4-point tree) capacity `sup_D C_{clock-ULF trees, Rel(D,0)} = c · h_pack` (`clock_ulf_tree_universality`), narrowing Question 3.4 to fixed-`D` and retentive clock-ULF trees.
  - `RateTail.lean`: machine-checks the census-reader Kesten–Stigum min-form reduction (`censusRatio_eq`) and the strict rate-tail exponent hierarchy `1/(2(a+1)) < 1/(a+2)` with exact finite-`L` power-law inversions.
- **Three new pre-registered empirical loops completed (PREREG25–27; 31 verdict rows total in `registrations/README.md`):**
  - **PREREG25** (`experiments/closure/mi_within/`): retired PREREG24's pooled-colony MI estimator by synthetic control (`+1.31` bits fake MI on a symmetric binary tree, `-0.95 ± 0.07` bits on its own exact model) and ran strictly within-colony DPI + matched null-subtracted MI + LOO Hamming decoding on both splits. Verdict `NOT AS REGISTERED` on full rule (`W1`, `W2`, `W4_ns` all PASS on both splits): within-colony null-subtracted MI closes at `g = 1–4` (`+0.034` to `-0.166` log-error), raw empirical MI closes within `0.7–3%`, LOO accuracy closes at `g = 3–4` and isolates a localized `-0.09` first-division residual.
  - **PREREG26** (`experiments/horizon26_atlas/`): closed BRF2026 Open Item (1) and diagnosed Open Item (2) on raw frozen 136-D 4-mer coordinates across 77,330 bacterial + 5,867 archaeal GTDB r220 genomes. `A1` PASSES all 4 clauses (`t_0.75 = 0.105` subst/site, `ρ = −0.929`, `n = 1,846`); leak-free LOO Euclidean centroids hold `0.85–0.92` through `t = 1.45`; Archaea is `2×` more anisotropic (`eff_rank = 33.2` vs `67.3`, top-10 variance `44.5%` vs `25.4%`) with intact raw centroid separability (`0.86–0.92`). (Leaky Mahalanobis arm retired.)
  - **PREREG27** (`experiments/two_faces/`): tested the Two Faces of Heredity in Wright–Fisher populations. Missed threshold margins by `0.01–0.04` (`NOT AS REGISTERED`), establishing two clean readings: crossing Eigen's error threshold flips both faces simultaneously (`f_master 0.318 → 0.000`, `g_read 0.334 → 0.771`), and purifying selection compresses coalescent depth `11.6×` (`125 → 10.8` gens), erasing genealogy at low `μ` (`0.95 → 0.34`, Quadrant 2 realized) while pulling saturated high-`μ` branches back inside the window (`0.56 → 0.996`).
- **All four documents (Paper I & II v3 in `build/v3/` with `V3_HASHES.txt`, archival Paper I vGh2/vG2f, Paper II vG2f, Note vG2f, BRF2026 v0.2) and the graphical abstract (`figures/graphical_abstract.{png,pdf,svg}`) compiled cleanly with Tectonic and verified with `paper1/texcheck.py`.**
- **Remaining open items:** mathematically, fixed-distortion and retentive clock-ULF tree separation (Question 3.4 / Paper I v3 §3), the best-reader window, Skenderi formalisation, and the persistent rung outside bounded geometry; empirically, the third rate-class test on real alignments (Paper II v3 §7(1)), first-division intMEMOIR editing (§7(2)), and anisotropic archaeal kernel calibration (§7(3)).
