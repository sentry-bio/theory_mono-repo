<!-- Generated deterministically by build/check_bands.py from bands.yaml. Do not edit by hand. -->

# BRF2026 Band Status Ladder

- **Updated:** `2026-11-24`
- **Target theory release:** `v0.1.0-pre`
- **Datum edition:** `brf2026_alpha`
- **Base map recipe:** `sha256:3b92fc2b9f721a26a41633728079694301deb726a0397bbc7fd0a1cfec0a17fa`
- **`bands.yaml` SHA-256:** `942fdfb8a63c67c2781b969b4fc50072bfe9a8220e319a8669101b431c05441e`
- **Implementation lockfile reconciled:** `no (theory-side rungs only; pass --lockfile bands.lock.yaml to complete implementation rungs)`

A band's public claim level is the **lowest rung reached** across the five-rung ladder (`licensed` → `measured` → `read` → `conformant` → `tested_on_data`).

| Band | Licensing kind | Measurement kind | Licensed | Measured | Read | Conformant | Tested on data | Falsifier | Claim level |
|---|---|---|---|---|---|---|---|---|---|
| **Base map** | Proved | Registered | `reached` | `partial` | `awaiting_lockfile` | `awaiting_lockfile` | `awaiting_lockfile` | `run` | **`licensed`** |
| **Containment** | Proved | Measured, not registered | `reached` | `unregistered` | `awaiting_lockfile` | `awaiting_lockfile` | `awaiting_lockfile` | `not_yet_run` | **`licensed`** |
| **Backbone** | Stated | Measured, not registered | `stated_only` | `unregistered` | `awaiting_lockfile` | `awaiting_lockfile` | `awaiting_lockfile` | `not_yet_run` | **`unlicensed`** |
| **Witness** | Stated | Registered | `stated_only` | `reached` | `awaiting_lockfile` | `awaiting_lockfile` | `awaiting_lockfile` | `registered` | **`unlicensed`** |
| **Sextant** | Proved | Registered | `reached` | `partial` | `awaiting_lockfile` | `awaiting_lockfile` | `awaiting_lockfile` | `run` | **`licensed`** |
| **Conformal gate** | Proved | Registered | `reached` | `partial` | `awaiting_lockfile` | `awaiting_lockfile` | `awaiting_lockfile` | `not_yet_run` | **`licensed`** |
| **Novelty** | Proved | Measured, not registered | `reached` | `unregistered` | `awaiting_lockfile` | `awaiting_lockfile` | `awaiting_lockfile` | `not_yet_run` | **`licensed`** |
| **Chimera** | Stated | Registered | `stated_only` | `reached` | `awaiting_lockfile` | `awaiting_lockfile` | `awaiting_lockfile` | `registered` | **`unlicensed`** |
| **Audit** | Proved | Registered | `reached` | `partial` | `awaiting_lockfile` | `awaiting_lockfile` | `awaiting_lockfile` | `run` | **`licensed`** |

## Exact Measurement Notes & Open Items

- **Base map:** PREREG26 A1 passed all 4 clauses (t_0.75 = 0.105, rho = -0.929, n = 1,846), raw LOO centroids 0.85-0.92 through t = 1.45 in both domains; PREREG21 HORIZON READ in bacteria / FAIL in archaea; PREREG17 NOT PREDICTED on length-ratio band. *Open items:* O-E3: Calibrate anisotropic family kernel for Archaea (2x lower effective rank: 33.2 vs 67.3) with nested validation.
- **Containment:** No ledger row yet; datum validation only (Measured, not registered). *Open items:* Register blind GTDB r232 replication to promote from Measured, not registered to Registered.
- **Backbone:** No ledger row yet; chart runs only (Measured, not registered). *Open items:* O-M3: Formalize Skenderi hyperbolic equality in Lean 4; Register hyperbolic chart replication in the ledger.
- **Witness:** PREREG19b: BLOCK DISCRIMINATOR WORKS (mixing 94-100% blocked, heterotachy 4-6%). *Open items:* None.
- **Sextant:** PREREG22: LAW CONFIRMED IN SIMULATION (V1-V5 passed); PREREG23/23b: NOT SUPPORTED AS REGISTERED on real alignments (short-edge floor 0.19->0.09; finite-L prediction within 0.025 at L<=512). *Open items:* O-E1: Third rate-class test on real alignments free of short-internal-edge floor (Paper II §7.2).
- **Conformal gate:** PREREG18: S1 CERTIFIED POLYNOMIAL on v3.5's own sample; S2 indeterminate. *Open items:* Production conformal gate reader to be implemented and tested in conforming implementation.
- **Novelty:** No ledger row yet; base map novelty medians only (Measured, not registered). *Open items:* Register novelty distance saturation test on unseen GTDB r232 strata.
- **Chimera:** PREREG19b: BLOCK DISCRIMINATOR WORKS (mixing 94-100% blocked, heterotachy 4-6%). *Open items:* None.
- **Audit:** PREREG20: recorder CLOSURE LOCATED, Atlas reported (eta ~ 0.01); PREREG24 pooled MI estimator retired; PREREG25: NOT AS REGISTERED on full rule (W1, W2, W4_ns PASS both splits; null-subtracted MI closes g=1-4, isolating -0.09 g=1 residual). *Open items:* O-E2: Model first-division (g = 1) sister-clade editing kinetics behind the -0.09 LOO residual.
