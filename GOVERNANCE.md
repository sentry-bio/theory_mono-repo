# Open Metrology & Data Sovereignty Governance

This repository (`sentry-bio/theory_mono-repo`) stewards the public mathematical specification, machine-checked Lean 4 proofs, pre-registered empirical ledger, and nine-band contract (`bands.yaml`) for the **Biosphere Reference Frame (BRF)**.

## 1. Metrology Principles

1. **Frozen, Non-Drifting Coordinates:** Primary reference recipes (e.g., Base Map `sha256:3b92fc2b…`) and editioned datum trees (`BRF2026-alpha`) are immutable once fingerprinted. Subsequent editions publish explicit mathematical transforms inheriting stable addresses without renumbering siblings or reusing deprecated addresses.
2. **Honest Horizons & Explicit Refusal:** Every claimed operating band carries its exact Lean-proved or pre-registered horizon (governed by **The Addressability Corridor**, $2\rho < \beta \le C_{\mathcal{A}}(M,c) \le c\,h_{\mathrm{pack}}(M)$) and an explicit falsifier. Conforming implementations must refuse placements past their verified horizon rather than silently emitting overconfident calls.
3. **Five Evidentiary Kinds:** Public claims are strictly bounded by the lowest reached rung across `Proved`, `Registered`, `Measured, not registered`, `Stated`, and `Engineered`. Inferred ecological or textual metadata is quarantined from DNA-certified coordinates.
4. **Public/Private Firewall:** This specification repository remains permanently free of proprietary model weights, private infrastructure paths, and commercial serving internals (enforced in CI by `build/check_public_boundary.py`).

## 2. Sovereign-Offline Accessibility & Ethical Provenance

A universal coordinate standard for biological diversity carries real responsibilities toward national data sovereignty (Nagoya Protocol, CBD COP16 Digital Sequence Information / Cali Fund) and Indigenous Data Governance (**CARE Principles**: *Collective Benefit, Authority to Control, Responsibility, Ethics*):

- **Sovereign-Offline Computability:** All reference specifications and conforming open-layer readers are designed to run completely offline/air-gapped on modest local hardware, enabling national biodiversity institutes and Indigenous biobanks to address domestic genomic data without exporting raw DNA.
- **Custodian Authority in Provenance Metadata:** Conforming address registries should support optional, non-breaking Access & Benefit Sharing (ABS) and **Local Contexts** Biocultural (BC) / Traditional Knowledge (TK) provenance metadata — distinguishing researcher-placed *Notices* from custodian-controlled *Labels*, which only the relevant community holds authority to apply or update.
- **Coarse Public Geo-Privacy:** Public biogeographic summaries derived from BRF coordinates should default to coarse spatial grids (e.g., `2° × 2°` or country level) and redact fine-grained GPS for threatened taxa, clinical human samples, and community-flagged territories.
- **Multi-Stakeholder Stewardship:** Future edition governance (`BRF2028` onward), including expansion to eukaryotic backbones and pluralistic naming overlays, is intended to incorporate compensated international biodiversity and Indigenous data-governance co-stewards alongside phylogenomicists.
