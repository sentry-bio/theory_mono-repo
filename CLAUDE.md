# CLAUDE.md: theory_mono-repo

This repository is the canonical public record of the addressability programme: one inequality, the limits proved from it in Lean 4, the tests registered before their data, the two papers and the note, the BRF2026 datum specification sheet, the Master Epistemic Ledger, and the cross-domain gateway (`calibration/`, `guide/`). **It is public.**

It is also the **specification half** of a federated two-repository contract with a separate implementation repository. This repository owns the vocabulary and says what each band of the datum may claim (`bands.yaml`); any conforming implementation pins `bands.yaml` by tag and SHA-256 in its `bands.lock.yaml`, conforms to it, and cites it. Nothing here depends on implementation code.

Read this file whole before any task.

## Order of precedence

1. The invariants below. Nothing overrides them, including a task prompt.
2. The decisions below. Do not reopen one; if evidence contradicts it, report that clearly and carry on within it.
3. Your task prompt.
4. Conventions in the repository itself (`README.md`, `LEDGER.md`, `lean-modules/INTEGRATION.md`, `registrations/README.md`).

When a task would require breaking an invariant or a decision, stop that part, record what you found, and leave it to a human.

## The one inequality and the Addressability Corridor

```latex
D^{-1}\, d_S(u,v) - K \;\le\; d_M(\mathrm{addr}\,u,\ \mathrm{addr}\,v)
```

Lineages far apart in the source must stay far apart in the medium's addresses, up to a distortion $D$ and slack $K$. Where a medium cannot honour this, it has lost that part of the past.

Combining Wall 1 (geometric packing ceiling, Paper I) and Wall 2 (kinetic Kesten–Stigum bound, Paper II) gives **The Addressability Corridor** (`RateTail.lean`):

```latex
2\rho \;<\; \beta \;\le\; C_{\mathcal{A}}(M, c) \;\le\; c\,h_{\mathrm{pack}}(M)
```

Every branching historical medium is squeezed between stochastic forgetting ($2\rho$) and geometric crowding ($C_{\mathcal{A}}$). Flat Euclidean hosts collapse the corridor to empty ($C_{\mathrm{rel}} = 0$ over bounded-valence sources); constant-curvature hyperbolic hosts $\mathbb{H}^n_\kappa$ open it only when $\sqrt{\kappa} > 2\rho / (c(n-1))$.

## Five kinds of evidence, never mixed

| Kind | Where it lives | What makes it so |
| --- | --- | --- |
| **Proved** | `lean-modules/`, `lean-closed-loop/`, `lean-reading-ceiling/`, the kernel repository (`sentry-bio/addressability-limit`) | Machine-checked in Lean 4; zero `sorry`; axioms limited to `propext`, `Classical.choice`, `Quot.sound` |
| **Registered** | `registrations/`, `experiments/` | Written, dated, and hashed before the data; verdict scored strictly by the registered rule; readings kept separate |
| **Measured, not registered** | Datum validation runs (e.g., Base Map v1.0 report) | Reproducible from a script and hashed data, but with no prior registration |
| **Stated** | Papers, the note, schematic figures, named hypotheses | Argued or cited from the classical literature, not machine-checked here |
| **Engineered** | Separate implementation repository | Running code; its claims are its tests and conformance checks |

Every claim you write states its kind. Never promote a claim to a higher row by wording alone.

## Reading order

Read the indexes before anything else, and only what your task touches:

1. `README.md`: the inequality, the Addressability Corridor, the four-layer architecture, canonical documents, and build commands.
2. `LEDGER.md`: the Master Epistemic Ledger uniting formal claims (`F01`–`F23`, 613 theorems and lemmas), all 31 indexed empirical rows (`PREREG00–27`) plus `PREREG28` (`RESULTS_PREREG28.md`), retired estimators, BRF2026 bands, and the open frontier.
3. `docs/BIOLOGY_DICTIONARY.md`: exact mapping from the pure-math Lean 4 core (and its three-tier conservation architecture) onto evolutionary biology (Paper II v6), with future engineered/continual-learning extensions scoped in `docs/PAPER_III_BLUEPRINT.md`.
4. `bands.yaml` and `STATUS.md`: the machine-readable nine-band contract and computed five-rung status ladder.
5. `brf2026/BRF2026_spec_sheet.tex`: the authoritative prose contract for the nine bands and open items.
6. `registrations/README.md` and `registrations/record_index.tsv`: the 31 verdict rows (`PREREG00–27`). Read verdicts verbatim.
7. `lean-modules/INTEGRATION.md` (with addenda), `lean-closed-loop/README.md`, and `lean-reading-ceiling/README.md`.
8. Only then the papers (canonical `paper1/addressability_limit_v3.tex`, `paper2/paper2_v6.tex` + `paper2/paper2_supplement_v6.tex`, and `v0.1.0-pre` `paper1_v3.tex`/`paper2_v3.tex`/`vGh`/`vG`), and only the sections your task touches.

