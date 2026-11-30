# Paper III Blueprint: *Memory as Active Geometry — Engineered & Neural Palimpsests*

**Status:** Design & Pre-Registration Architecture (24 November 2026)  
**Authors:** Rohit Fenn & Amit Fenn (Sentry Bio)  
**Role in the Programme:** Consilience test of the unmodified Addressability Limit and Addressability Corridor on two non-evolutionary substrates.

---

## 1. Scientific Mandate & Epistemic Discipline

Paper I (*The Addressability Limit*) proves an unconditional metric packing converse and four-rung admissibility ladder in any proper metric space:
$$D^{-1}\,d_S(u,v) - K \;\le\; d_M(\mathrm{addr}\,u, \mathrm{addr}\,v) \quad\Longrightarrow\quad \beta \;\le\; C_{\mathcal{A}}(M, c) \;\le\; C_{\mathrm{block}} = c\,h_{\mathrm{pack}}(M).$$
Combined with Paper II's lower Kesten–Stigum erasure bound ($2\rho < \beta$), both walls define **The Addressability Corridor** (`RateTail.lean`):
$$2\rho \;<\; \beta \;\le\; C_{\mathcal{A}}(M, c) \;\le\; c\,h_{\mathrm{pack}}(M).$$
Paper II (*Evolution as Active Geometry*) crosses the derivation-versus-demonstration firewall on natural evolutionary media (genomes, mitogenomes, k-mer atlases, and biological lineage recorders), showing that nature sits far below the right wall ($\eta \approx 0.01$) and is governed instead by the left wall ($2\rho < \beta$) and the slow-tail rate spectrum.

**What Paper III must earn before publication (Whewellian consilience):**  
Paper III ships **only after pre-registered data return**, testing whether the *exact same* unmodified objects imported from Paper I—without a single new fitted parameter or biological assumption—predict capacity, horizon, and forgetting laws in **non-evolutionary historical media** under the same Five Evidentiary Kinds (`Proved`, `Registered`, `Measured, not registered`, `Stated`, `Engineered`) enforced in `LEDGER.md` and `bands.yaml`.

### Hard Scope Boundary (What Paper III Explicitly Excludes)
Paper III is ruthlessly disciplined around **two operational substrates** with unambiguous, measurable $(d_M, \beta, \rho, L)$:
1. **Engineered cellular lineage recorders** (synthetic somatic flight recorders: `intMEMOIR`, CRISPR prime/base-editing tapes, multi-rate molecular clocks).
2. **Continual-learning neural memory manifolds & statistical parameter spaces** (multi-timescale synaptic cascades such as Benna–Fusi models, continual-learning representation trajectories, and Fisher–Rao location-scale statistical manifolds).

**Consciousness and subjective episodic memory are explicitly out of scope** for Paper III. Until both engineered substrates survive the exact same pre-registered falsification gauntlet as Paper II (timestamped registrations hashed in `RECORD_HASHES.tsv`, frozen scripts, explicit `NOT AS REGISTERED` tiles kept visible), broader cognitive interpretations remain deferred.

---

## 2. Clean Integration Seam for Smooth Riemannian Geometry

When smooth Riemannian saturation results (`h_vol = h_eff ln 2`, isotropic state equation `kappa = (h_eff ln 2 / (n - 1))^2`, and Fisher–Rao intrinsic curvature) are folded into the trilogy, they split cleanly along the firewall rather than competing as a parallel theory manuscript:
- **Into Paper I (Smooth Saturation Corollary, strictly downstream of Rigidity):** The coordinate-free volume-entropy identity and anisotropic mixing band sit strictly *after* Paper I's unconditional metric theorems and hyperbolic equality, explicitly tagged with their auxiliary assumptions (`Stated` / Bishop–Gromov + `Proved` algebraic KKT lemmas).
- **Into Paper III (Statistical Manifold Bridge):** The **Fisher–Rao intrinsic geometry** of location-scale families (Gaussian, Laplace, Logistic, Student-$t(8)$, Student-$t(3)$, Cauchy—each verified numerically in `calibration/run_calibration.py` to machine precision $K = -1/c_\sigma$) and active-writing collision dynamics anchor Paper III's bridge from discrete tapes to continuous statistical and neural manifolds.

---

## 3. Substrate A — Engineered Cellular Lineage Recorders

**Starting empirical anchor (`Registered`):** Paper II (`PREREG04–08`, `PREREG20`, `PREREG25`) established that `intMEMOIR` reaches $\eta \approx 0.20$ in states ($\eta_{\mathrm{MI}} = 0.10\text{–}0.16$ within-colony), closes the five-factor audit at generations $g = 3\text{–}4$, and isolates a localized `−0.09` first-division (`g = 1`) sister-clade editing residual.

