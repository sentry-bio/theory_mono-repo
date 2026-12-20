# Licences by Directory (Decision D5)

This repository uses three open licences aligned with upstream obligations (the MIT Lean kernel `sentry-bio/addressability-limit` and GTDB's CC BY-SA 4.0 licence). Merging this file constitutes human licence sign-off under Decision D5.

| Path / Directory | Licence | Scope & Rationale |
|---|---|---|
| `lean-modules/` | **MIT** (`LICENSE`) | Part I Lean 4 foundation modules (`11` modules, `179` theorems), challenge twins, axiom checks, Lake build files, and CI scripts; matches MIT kernel `sentry-bio/addressability-limit` |
| `lean-closed-loop/` | **MIT** (`LICENSE`) | Part II Lean 4 closed-loop & conservation modules (`5` modules, `196` theorems), challenge twins, axiom checks, Lake build files, and CI scripts |
| `lean-reading-ceiling/` | **MIT** (`LICENSE`) | Part III Lean 4 reading-ceiling, epistatic-memory & four-point certificate modules (`9` modules, `238` theorems & lemmas), challenge twins, axiom checks, Lake build files, and CI scripts |
| `build/` | **MIT** (`LICENSE`) | Build, derivation, and contract-checking scripts (`make_gf.py`, `make_gh.py`, `check_*.py`); compiled PDFs in `build/v3/`, `build/v6/`, `build/Gf/`, and `build/Gh/` carry **CC BY 4.0** matching their LaTeX sources |
| `calibration/` | **MIT** (`LICENSE`) | Standalone 5-minute toy-to-real calibration harness and diagnostic plots |
| `guide/` | **MIT** (`LICENSE`) | Offline interactive HTML/JS Field Guide |
| `figures/` | **MIT** (`LICENSE`) for `.py` scripts; **CC BY 4.0** (`LICENSE-docs`) for rendered `.svg`/`.pdf`/`.png` figures | Programmatic figure generators and editorial diagrams |
| `tools/` | **MIT** (`LICENSE`) | Local import and repository utility scripts |
| `paper1/` | **CC BY 4.0** (`LICENSE-docs`) | Paper I sources (canonical `addressability_limit_v3.tex`; `v0.1.0-pre` `paper1_v3.tex`; archival `paper1_vG.tex`, `paper1_vGh.tex`), Structured Note, and archive (`texcheck.py` is MIT) |
| `paper2/` | **CC BY 4.0** (`LICENSE-docs`) | Paper II sources (canonical `paper2_v6.tex` and Supplement S1 `paper2_supplement_v6.tex`; `v0.1.0-pre` `paper2_v3.tex`; archival `paper2_vG.tex`), `RATE_TAIL_DERIVATION.md`, and archive |
| `brf2026/` | **CC BY 4.0** (`LICENSE-docs`) | BRF2026 datum specification sheet (`BRF2026_spec_sheet.tex`/`.pdf`); frame editions containing GTDB-derived trees or labels live outside this repository and carry **CC BY-SA 4.0** (`LICENSE-sa`) |
| `registrations/` | **CC BY 4.0** (`LICENSE-docs`) | Pre-registration texts, verbatim verdict ledger, results reports, and tamper-evident manifests (`RECORD_HASHES.tsv`, `record_index.tsv`) |
| `experiments/` | **MIT** (`LICENSE`) for scripts; **CC BY 4.0** (`LICENSE-docs`) for synthetic/RefSeq/recorder summaries; **CC BY-SA 4.0** (`LICENSE-sa`) for GTDB-derived summaries/labels | Specifically, GTDB-derived result summaries in `experiments/exp1-composition/`, `experiments/closure/atlas/`, `experiments/horizon21/`, `experiments/horizon23/`, and `experiments/horizon26_atlas/` inherit **CC BY-SA 4.0** (`LICENSE-sa`) per GTDB's licence. No raw third-party datasets (`intMEMOIR`, GTDB raw trees/alignments, KEGG profiles, `catalogue_coordinates.npz`) are redistributed here (Decision D13) |
| `docs/`, `README.md`, `LEDGER.md`, `CLAUDE.md`, `bands.yaml`, `STATUS.md`, `status.json` | **CC BY 4.0** (`LICENSE-docs`) | Documentation, epistemic ledger, governance brief, and machine-readable contract |

## Third-Party Data Exclusion (Decision D13)

Public and third-party datasets analysed in place (GTDB r220/r226/r232 trees and marker alignments, NCBI RefSeq mitogenomes, KEGG profiles, `intMEMOIR` processed data, and `catalogue_coordinates.npz`) are **never redistributed** in this repository. Each experiment's `run.log` records the SHA-256 hashes of inputs used.