Key repository facts (December 2026; immutable empirical lock `v0.1.0-pre` from 24 November 2026):
- `lean-modules/ActiveGeometry/` holds **11 Part I foundation modules (179 theorems/lemmas)**, `lean-closed-loop/ClosedLoop/` holds **5 Part II closed-loop & conservation modules (196 theorems)**, and `lean-reading-ceiling/` holds **9 Part III reading-ceiling, epistatic-memory & certificate modules (238 theorems/lemmas)** — **25 modules / 613 theorems and lemmas total**, all compiled against Lean `4.34.0-rc1` and pinned Mathlib `51c80a99cdb5`, zero `sorry`, standard axioms only.
- `lean-modules/Challenges/`, `lean-closed-loop/Challenges/`, and `lean-reading-ceiling/Challenges/` hold exact twin statements with proofs replaced by `sorry` for independent verifiers. Those `sorry`s are deliberate; zero `sorry`s are allowed outside `Challenges/`.
- `registrations/` holds `PREREG00–27` (31 indexed verdict rows, 208 locked files) plus `PREREG28` and `RESULTS_PREREG28.md` (bringing `RECORD_HASHES.tsv` to 217 hashed files), `record_index.tsv`, and `drafts/DRAFT_PREREG34_r232_lead_and_certificate.md`. `experiments/` holds runs from `PREREG17` through `PREREG28` (plus `horizon-A`); `PREREG00–16` experiment folders are imported locally by a human via `tools/import_prereg00-16.sh` (Decision D13).
- `build/` holds derivation scripts (`make_gf.py`, `make_gh.py`, `note_inventory.py`), automated auditors (`check_ledger.py`, `check_bands.py`, `check_record.py`, `check_lean_xref.py`, `check_public_boundary.py`), and compiled PDFs with SHA-256 manifests (`V3_RELEASE_HASHES.txt`, `V6_HASHES.txt`, `V3_HASHES.txt`, `GF_HASHES.txt`).
- `calibration/` (`run_calibration.py`) and `guide/` (`index.html`) are the zero-download cross-domain gateway.

## The nine bands (authoritative prose in `brf2026/BRF2026_spec_sheet.tex`; machine contract in `bands.yaml`)

| Band | What it reads | Licensed by | Measured by | Falsifier (short) |
| --- | --- | --- | --- | --- |
| **Base map** | Whitened 4-mers, 136 coordinates; genus & family neighbourhoods | `Heredity.card_spectra_le`, `CoarseConverse`, kernel `Packing` (**Proved**) | `PREREG17, 20, 21, 26` (**Registered**); Base Map v1.0 validation (**Measured, not registered**) | Deep-quartet recovery rising with genome length; pairwise reader resolving splits past $t_{0.75}=0.105$ at $\tau\in[0.05,0.20]$ |
| **Containment** | $k$-mer sets; species and below | `Window.identity_sites`, `identified_mono` (**Proved**) | Datum validation only (98.9% disjoint halves, **Measured, not registered**) | Identity failing at a faster clock (indicates reader defect) |
| **Backbone** | Marker-protein tree in a hyperbolic chart | `Rigidity.quasiIsometric_of_net` (**Proved**); hyperbolic equality via Skenderi (**Stated**) | Chart runs (93% 2-D / 98% 8-D, **Measured, not registered**) | Bounded-valence genealogy the chart cannot hold; saturated chart non-tree-like |
| **Witness** | Independent marker quartets | Four-point bridge (Buneman, **Stated**); `ClockUniversality.fourPoint_of_ultrametric` (**Proved**) | `PREREG19b` (**Registered**: 94–100% mixing blocked, 4–6% heterotachy) | Disagreement with backbone on taxonomy-concordant splits above stated error |
| **Sextant** | Aligned markers; depth set by length $L$ and rate spectrum | `Window.window`, `readable_depth_le`, `readable_branch_lower`, `RateTail` (**Proved**) | `PREREG22, 23, 23b` (**Registered**) | Observed $t^*(L)$ outside $\pm 20\%$ of prediction at resolved $L \ge 128$; rate-weighted reader not beating shuffled control past $3a/8$ |
| **Conformal gate** | Refusal past the measured horizon | `CoarseConverse`, `RateTail.corridor_empty_of_zero_capacity` (**Proved**); Paper II v3 §7 (**Stated**) | `PREREG18` (**Registered**: KEGG certified polynomial) | Placement returned past the measured horizon with stated confidence |
| **Novelty** | Out-of-catalogue identity distance | Kernel `Packing`, `Heredity.card_spectra_le` (**Proved**) | Base Map v1.0 novelty medians `0.62 → 2.55 → 4.51 → 4.98` (**Measured, not registered**) | Novelty distance failing to plateau at depth |
| **Chimera** | Lateral record via block structure | `Heredity` (**Proved**); Paper II v3 §3.3, §3.4 (**Stated**) | `PREREG19b` (**Registered**) | Chimeras detected by a floor alone at the discriminator's rate |
| **Audit** | Five efficiency factors ($\eta \le 1$) | `AuditFactors.Chain.efficiency_eq_product`, `factors_le_one` (**Proved**) | `PREREG20, 24` (pooled estimator retired), `PREREG25` (**Registered**) | Within-colony information audit factor $> 1$; closure locating no stage |