### Draft Pre-Registration Skeleton (`PREREG28` — DRAFT, Not Yet Active)
1. **Closing the `g = 1` residual (`O-E2`):** Test whether explicit first-division induction/burst kinetics (non-stationary edit rate $\rho(t)$ at $t \in [0, 1]$) eliminates the `-0.09` LOO Hamming residual on held-out `intMEMOIR` colonies without degrading $g = 3\text{–}4$ closure.
2. **Engineered multi-rate tape optimality:** `RateTail.lean` proves $1/(2(a+1)) < 1/(a+2)$: a synthetic recorder engineered with a power-law spectrum of edit rates $p(r) \propto r^{a-1}$ should beat a uniform-rate tape of identical length $L$ at deep divisions by the exact predicted exponent ratio, pushing engineered efficiency from $\eta \approx 1/5$ toward $1/2$.
3. **Explicit Falsifier:** If a multi-rate recorder with measured rate distribution $\mathrm{Gamma}(a, 1)$ fails to outperform a matched uniform-rate tape beyond depth $3a/8$, or if any within-colony information audit factor exceeds $1.0$, the Paper I/II recorder law is falsified on engineered media.

---

## 4. Substrate B — Continual-Learning Neural Memory Manifolds

**Theoretical isomorphism:** A continual-learning network or memory bank encountering a branching stream of tasks at rate $\beta$, while overwriting shared parameters at rate $\rho$ on a finite capacity budget $L$, sits inside the exact same Addressability Corridor ($2\rho < \beta \le \eta\,C_{\mathcal{A}}$):
- **Single-timescale forgetting** (uniform $\rho$) yields a logarithmic retention horizon $t^* \asymp \ln L$.
- **Multi-timescale cascades** (Benna–Fusi synaptic cascades, multi-decay LoRA/EWC banks with slow-tail decay density $p(\rho) \propto \rho^{a-1}$) should exhibit the **unmodified rate-tail horizon law**:
  $$t^*_{\mathrm{unweighted}}(L) \;\asymp\; L^{\frac{1}{2(a+1)}} \quad<\quad t^*_{\mathrm{weighted}}(L) \;\asymp\; L^{\frac{1}{a+2}}.$$
- **Representational curvature test (non-circular):** Hierarchical task trees stored with minimal catastrophic interference in compact embeddings must either satisfy the curvature–forgetting floor $\sqrt{\kappa} > 2\rho/(c(n-1))$ (measured via scaled Gromov $\delta$-hyperbolicity against a dimension-matched Euclidean null) or suffer deterministic crowding collapse.

### Draft Pre-Registration Skeletons (`PREREG29` & `PREREG30` — DRAFT, Not Yet Active)
- **`PREREG29` (Multi-timescale palimpsest law in continual learning):**  
  Train controlled linear/nonlinear associative memory banks and Benna–Fusi cascades on synthetic hierarchical task trees with known $(\beta, \rho, a, L)$. Compare unweighted vs. timescale-weighted readout against the zero-parameter predictions of `RateTail.lean`.  
  *Falsifier:* Measured scaling exponents outside $\pm 15\%$ of $1/(2(a+1))$ and $1/(a+2)$ across two decades of $L$, or weighted readout failing to beat a timescale-shuffled control.
- **`PREREG30` (Curvature–forgetting floor in compact neural embeddings):**  
  Measure independent task-tree growth $\beta$, forgetting rate $\rho$, and static Gromov $\delta$-hyperbolicity / Fisher–Rao curvature across flat Euclidean vs. hyperbolic Lorentz/Poincaré heads—building honestly on the earlier hippocampal probes (`PREREG00`, and `PREREG14`'s global refutation alongside its 18/19 fine-resolution sign law).  
  *Falsifier:* Flat-space compact embeddings preserving deep cousin hierarchy without distortion blow-up $O(2^{D/2}/D)$, or hyperbolic heads failing to extend the deep-cousin horizon once capacity rather than kinetic forgetting binds.

---

## 5. Completion Criteria for Paper III

Paper III ships only when:
1. Every theorem used is either imported unchanged from `LEDGER.md` (`F01`–`F15`) or added as a new `[LEAN]` module with zero `sorry` and standard axioms.
2. `PREREG28`–`PREREG30` are written, dated, and committed before data/runs, hashed into `registrations/RECORD_HASHES.tsv`, scored strictly by registered rules (keeping any `NOT AS REGISTERED` tiles intact), and appended to `LEDGER.md`.
3. A lightweight reproduction module for Paper III is added to `calibration/` so any ML researcher or synthetic biologist can verify the core curves in under 60 seconds.
