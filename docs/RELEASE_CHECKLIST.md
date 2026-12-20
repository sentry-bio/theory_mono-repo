# Release Checklist — `theory_mono-repo` (`v0.1.0-pre`)

**Decision D10:** Tag `v0.1.0-pre` is cut by a human only after all gates below pass. No Zenodo DOI is minted until the licence files (`LICENSE`, `LICENSE-docs`, `LICENSE-sa`, `LICENSES.md`) are reviewed and merged and the independent audit is clean.

---

## Pre-Tag Verification Gates (Ordered)

- [ ] **1. Standalone Lean 4 builds & axiom audits (`T1` + closed-loop + reading-ceiling):**
  - `python3 lean-modules/verify_ci.py --run-lake` exits `0` (11 Part I foundation modules, 179 theorems, zero `sorry` outside `Challenges/`, exact `Challenges/` parity, axioms restricted strictly to `{propext, Classical.choice, Quot.sound}`).
  - `./lean-closed-loop/ci.sh` exits `0` (5 Part II closed-loop & conservation modules, 196 theorems, zero `sorry` outside `Challenges/`, 196/196 `Challenges/` parity, standard axioms only).
  - `./lean-reading-ceiling/ci.sh` exits `0` (9 Part III reading-ceiling, epistatic-memory & four-point certificate modules, 238 theorems & lemmas — **25 modules / 613 theorems and lemmas total**, zero `sorry` outside `Challenges/`, 238/238 `Challenges/` parity, standard axioms only).
- [ ] **2. Tamper-evident registered record (`T3`):**
  - `python3 build/check_record.py` exits `0` (`registrations/RECORD_HASHES.tsv` intact across all `217` hashed files: `208` for `PREREG00–27` + `9` for `PREREG28`; all 31 indexed rows in `registrations/record_index.tsv` match `registrations/README.md` verbatim).
- [ ] **3. Machine-readable bands contract & ledger (`X1` + `LEDGER.md`):**
  - `python3 build/check_bands.py --check-only` exits `0` (`STATUS.md` and `status.json` fresh; `bands.yaml` SHA-256 recorded for `bands.lock.yaml` pin).
  - `python3 build/check_ledger.py` exits `0` (all Lean modules, axiom logs, 31 empirical rows, referenced paths, and 9 BRF2026 bands verified).
- [ ] **4. Papers ↔ Lean cross-reference audit (`T5`):**
  - `python3 build/check_lean_xref.py` exits `0` and `docs/LEAN_XREF.md` reports zero dangling `[Lean: …]` / `\cert{…}` / `\lean{…}` tags.
- [ ] **5. Manuscripts & PDF integrity:**
  - `python3 paper1/texcheck.py paper1/paper1_vG.tex paper1/paper1_vGh.tex paper1/paper1_v3.tex paper1/addressability_limit_v3.tex paper1/structured-addressability-note_vG.tex paper2/paper2_vG.tex paper2/paper2_v3.tex paper2/paper2_v6.tex paper2/paper2_supplement_v6.tex brf2026/BRF2026_spec_sheet.tex` reports zero environment mismatches, missing refs, missing bibs, or brace imbalances.
  - All compiled PDFs in `build/v3/`, `build/v6/`, `build/Gh/`, `build/Gf/`, and `brf2026/` match `build/v3/V3_HASHES.txt`, `build/v3/V3_RELEASE_HASHES.txt`, `build/v6/V6_HASHES.txt`, and `build/Gf/GF_HASHES.txt`.
  - Human end-to-end read of `paper1/addressability_limit_v3.tex`, `paper2/paper2_v6.tex`, and `paper2/paper2_supplement_v6.tex` completed.
- [ ] **6. Toy-to-real calibration & public-boundary hygiene:**
  - `python3 calibration/run_calibration.py` exits `0` (`5/5 PASS`).
  - `python3 build/check_public_boundary.py` exits `0` (zero private server names, private paths, proprietary serving/billing details, secrets, or D13 third-party data files).
- [ ] **7. Licences & citation sign-off (`T4` / D5):**
  - Human review and merge of `LICENSE`, `LICENSE-docs`, `LICENSE-sa`, `LICENSES.md`, `CITATION.cff`, and `.zenodo.json` (fill in ORCIDs if desired).
- [ ] **8. Frame fingerprint & edition pin:**
  - Confirm `bands.yaml` pins Base Map recipe `sha256:3b92fc2b9f721a26a41633728079694301deb726a0397bbc7fd0a1cfec0a17fa` and datum edition `brf2026_alpha`.
- [ ] **9. Human tag & downstream lockfile handoff (`D10`):**
  - Baseline lock tag `v0.1.0-pre` (`554ded2`, 24 November 2026) is preserved intact; cut unified debut tag (e.g., `git tag -a v0.2.0 -m "Unified debut release: 25 Lean modules (613 theorems), Paper I v3, Paper II v6, PREREG00-28"`).
  - Push tag, cite the tag in both manuscripts and `BRF2026_spec_sheet.tex`, pin the tag + `sha256(bands.yaml)` in the conforming implementation's `bands.lock.yaml`, and mint Zenodo DOI once ready.

---

## Reported Manuscript Audit Items (Logged, Not Silently Edited)

1. **Superseded Zenodo concept DOI reference (Task T4 item 4):**
   - `paper1/paper1_vG.tex:52` and `paper1/paper1_vGh.tex:53` explicitly note that Paper I supersedes concept DOI `10.5281/zenodo.19381557` (*A Geometric State Equation for Information-Generating Hierarchies*). Confirm before Zenodo release whether to retain that historical supersession notice verbatim and link `v0.1.0` as the new versioned record.
2. **Spec sheet human placeholders:**
   - `brf2026/BRF2026_spec_sheet.tex` carries Draft 0.2 open items (archaeal anisotropic kernel calibration, third rate-class alignment test, organelles/viruses excluded) — confirm release edition name and partner institution listing before `v0.1.0`.
3. **Local PREREG00–16 folder import (`D13`):**
   - `registrations/record_index.tsv` flags the 18 early rows (`PREREG00–16`) whose original experiment folders sit outside this repository; run `tools/import_prereg00-16.sh` locally (dry-run first) if importing those folders prior to `v0.1.0`.
4. **Resolved — `[Lean: distinguishable_le_min]` corollary added (`docs/LEAN_XREF.md`):**
   - `ActiveGeometry.Packing.distinguishable_le_min` (2-line corollary of `card_le_packingCount` and `Finset.card_image_le`) was added to `lean-modules/ActiveGeometry/CoarseConverse.lean`, compiled and axiom-checked on `{propext, Classical.choice, Quot.sound}` (`CoarseConverse_axioms.log`), bringing `build/check_lean_xref.py` to **41/41 manuscript tags resolved (0 dangling, exit 0)** across `paper1_vGh.tex` (18) and `paper1_v3.tex` (23). Carry this corollary directly into `Packing.lean` during Task `T2`.