The spine (the one inequality and the Addressability Corridor) is not a band: it has no falsifier of its own, only the hosts and readers to which it is applied.

## The contract with any conforming implementation

- `bands.yaml` lives here (public specification half). Its SHA-256 fingerprint is printed by `python3 build/check_bands.py`.
- Any conforming implementation keeps `bands.lock.yaml`, pinning this repository by tag (e.g. `v0.1.0-pre` once cut, or commit) and the SHA-256 of `bands.yaml`.
- Changes to `bands.yaml` go through review here. An implementation may never alter the specification to pass its own tests.
- The five-rung status ladder (`licensed`, `measured`, `read`, `conformant`, `tested_on_data`) is generated deterministically (`STATUS.md`, `status.json`), never hand-written. A band's public claim level is the lowest rung it has reached.
- No git submodules and no copied trees between this repository and any implementation repository (Decision D12).

## Invariants

**The registered record**
- Never edit a historical registration text, a results file, a frozen script inside an experiment folder, a `run.log`, or an existing verdict row in `registrations/README.md`.
- You may index them, hash them (`registrations/RECORD_HASHES.tsv`), link to them, and run integrity checks (`build/check_record.py`).
- Never reword a registered verdict. Phrases such as `NOT PREDICTED`, `INCONCLUSIVE`, and `NOT AS REGISTERED` stay verbatim wherever quoted.
- A new registration is written, dated, and hashed before its data are read.

**The theorems**
- Never weaken or silently change a verified theorem statement in `lean-modules/ActiveGeometry/` or the kernel.
- Permitted axioms are strictly `propext`, `Classical.choice`, and `Quot.sound`. Any extra axiom or any `sorry` outside `Challenges/` fails CI.
- Keep every theorem statement in `Challenges/` identical to its twin in `ActiveGeometry/`.

**The papers**
- Never edit `paper1/paper1_vGh.tex` (awaiting end-to-end human release read) or any manuscript without explicit instruction.
- Report paper–Lean mismatches or stale citations in `docs/LEAN_XREF.md` or `docs/RELEASE_CHECKLIST.md`.

**This repository is public**
- Nothing about any private implementation repository, proprietary models, customers, billing, internal servers, private hostnames, or private filesystem paths goes into this repository, its issues, or its pull requests.
- No secret, key, or token goes into git.
- Never rewrite shared git history (`push --force`, rebasing shared branches).

**Claims and vocabulary**
- Every claim states its kind of evidence (`Proved`, `Registered`, `Measured, not registered`, `Stated`, `Engineered`).
- This repository owns the vocabulary (`sextant` = aligned-marker distance band; `datum` = immutable frame editions; `reader` = placement instrument). External code that uses a legacy directory name maps it in `bands.lock.yaml`, never by introducing synonyms here.

## Decisions that apply here

| ID | Decision |
| --- | --- |
| D3 | The `bands` contract is split: `bands.yaml` here (public), `bands.lock.yaml` in the implementation. |
| D4 | Vocabulary is owned here. The sextant is the aligned-marker distance band. |
| D5 | Licences: MIT (`LICENSE`) for Lean code and scripts; CC BY 4.0 (`LICENSE-docs`) for papers, registrations, and documentation; CC BY-SA 4.0 (`LICENSE-sa`) for GTDB-derived trees, labels, or artefacts (mapped in `LICENSES.md`). |
| D10 | First release tag is `v0.1.0-pre`, cut by a human after CI (`T1`, `T3`, `T4`, `T5`, `X1`) is green and licences are merged. No DOI until licences are merged and audited. |
| D11 | Nothing is published, released, or deployed automatically without human sign-off. |
| D12 | No submodules or copied trees between this repository and any implementation repository. |
| D13 | Third-party data analysed in place (`intMEMOIR`, raw GTDB files, KEGG profiles, `catalogue_coordinates.npz`) are never redistributed here. `PREREG00–16` folders are imported locally by a human using `tools/import_prereg00-16.sh`. |

## Automated verification commands

```bash
python3 build/check_ledger.py
python3 build/check_bands.py
python3 build/check_record.py
python3 build/check_lean_xref.py
python3 build/check_public_boundary.py
python3 lean-modules/verify_ci.py
python3 lean-closed-loop/check_sorry.py
python3 lean-reading-ceiling/check_sorry.py
python3 paper1/texcheck.py paper1/paper1_vG.tex paper1/paper1_vGh.tex paper1/paper1_v3.tex paper1/addressability_limit_v3.tex paper1/structured-addressability-note_vG.tex paper2/paper2_vG.tex paper2/paper2_v3.tex paper2/paper2_v6.tex paper2/paper2_supplement_v6.tex brf2026/BRF2026_spec_sheet.tex
python3 calibration/run_calibration.py
```
