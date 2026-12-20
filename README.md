# The Addressability Programme (`theory_mono-repo`)

[![CI](https://github.com/sentry-bio/theory_mono-repo/actions/workflows/ci.yml/badge.svg)](https://github.com/sentry-bio/theory_mono-repo/actions/workflows/ci.yml)
[![Release](https://img.shields.io/badge/pre--reg%20lock-v0.1.0--pre-2563eb.svg)](https://github.com/sentry-bio/theory_mono-repo/releases/tag/v0.1.0-pre)
[![Lean 4](https://img.shields.io/badge/Lean%204-25%20modules%20%C2%B7%20613%20theorems%20%C2%B7%200%20sorry-047857.svg)](LEDGER.md)
[![Licences](https://img.shields.io/badge/licences-MIT%20%2F%20CC--BY--4.0%20%2F%20CC--BY--SA--4.0-59636e.svg)](LICENSES.md)

A self-copying branching system faces a permanent tension between **staying coherent in the present** and **remaining legible about its past**. This repository is the canonical public record of the resulting conservation theory — uniting a **purely mathematical Lean 4 core** (`25` modules, `613` compiled theorems and lemmas across `lean-modules/`, `lean-closed-loop/`, and `lean-reading-ceiling/`, `0` `sorry`, standard axioms only), an **immutable pre-registered empirical audit** (`PREREG00–27`, `31` scored verdict rows across `208` locked files, plus `PREREG28` on unseen GTDB R232 genomes bringing `RECORD_HASHES.tsv` to `217` hashed files), a **biological domain dictionary** mapping the mathematics onto evolutionary history, and a **downstream open metrology standard** (`BRF2026`).

Everything here carries one of five evidentiary kinds (`Proved`, `Registered`, `Measured, not registered`, `Stated`, `Engineered`), enforced automatically by CI and audited in [`LEDGER.md`](LEDGER.md). Nothing else ships.

**Authors.** Rohit Fenn and Amit Fenn (Sentry Bio, Inc., USA). Immutable empirical lock tag [`v0.1.0-pre`](https://github.com/sentry-bio/theory_mono-repo/releases/tag/v0.1.0-pre) (24 November 2026); closed-loop mathematical extension & debut manuscripts — Paper I v3 / Paper II v6 (December 2026).

![The Addressability Programme — Graphical Abstract](figures/graphical_abstract.png)

---

## Start here by role

| Who you are | First 20 minutes | Full verification |
|---|---|---|
| **Mathematician / Lean 4 auditor** | Read [Paper I v3 (`addressability_limit_v3.pdf`)](build/v3/addressability_limit_v3.pdf) and audit the proof-stripped theorem signatures directly in `Challenges/` (see **The Formal Spine** below) | Run `./lean-modules/ci.sh` (`179`), `./lean-closed-loop/ci.sh` (`196`), and `./lean-reading-ceiling/ci.sh` (`238`) — **613 proved theorems & lemmas, `0 sorry`, `{propext, Classical.choice, Quot.sound}` only** |
| **Biologist / Empirical reviewer** | Read [Paper II v6 (`paper2_evolution_as_active_geometry_v6.pdf`)](build/v6/paper2_evolution_as_active_geometry_v6.pdf), [Supplement S1 (`paper2_supplement_registered_record.pdf`)](build/v6/paper2_supplement_registered_record.pdf), and [`docs/BIOLOGY_DICTIONARY.md`](docs/BIOLOGY_DICTIONARY.md) | Inspect [`LEDGER.md`](LEDGER.md) Part II (`31` verbatim pre-registered verdicts) and run `python3 calibration/run_calibration.py --plot` (zero downloads) |
| **Implementer / Open metrology engineer** | Read [`brf2026/BRF2026_spec_sheet.pdf`](brf2026/BRF2026_spec_sheet.pdf), [`bands.yaml`](bands.yaml), and [`GOVERNANCE.md`](GOVERNANCE.md) | Pin `bands.yaml` by tag + SHA-256 (`python3 build/check_bands.py --check-only`) and verify all 9 conformance bands |

---

## Architecture: Four Clean Layers

1. **Layer 1 — Pure Mathematical Core (Paper I v3 · `25` Lean 4 Modules / `613` Proved Theorems & Lemmas)**  
   One coarse lower inequality governs every historical medium:
   $$D^{-1}\,d_S(u, v) - K \;\le\; d_M(\mathrm{addr}\,u, \mathrm{addr}\,v).$$
   Between sisters this demands **identity**; between deep cousins it demands **genealogy**. Combining the upper geometric packing ceiling ($\beta \le C_{\mathcal A} \le c\,h_{\mathrm{pack}}$, attained in hyperbolic $\mathbb H^n_\kappa$ and every rank-one symmetric space of noncompact type, Theorems 4.3 & 4.7) with the lower kinetic forgetting bound ($2\rho < \beta$) yields **The Addressability Corridor**:
   $$2\rho \;<\; \beta \;\le\; C_{\mathcal A}(M, c) \;\le\; c\,h_{\mathrm{pack}}(M).$$
   On fixed finite tapes, heterogeneous forgetting rates lift readable depth from $\ln L$ to a power law bounded universally by $O(\tau\sqrt{L})$ across *every* reader under equal-input substitution via the harmonic-mean alphabet ceiling $(\tau/t)^2\sum_{i<j}\frac{2\pi_i\pi_j}{\pi_i+\pi_j} \le \frac{q-1}{2}(\tau/t)^2$ (Theorem 5.11), every pairwise contrast coordinate obeys $t^2 I = \tau^2 F^4(\ln F)^2$ with a strict Pareto frontier on $[e^{-1/2}, 1]$ (Proposition 5.9), and clade averaging reads a diversified clade no better than one tip $h/(b-1)$ below its root (Proposition 5.13).

2. **Layer 2 — Domain Dictionary & Master Ledger ([`LEDGER.md`](LEDGER.md) · [`docs/BIOLOGY_DICTIONARY.md`](docs/BIOLOGY_DICTIONARY.md))**  
   Maps the unmodified pure-math theorems onto evolutionary biology (and, in [`docs/PAPER_III_BLUEPRINT.md`](docs/PAPER_III_BLUEPRINT.md), onto future synthetic-recorder and continual-learning falsification tests) without mixing formal proof with empirical testing.

3. **Layer 3 — Evolutionary Biology & Immutable Pre-Registered Record (Paper II v6 · `PREREG00–28`)**  
   Across `31` scored pre-registered empirical verdicts (`registrations/record_index.tsv`, Supplement S1), DNA sequence never runs out of room ($\eta \ll 1$); heredity is an uncoded record constrained by the clock and the reader. Paper II v6 organizes the observable-distance curve across both edges of the readable tree of life: epistatically coupled purifying-selection slow clocks ($\rho(s) = \rho_0\,\frac{2N_e s}{e^{2N_e s}-1}$, post-mutation reversion $< 1/2$, rescued from Hill–Robertson erosion by modular recombination $N_e = N_0 e^{-\kappa_0\mu\ell_b}$, whereas isolated fixed-preference sites collapse to $O(\ln L)$ for every reader; §2.1) and homology-gated mismatch-repair speciation ($d_0 < 18.75\%$, measured tolerances $1.7\text{–}2.4\%$ placing boundary onset at $97.5\text{–}98.3\%$ ANI on a variational double-well landscape $U(d)$ with unique Maxwell coexistence $r_{\mathrm{Maxwell}}$; §2.2).

4. **Layer 4 — Downstream Open Metrology (`brf2026/` · [`bands.yaml`](bands.yaml))**  
   A sovereign-offline reference standard that turns the theory's measured horizons into a calibrated refusal gate. Strictly downstream of Layers 1–3.

---

## The Formal Spine: Four Mathematical Engines across 25 Modules (`613` Theorems & Lemmas)

Proving real analysis, Markov-chain, and metric-space theorems from first principles in Lean 4 without `sorry` requires ~25 supporting lemmas per headline theorem (`613` compiled theorem and lemma declarations across `25` modules, audited in [`docs/LEAN_XREF.md`](docs/LEAN_XREF.md)). **Human reviewers do not need to read proof tactics** — Lean's kernel and `AxiomCheck.lean` already certify every proof step on `{propext, Classical.choice, Quot.sound}`. To audit the trusted specification (definitions + theorem statements, zero vacuous hypotheses), inspect the proof-stripped twin files in [`lean-modules/Challenges/`](lean-modules/Challenges/), [`lean-closed-loop/Challenges/`](lean-closed-loop/Challenges/), and [`lean-reading-ceiling/Challenges/`](lean-reading-ceiling/Challenges/).

Every result across all three packages is generated by **four elementary mathematical engines**:

### Engine I — Coarse Metric Pigeonhole *(Space, Admissibility & Crowding)*
*Covering $\bar B(o, r)$ by $\varepsilon'$-balls around a maximal separated net caps fiber size under $D^{-1}d_S - K \le d_M$.*
1. **Addressability ceiling & exact block converse** ($\beta \le C_{\mathrm{block}} = c\,h_{\mathrm{pack}}$) — upstream kernel `Packing.lean`, `Constrained.lean` (**Paper I §2**)
2. **Finite-depth min form, compositional collapse & trait-room crowding** ($N_\varepsilon \le \min(|S_t|, P(A_t,\varepsilon))$; $(L+2)^{q^k}$ vs. $q^L$; $C(1+ct)^m < e^{\beta t}$) — [`Challenges/Heredity.lean`](lean-modules/Challenges/Heredity.lean), [`Challenges/ClosedLoop.lean`](lean-closed-loop/Challenges/ClosedLoop.lean) (**Paper I §§2, 5.3; Paper II §§2.3–2.4, App. A**)
3. **Coarse relational converse & bounded-geometry scale invariance** ($C_{\mathrm{rel}} \le c\inf_{\varepsilon'>0} h_{\mathrm{pack}}(\varepsilon')$) — [`Challenges/CoarseConverse.lean`](lean-modules/Challenges/CoarseConverse.lean) (**Paper I §3.1**)
4. **Sharp four-rung separation on the Balloon** ($C_{\mathrm{rel}}(\mathcal B) = 0 < \log 2 = C_{\mathrm{Stable\,0\wedge Causal\,3}}(\mathcal B) = C_{\mathrm{block}}(\mathcal B)$) — [`Challenges/BalloonCapacity.lean`](lean-modules/Challenges/BalloonCapacity.lean), [`Challenges/Persistent.lean`](lean-modules/Challenges/Persistent.lean), [`Challenges/CausalSeparation.lean`](lean-modules/Challenges/CausalSeparation.lean) (**Paper I §§2.4, 3.2**)
5. **Clock-ULF universality, exact-saturation rigidity & concentric-shell scale invariance** ($C_{\text{clock-ULF}} = c\,h_{\mathrm{pack}}$; maximal separated net $\implies$ quasi-isometry; $S_\kappa(R) \to \pi/2 \iff \kappa = (\eta_{\mathrm{rep}} h_{\mathrm{eff}}\ln 2 / (n-1))^2$) — [`Challenges/ClockUniversality.lean`](lean-modules/Challenges/ClockUniversality.lean), [`Challenges/Rigidity.lean`](lean-modules/Challenges/Rigidity.lean), [`Challenges/ConservationLaw.lean`](lean-closed-loop/Challenges/ConservationLaw.lean) §5 (**Paper I §§3.3–3.4, Prop. 6.2**)
6. **Five-factor audit chain & CLT Kesten–Stigum corridor** ($\eta = \prod_{i=1}^5 \eta_i \le 1$; $\varepsilon^{-1}e^{(\beta-2\rho)t/2}$ across $2\rho < \beta \le C_{\mathcal A}$) — [`Challenges/AuditFactors.lean`](lean-modules/Challenges/AuditFactors.lean), [`Challenges/Window.lean`](lean-modules/Challenges/Window.lean), [`Challenges/RateTail.lean`](lean-modules/Challenges/RateTail.lean) (**Paper I §§4.3, 5; Paper II §§2.3–2.4, 2.6, App. A**)

### Engine II — The Exponential-Attenuation Kernel $k_p(u) = u^p e^{-u}$ *(Time, Pareto State Equation & Rate Tails)*
*One single-peaked curve ($u e^{-u} \le e^{-1}$ at $u = 1$) governs per-site contrast, its retention re-parameterization $F = e^{-u}$, geometric octave sums, and Laplace integrals.*
7. **Pairwise contrast–retention identity & strict Pareto frontier** ($t^2 I = \tau^2 F^4(\ln F)^2$, peaking uniquely at $F^* = e^{-1/2}$ and strictly decreasing on $[e^{-1/2}, 1]$) — [`Challenges/ConservationLaw.lean`](lean-closed-loop/Challenges/ConservationLaw.lean) §3 (**Paper I Prop. 5.9; Paper II §2.1, App. A**)
8. **Minimax $\sqrt{L}$ fixed-$\tau$ contrast ceiling & room–clock crossover $L_{\mathrm{cross}}$** ($t \le \frac{\tau}{2ez_0}\sqrt{L}$ across *all* independent rate vectors) — [`Challenges/MultiRateRecorder.lean`](lean-closed-loop/Challenges/MultiRateRecorder.lean) (**Paper I Thm. 5.6; Paper II §2.1, §3, App. A**)
9. **Constructive geometric octave array & proportional-branch invariance** ($\Theta(\sqrt{L/\log L})$ at fixed $\tau$; depth-independent signal across exponential range when $\tau = \theta t$) — [`Challenges/MultiRateRecorder.lean`](lean-closed-loop/Challenges/MultiRateRecorder.lean) (**Paper I Thm. 5.6; Paper II §2.1, §3, App. A**)
10. **Universal `ExpSuppressedFilter` Laplace envelope** (two-sided $t^{-p}(\mu t)^{-\alpha}$ bounds and $0 < \frac{1}{2(\alpha+1)} < \frac{1}{\alpha+2} < \frac{1}{2}$ for *any* monotone filter $c_1 e^{-x} \le \varphi(x) \le c_2(1+x)e^{-x}$) — [`Challenges/SelectionRateTail.lean`](lean-closed-loop/Challenges/SelectionRateTail.lean) (**Paper I Rem. 5.5**)
11. **Kimura purifying-selection & Arrhenius consolidation instances** ($0 < \frac{N_e\bar s}{1+2N_e\bar s} < \frac{2N_e\bar s}{1+4N_e\bar s} < \frac{1}{2}$ and exact exponent identity $2N_e\bar s \leftrightarrow \Delta\bar E/(k_B T)$) — [`Challenges/SelectionRateTail.lean`](lean-closed-loop/Challenges/SelectionRateTail.lean) (**Paper I Rem. 5.5; Paper II §2.1, §3, App. A**)

### Engine III — 1-D Gradient-Flow Cusp & Modular Coupling $\dot d = -U'(d)$ *(Cohesion, Maxwell Coexistence & Scale Rescue)*
*Part II forms a single-apex DAG (`{RelationalFreeze, SelectionRateTail, MultiRateRecorder} → ClosedLoop → ConservationLaw`) coupling homology-gated exchange to deep-time selection.*
12. **Sharp reader-tolerance ceiling & double-well bifurcation** (single well for $d_0 \ge \gamma_q/4$; strict double well with $\Delta U_{\mathrm{fwd}}, \Delta U_{\mathrm{rev}} > 0$ iff $0 < d_0 < \gamma_q/4$, i.e. $3/16 = 18.75\%$ on DNA) — [`Challenges/RelationalFreeze.lean`](lean-closed-loop/Challenges/RelationalFreeze.lean), [`Challenges/ConservationLaw.lean`](lean-closed-loop/Challenges/ConservationLaw.lean) §1 (**Paper II §2.2, App. A**)
13. **Zero-Lipschitz continuous-time basin invariance** (forward trapping and finite-time capture on either side of $d_+$, plus Pamilo–Nei concordance $1-\frac{2}{3}e^{-T} \to 1$) — [`Challenges/RelationalFreeze.lean`](lean-closed-loop/Challenges/RelationalFreeze.lean) (**Paper II §2.2, App. A**)
14. **Variational comparative statics** (raising $r_0$ shrinks $d_-$, lowers Freeze ANI $1-d_+$, deepens $\Delta U_{\mathrm{fwd}}$, lowers $\Delta U_{\mathrm{rev}}$, and tilts $U(d_{\mathrm{tree}})-U(d_-)$ upward) — [`Challenges/RelationalFreeze.lean`](lean-closed-loop/Challenges/RelationalFreeze.lean), [`Challenges/ConservationLaw.lean`](lean-closed-loop/Challenges/ConservationLaw.lean) §1 (**Paper II §2.2, §3 Test 3, App. A**)
15. **Unique Maxwell phase-coexistence theorem** (unique $r_{\mathrm{Maxwell}} \in (2\mu/h_{\max}, 2\mu/h_{\min})$ with $U(d_-) = U(d_{\mathrm{tree}})$, separating metastable from globally stable species; Kramers escape monotonicity) — [`Challenges/ConservationLaw.lean`](lean-closed-loop/Challenges/ConservationLaw.lean) §§1–2 (**Paper II §2.2, App. A**)
16. **Modular linkage-block rescue** ($n_b = L/\ell_b$ cancels $L$ in background selection, $N_e = N_0 e^{-\kappa_0\mu\ell_b}$, preserving $0 < \gamma_{\mathrm{unwt}} < \gamma_{\mathrm{wt}} < 1/2$ as $L \to \infty$, whereas fixed $n_b$ collapses to $0$) — [`Challenges/ConservationLaw.lean`](lean-closed-loop/Challenges/ConservationLaw.lean) §2 (**Paper II §2.1, §3 Test 6, App. A**)
17. **Four-boundary organ collapse & three-organ joint viability** (breaking any one of $\mu > 0$, $\bar s > 0$, $r_0 > 0$ with $n_b = L/\ell_b$, or $0 < d_0 < \gamma_q/4$ collapses present coherence or historical legibility; all five invariants hold simultaneously inside the interior for every $L > 0$) — [`Challenges/ConservationLaw.lean`](lean-closed-loop/Challenges/ConservationLaw.lean) §4 (**Paper II §2.6, App. A**)
18. **Concentric-shell scale-invariance equivalence** ($S_\kappa(R) = \sinh(\sqrt{\kappa}R)\sin(\pi e^{-\gamma R}) \to L \in (0,\infty) \iff \kappa = \gamma^2$, locking to $\pi/2$) — [`Challenges/ConservationLaw.lean`](lean-closed-loop/Challenges/ConservationLaw.lean) §5 (**Paper I Prop. 6.2**)

### Engine IV — Every-Reader Testing Converses, Epistatic Markov Chains & Self-Normalized Certificates *(Part III: `lean-reading-ceiling/`)*
*Closes the reader-independence, single-site vs. coupled-pair memory, dense-clade sampling, and distribution-free family-certification bounds.*
19. **Every-reader equal-input harmonic ceiling & symmetric $q$-letter closed form** ($D_{\mathrm{KL}}(P_1\|P_2) \le (\tau/t)^2\sum_{i<j}\frac{2\pi_i\pi_j}{\pi_i+\pi_j} \le \frac{q-1}{2}(\tau/t)^2$, proving no reconstruction method beats $O(\tau\sqrt{L})$ on independent equal-input sites and quantifying the state-space conservation tax) — [`Challenges/EqualInput.lean`](lean-reading-ceiling/Challenges/EqualInput.lean), [`Challenges/QLetter.lean`](lean-reading-ceiling/Challenges/QLetter.lean), [`Challenges/ReadingCeiling.lean`](lean-reading-ceiling/Challenges/ReadingCeiling.lean) (**Paper I Thm. 5.11; Paper II §2.1, App. A**)
20. **Noisy-reader optimum & infinite-clade root weld** (interior retention optimum $e^{-u^*}\in(e^{-1/2},1)$ interpolating continuously from likelihood toward pairwise contrast; averaging an arbitrarily old clade above $\beta > 2\rho$ reads no better than one tip $h/(b-1)$ below its root) — [`Challenges/NoisyReader.lean`](lean-reading-ceiling/Challenges/NoisyReader.lean), [`Challenges/CladeWeld.lean`](lean-reading-ceiling/Challenges/CladeWeld.lean), [`Challenges/RoomReadingBranching.lean`](lean-reading-ceiling/Challenges/RoomReadingBranching.lean) (**Paper I Props. 5.12–5.13; Paper II §§2.1, 2.4, App. A**)
21. **Fixed-preference $O(\ln L)$ trap vs. epistatic pair slow clock & reversion dichotomy** ($K(d)+K(-d)\ge 2$ forces total-variation forgetting $\le 2e^{-2mt}$ and caps *every* reader at $O(\ln L)$ even under time-varying preferences, whereas a coupled 2-site pair slows forgetting exponentially to $\rho(x)=2\mu x/(e^x-1)$ with post-mutation reversion strictly $< 1/2$) — [`Challenges/Memory.lean`](lean-reading-ceiling/Challenges/Memory.lean), [`Challenges/MemoryDepth.lean`](lean-reading-ceiling/Challenges/MemoryDepth.lean) (**Paper II §2.1, Fig. 2, §3 Tests 1 & 7, App. A**)
22. **Distribution-free self-normalized four-point certificate & 2nd-order rate-bias cancellation** ($P(S>0 \wedge S^2/(2V)\ge c) \le e^{-c}$ across arbitrary dependent marker-group votes, invariant to intragenic linkage and immune to first-order sister rate inequality) — [`Challenges/Certificate.lean`](lean-reading-ceiling/Challenges/Certificate.lean) (**[`LEDGER.md`](LEDGER.md) `F23`; `DRAFT_PREREG34`**)

> **Quick filter for Paper I (pure-math) reviewers:** Paper I v3 indexes `66` declaration tags in Appendix A Table 3 (`70` `\lean{}` entries total) covering **Engines I, II & IV** (`lean-modules/Challenges/*`, `MultiRateRecorder.lean`, `ExpSuppressedFilter` in `SelectionRateTail.lean`, §§3, 5 of `ConservationLaw.lean`, and `EqualInput.lean` / `QLetter.lean` / `NoisyReader.lean` / `CladeWeld.lean` / `RoomReadingBranching.lean`), plus cited hyperbolic and rank-one symmetric-space equality (Theorems 4.3 & 4.7). Sections 2–4 & 6 form a self-contained metric-geometry paper independent of §5 (Noisy registers). **Engine III** (#12–17) and `Memory.lean`/`MemoryDepth.lean` (#21) belong to Paper II v6's evolutionary dynamics and need not be read to audit Paper I.

---

## Canonical Manuscripts & Documents

| Document | Scope | Evidentiary Standard | Canonical PDF | Source |
|---|---|---|---|---|
| **Paper I (v3)**, *The Addressability Limit: Capacity Bounds for Recording Branching Histories in Metric Spaces* | Pure metric geometry & information theory: packing converse, four-rung admissibility ladder, balloon separation, clock-ULF universality, hyperbolic & rank-one symmetric-space equality (Theorems 4.3, 4.7), rigidity, noisy-register window, rate-tail hierarchy, minimax $\sqrt{L}$ multi-rate ceiling & crossover $L_{\mathrm{cross}}$, contrast–retention identity $t^2 I = \tau^2 F^4(\ln F)^2$, every-reader equal-input harmonic ceiling, noisy-reader & clade-averaging bounds, Addressability Corridor, concentric-shell scale invariance | Unconditional theorems; all Lean references in Appendix A Table 3 verified (`70/70` tags resolved) | [`addressability_limit_v3.pdf`](build/v3/addressability_limit_v3.pdf) | [`paper1/addressability_limit_v3.tex`](paper1/addressability_limit_v3.tex) |
| **Paper II (v6 / bioRxiv v3)**, *What Keeps the Tree of Life Readable: Evolution as Active Recording Geometry* (+ **Supplement S1**) | Proposal & empirical audit around the observable-distance curve: epistatically coupled slow-clock relay vs. fixed-preference $O(\ln L)$ trap & modular linkage rescue (§2.1), mismatch-repair speciation cusp ($97.5\text{–}98.3\%$ consistency onset & paired core-vs.-boundary prediction, §2.2), polynomial trait-room crowding conjecture (§2.3), clade-averaging & rate-weighted readers across `83,197` genomes (§2.4), block-structured horizontal-mixing failure diagnostic (§2.5), active recording geometry (Box 1, §2.6), eight falsifiable tests (§3, Table 2), Appendix A audit map (Table 3), and Supplement S1 (`31` verbatim `PREREG00–27` verdicts) | `31` frozen registrations (`Supplement S1`) + machine-checked Lean certificates in Table 3 (prospective biological predictions kept strictly distinct in Table 2) | [`paper2_evolution_as_active_geometry_v6.pdf`](build/v6/paper2_evolution_as_active_geometry_v6.pdf) · [`paper2_supplement_registered_record.pdf`](build/v6/paper2_supplement_registered_record.pdf) | [`paper2/paper2_v6.tex`](paper2/paper2_v6.tex) · [`paper2/paper2_supplement_v6.tex`](paper2/paper2_supplement_v6.tex) |
| **Biology Dictionary** | Three-tier modular architecture & exact pure-math ↔ evolutionary-biology mapping across all `25` Lean modules (`613` theorems & lemmas) | Cross-linked to `LEDGER.md` (`F01`–`F23`) | — | [`docs/BIOLOGY_DICTIONARY.md`](docs/BIOLOGY_DICTIONARY.md) |
| **The Structured Note** | Compact mathematical brief for independent review of the core foundations | Theorems with Lean status per row | [`structured-addressability-note_vGf.pdf`](build/Gf/structured-addressability-note_vGf.pdf) | [`paper1/structured-addressability-note_vG.tex`](paper1/structured-addressability-note_vG.tex) |
| **BRF2026 Specification Sheet** (Draft 0.2) | Downstream open metrology datum (`bands.yaml` nine-band contract & falsifiers) | Inherits standards above | [`BRF2026_spec_sheet.pdf`](brf2026/BRF2026_spec_sheet.pdf) | [`brf2026/BRF2026_spec_sheet.tex`](brf2026/BRF2026_spec_sheet.tex) |

*Archival builds:* The `v0.1.0-pre` release-candidate lock (`build/v3/paper1_addressability_limit_v3.pdf`, `build/v3/paper2_evolution_as_active_geometry_v3.pdf`, `V3_HASHES.txt`) and earlier `vGf`/`vGh` checkpoints (`build/Gf/`, `build/Gh/`) remain preserved intact alongside the canonical debut manifests (`V3_RELEASE_HASHES.txt`, `V6_HASHES.txt`).

---

## Map of the Repository

```text
README.md              Entry point, 4-Engine / 22-Theorem formal spine, four-layer overview, and audit commands
LEDGER.md              Master Epistemic Ledger: formal core (F01–F23, 613 theorems & lemmas) + 31 empirical rows + BRF2026
CLAUDE.md              Governance invariants, five evidentiary kinds, and contract rules
GOVERNANCE.md          Open metrology, sovereign-offline computability, geo-privacy & CARE principles
bands.yaml             Machine-readable nine-band BRF2026 contract pinned by tag + SHA-256
STATUS.md              Computed five-rung status ladder (generated by build/check_bands.py; JSON twin in status.json)
LICENSES.md            Directory-by-directory licence map (MIT, CC BY 4.0, CC BY-SA 4.0) + CITATION.cff

paper1/                Paper I sources (canonical addressability_limit_v3.tex; v0.1.0-pre paper1_v3.tex; archival vG/vGh; Structured Note; texcheck.py)
paper2/                Paper II sources (canonical paper2_v6.tex + Supplement S1 paper2_supplement_v6.tex; v0.1.0-pre paper2_v3.tex; archival vG)
build/                 Compiled PDFs & SHA-256 manifests (v3/, v6/, archival Gf/Gh/) + automated auditors:
                       check_ledger.py, check_bands.py, check_record.py, check_lean_xref.py, check_public_boundary.py

lean-modules/          Part I Lean 4 foundations (11 modules, 179 theorems, 0 sorry, Challenges/ twins, axcheck/, DECL_INDEX.json)
lean-closed-loop/      Part II Lean 4 single-apex DAG (5 modules, 196 theorems, 0 sorry, Challenges/ twins, axcheck/, DECL_INDEX.json)
lean-reading-ceiling/  Part III Lean 4 reading ceilings, epistatic memory & 4-point certificate (9 modules, 238 theorems & lemmas, Challenges/ twins, axcheck/, DECL_INDEX.json)

registrations/         Immutable pre-registered record: PREREG00–27 (31 indexed rows) + PREREG28, RECORD_HASHES.tsv (217 files), record_index.tsv, drafts/DRAFT_PREREG34
experiments/           Frozen scripts, run logs, and results from PREREG17 through PREREG28
docs/                  BIOLOGY_DICTIONARY.md, LEAN_XREF.md, PAPER_III_BLUEPRINT.md, RELEASE_CHECKLIST.md
brf2026/               Downstream BRF2026 datum specification sheet (Draft 0.2)
calibration/           5-minute Toy-to-Real Calibration Harness (zero-download verification)
guide/                 Self-contained interactive field guide (`guide/index.html`)
figures/               Graphical abstract + vector figure generation scripts (`make_p2_distance_curve.py`, `make_p2_theory_figures.py`, `make_v4_figures.py`)
```

---

## Building and Verification

- **Lean 4 (Full 613-theorem mathematical core across 25 modules):**
  - Part I Foundations (`11` modules, `179` theorems): `./lean-modules/ci.sh` and `python3 lean-modules/verify_ci.py [--run-lake]`
  - Part II Closed-Loop Dynamics & Conservation Law (`5` modules, `196` theorems): `./lean-closed-loop/ci.sh` and `python3 lean-closed-loop/check_sorry.py`
  - Part III Reading Ceilings, Epistatic Memory & Four-Point Certificate (`9` modules, `238` theorems & lemmas): `./lean-reading-ceiling/ci.sh` and `python3 lean-reading-ceiling/check_sorry.py`
  - All three packages pin identical Lean `4.34.0-rc1` and Mathlib `51c80a99cdb5`, zero `sorry` outside `Challenges/`, exact `Challenges/` theorem parity, and standard axioms `{propext, Classical.choice, Quot.sound}` only.
- **Ledger, contract, record integrity, cross-references & public boundary:**
  ```bash
  python3 build/check_ledger.py
  python3 build/check_bands.py --check-only
  python3 build/check_record.py
  python3 build/check_lean_xref.py --check-only
  python3 build/check_public_boundary.py
  python3 paper1/texcheck.py paper1/addressability_limit_v3.tex paper2/paper2_v6.tex paper2/paper2_supplement_v6.tex brf2026/BRF2026_spec_sheet.tex
  python3 calibration/run_calibration.py
  ```
- **Manuscripts:** Compile with Tectonic 0.15 (`tectonic -X compile paper1/addressability_limit_v3.tex --outdir build/v3`, `tectonic -X compile paper2/paper2_v6.tex --outdir build/v6`, and `tectonic -X compile paper2/paper2_supplement_v6.tex --outdir build/v6`).

## Data Not in This Repository

Public datasets are fetched by experiment scripts and not redistributed here: GTDB (`r220`/`r226`/`r232`, CC BY-SA 4.0), NCBI RefSeq mitochondrial genomes (public domain), KEGG pathway profiles, and intMEMOIR processed data. Compiled binaries (`IQ-TREE 2.4.0`) and derived alignments are excluded; every experiment's `run.log` carries exact SHA-256 hashes. See [`experiments/README.md`](experiments/README.md).
