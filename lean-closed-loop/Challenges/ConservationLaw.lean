/-
  Conservation Architecture of Self-Reading Media (Closed-Loop Capstone)
  ======================================================================

  Closes the mathematical loop of Active Geometry by proving the variational
  free-energy landscape, Maxwell phase coexistence, multi-locus Kramers escape,
  modular linkage-block rescue, coherence–legibility Pareto state equation, and
  three-organ conservation theorem:

  1. **Variational Quasi-Potential & Maxwell Coexistence (Section 1):**
     * Loop I's divergence ODE `d' = 2μ(1 - d/γ) - r₀ d exp(-d/d₀)` is an exact
       1-D gradient flow `d' = -U'(d)` of the closed-form quasi-potential
       `U(d) = -2μ(d - d²/(2γ)) - r₀ d₀ (d + d₀) exp(-d/d₀)`, with exact
       Lyapunov dissipation `(d/dt) U(d(t)) = -(divDrift(d(t)))² ≤ 0`.
     * In the sharp-reader bistable regime (`0 < d₀ < γ/4`, `h_min < 2μ/r₀ < h_max`),
       `U` forms a strict double-well landscape with strictly positive forward
       speciation barrier `ΔU_fwd = U(d₊) - U(d₋) > 0` and reverse fusion barrier
       `ΔU_rev = U(d₊) - U(d_tree) > 0`, whereas sloppy readers (`d₀ ≥ γ/4`)
       collapse `U` to a single global minimum with zero barrier.
     * Raising recombination `r₀` strictly deepens `ΔU_fwd`, strictly lowers
       `ΔU_rev`, and strictly tilts `U(d_tree) - U(d₋)` upward — yielding a
       **unique Maxwell phase-coexistence rate** `r_Maxwell ∈ (2μ/h_max, 2μ/h_min)`
       where `U(d₋) = U(d_tree)`, separating metastable species (`U(d_tree) < U(d₋)`)
       from globally stable Darwinian species (`U(d₋) < U(d_tree)`).

  2. **Multi-Locus Kramers Escape & Modular Linkage-Block Rescue (Section 2):**
     * Multi-locus Kramers speciation lifetime `τ_spec = A⁻¹ exp(N_e n_b ΔU / σ²)`
       grows strictly exponentially in effective population size `N_e`, recombining
       block count `n_b`, and potential barrier `ΔU_fwd` (and hence in `r₀`), while
       population bottlenecks exponentially accelerate escape across `d₊`.
     * Coupling `n_b` to Loop II's background selection `N_e(L, n_b) = N₀ exp(-κ₀ μ L / n_b)`
       proves the **Modular Linkage-Block Rescue Theorem**: partitioning a genome of
       length `L` into blocks of bounded physical length `ℓ_b` (`n_b = L / ℓ_b`)
       makes `N_e(L, L/ℓ_b) = N₀ exp(-κ₀ μ ℓ_b)` strictly independent of `L`,
       preserving a fixed positive deep-time power-law exponent `γ_wt ∈ (0, 1/2)`
       as `L → ∞` (whereas a single linked block `n_b = 1` collapses to `0`).

  3. **Coherence–Legibility State Equation & Strict Pareto Frontier (Section 3):**
     * Writing present coordinate retention `F = exp(-ρ t) ∈ (0, 1]` and historical
       split Fisher information `I(ρ; t, τ) = ρ² τ² exp(-4 ρ t)` yields the exact
       single-coordinate state equation `t² I = τ² Ψ(F)` with `Ψ(F) = F⁴ (log F)²`.
     * `Ψ(1) = 0` (stasis) and `lim_{F → 0⁺} Ψ(F) = 0` (amnesia); `Ψ` increases
       strictly on `(0, exp(-1/2)]`, attains its unique global maximum `1 / (4 e²)`
       at `F* = exp(-1/2)`, and is **strictly decreasing on `[exp(-1/2), 1]`** —
       an exact Pareto frontier where every gain in present retention costs
       historical legibility and vice versa.

  4. **Three-Organ Conservation Law (Section 4):**
     * Proves both **Four-Boundary Collapse** (deleting or breaking any one of the
       write/erase clock `μ > 0`, selective timescale filter `s̄ > 0`, modular
       recombination `r₀ > 0, n_b = L/ℓ_b`, or sharp similarity gate `0 < d₀ < γ/4`
       collapses present coherence or historical legibility) and **Interior
       Three-Organ Joint Viability** (all five conservation invariants hold
       simultaneously across arbitrarily large tape lengths `L > 0`).
-/
import RelationalFreeze
import SelectionRateTail
import MultiRateRecorder
import ClosedLoop
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Inverse
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FunProp
import Mathlib.Tactic.NormNum

namespace Challenges.ConservationLaw

open Filter Real
open scoped Topology
open ActiveGeometry.RelationalFreeze
open ActiveGeometry.SelectionRateTail
open ActiveGeometry.MultiRateRecorder
open ActiveGeometry.ClosedLoop

/-! ### 1. Variational Free Energy (Quasi-Potential) & Maxwell Phase Coexistence -/

/-- Antiderivative kernel of homology-gated exchange:
    `g(d₀, d) = d₀ (d + d₀) exp(-d / d₀)`, whose derivative in `d` is `-d exp(-d / d₀)`. -/
noncomputable def exchangePotentialKernel (d₀ d : ℝ) : ℝ :=
  d₀ * (d + d₀) * Real.exp (-d / d₀)

/-- **Closed-form variational quasi-potential (free energy)** of Loop I's
    mutation–recombination divergence dynamics:
    `U(d) = -2 μ (d - d² / (2 γ)) - r₀ d₀ (d + d₀) exp(-d / d₀)`. -/
noncomputable def quasiPotential (μ r₀ γ d₀ d : ℝ) : ℝ :=
  -2 * μ * (d - d ^ 2 / (2 * γ)) - r₀ * exchangePotentialKernel d₀ d

/-- Forward speciation free-energy barrier `ΔU_fwd = U(d₊) - U(d₋)` protecting the
    cohesive species star `d₋` against stochastic escape across `d₊`. -/
noncomputable def forwardSpeciationBarrier (μ r₀ γ d₀ dStar dSep : ℝ) : ℝ :=
  quasiPotential μ r₀ γ d₀ dSep - quasiPotential μ r₀ γ d₀ dStar

/-- Reverse fusion free-energy barrier `ΔU_rev = U(d₊) - U(d_tree)` protecting a
    diverged tree branch `d_tree` against re-merging across `d₊`. -/
noncomputable def reverseFusionBarrier (μ r₀ γ d₀ dSep dTree : ℝ) : ℝ :=
  quasiPotential μ r₀ γ d₀ dSep - quasiPotential μ r₀ γ d₀ dTree

theorem exchangePotentialKernel_hasDerivAt {d₀ d : ℝ} (hd₀ : d₀ ≠ 0) :
    HasDerivAt (exchangePotentialKernel d₀) (-d * Real.exp (-d / d₀)) d := by
  sorry

theorem exchangePotentialKernel_continuous (d₀ : ℝ) :
    Continuous (exchangePotentialKernel d₀) := by
  sorry

/-- For `d₀ > 0`, the exchange potential kernel `d₀ (d + d₀) exp(-d / d₀)` is
    strictly decreasing on `[0, ∞)`. -/
theorem exchangePotentialKernel_strictAntiOn {d₀ : ℝ} (hd₀ : 0 < d₀) :
    StrictAntiOn (exchangePotentialKernel d₀) (Set.Ici 0) := by
  sorry

/-- **Exact gradient-flow derivative:** `U'(d) = -divDrift(μ, r₀, γ, d₀, d)`. -/
theorem quasiPotential_hasDerivAt {μ r₀ γ d₀ d : ℝ} (hγ : γ ≠ 0) (hd₀ : d₀ ≠ 0) :
    HasDerivAt (quasiPotential μ r₀ γ d₀) (-divDrift μ r₀ γ d₀ d) d := by
  sorry

/-- Pointwise gradient-flow identity `deriv U(d) = -divDrift(d)`. -/
theorem gradient_flow_identity {μ r₀ γ d₀ d : ℝ} (hγ : γ ≠ 0) (hd₀ : d₀ ≠ 0) :
    deriv (quasiPotential μ r₀ γ d₀) d = -divDrift μ r₀ γ d₀ d := by
  sorry

theorem quasiPotential_continuous (μ r₀ γ d₀ : ℝ) :
    Continuous (quasiPotential μ r₀ γ d₀) := by
  sorry

/-- **Exact Lyapunov dissipation along trajectories:** for any differentiable
    solution `d'(t) = divDrift(d(t))`, `(d/dt) U(d(t)) = -(divDrift(d(t)))²`. -/
theorem quasiPotential_lyapunov_hasDerivAt {μ r₀ γ d₀ t : ℝ} {d : ℝ → ℝ}
    (hγ : γ ≠ 0) (hd₀ : d₀ ≠ 0)
    (hode : HasDerivAt d (divDrift μ r₀ γ d₀ (d t)) t) :
    HasDerivAt (fun u => quasiPotential μ r₀ γ d₀ (d u))
      (-(divDrift μ r₀ γ d₀ (d t)) ^ 2) t := by
  sorry

/-- The Lyapunov derivative of `quasiPotential` is nonpositive everywhere, and
    strictly negative away from equilibria. -/
theorem quasiPotential_lyapunov_nonpos (μ r₀ γ d₀ x : ℝ) :
    -(divDrift μ r₀ γ d₀ x) ^ 2 ≤ 0 := by
  sorry

theorem quasiPotential_strict_dissipation {μ r₀ γ d₀ x : ℝ}
    (hne : divDrift μ r₀ γ d₀ x ≠ 0) :
    -(divDrift μ r₀ γ d₀ x) ^ 2 < 0 := by
  sorry

/-- Whenever `divDrift > 0` on `(a, b)`, `quasiPotential` is strictly decreasing on `[a, b]`. -/
theorem quasiPotential_strictAntiOn_of_divDrift_pos {μ r₀ γ d₀ a b : ℝ}
    (hγ : γ ≠ 0) (hd₀ : d₀ ≠ 0)
    (hpos : ∀ x ∈ Set.Ioo a b, 0 < divDrift μ r₀ γ d₀ x) :
    StrictAntiOn (quasiPotential μ r₀ γ d₀) (Set.Icc a b) := by
  sorry

/-- Whenever `divDrift < 0` on `(a, b)`, `quasiPotential` is strictly increasing on `[a, b]`. -/
theorem quasiPotential_strictMonoOn_of_divDrift_neg {μ r₀ γ d₀ a b : ℝ}
    (hγ : γ ≠ 0) (hd₀ : d₀ ≠ 0)
    (hneg : ∀ x ∈ Set.Ioo a b, divDrift μ r₀ γ d₀ x < 0) :
    StrictMonoOn (quasiPotential μ r₀ γ d₀) (Set.Icc a b) := by
  sorry

/-- **Sloppy-reader single-well collapse (`d₀ ≥ γ / 4`):** when cellular mismatch
    tolerance is sloppy, the unique equilibrium `d* ∈ (0, γ)` is the strict global
    minimum of `quasiPotential` on `[0, γ]` — no double well or barrier exists. -/
theorem sloppy_reader_single_well {μ r₀ γ d₀ : ℝ}
    (hμ : 0 < μ) (hr₀ : 0 < r₀) (hγ : 0 < γ) (h : γ / 4 ≤ d₀) :
    ∃! dstar : ℝ, dstar ∈ Set.Ioo 0 γ ∧ divDrift μ r₀ γ d₀ dstar = 0 ∧
      ∀ d ∈ Set.Icc 0 γ, d ≠ dstar →
        quasiPotential μ r₀ γ d₀ dstar < quasiPotential μ r₀ γ d₀ d := by
  sorry

/-- **Bistable Double-Well Landscape Theorem:** in the sharp-reader bistable regime
    (`0 < d₀ < γ / 4`, `h_min < 2μ / r₀ < h_max`), `quasiPotential` has four strict
    monotone branches (`↓` on `[0, d₋]`, `↑` on `[d₋, d₊]`, `↓` on `[d₊, d_tree]`,
    `↑` on `[d_tree, γ]`), making `d₋` and `d_tree` strict local minima separated by
    a strict local maximum at `d₊`, with strictly positive forward speciation and
    reverse fusion barriers (`ΔU_fwd > 0` and `ΔU_rev > 0`). -/
theorem bistable_double_well_landscape {μ r₀ γ d₀ : ℝ}
    (hμ : 0 < μ) (hr₀ : 0 < r₀) (hγ : 0 < γ) (hd₀ : 0 < d₀) (h : d₀ < γ / 4)
    (hlow : hMin γ d₀ < 2 * μ / r₀) (hhigh : 2 * μ / r₀ < hMax γ d₀) :
    ∃ dStar dSep dTree : ℝ,
      0 < dStar ∧ dStar < critLow γ d₀ ∧
      critLow γ d₀ < dSep ∧ dSep < critHigh γ d₀ ∧
      critHigh γ d₀ < dTree ∧ dTree < γ ∧
      divDrift μ r₀ γ d₀ dStar = 0 ∧
      divDrift μ r₀ γ d₀ dSep = 0 ∧
      divDrift μ r₀ γ d₀ dTree = 0 ∧
      StrictAntiOn (quasiPotential μ r₀ γ d₀) (Set.Icc 0 dStar) ∧
      StrictMonoOn (quasiPotential μ r₀ γ d₀) (Set.Icc dStar dSep) ∧
      StrictAntiOn (quasiPotential μ r₀ γ d₀) (Set.Icc dSep dTree) ∧
      StrictMonoOn (quasiPotential μ r₀ γ d₀) (Set.Icc dTree γ) ∧
      0 < forwardSpeciationBarrier μ r₀ γ d₀ dStar dSep ∧
      0 < reverseFusionBarrier μ r₀ γ d₀ dSep dTree := by
  sorry

/-- **Frozen-tree equilibrium `d_tree` strictly shrinks slightly as recombination rises**
    (`0 < r₁ < r₂ ⟹ d_tree(r₂) < d_tree(r₁)`). -/
theorem tree_eq_strictAnti_in_recomb {μ r₁ r₂ γ d₀ dTree₁ dTree₂ : ℝ}
    (hμ : 0 < μ) (hr₁ : 0 < r₁) (hrlt : r₁ < r₂) (hγ : 0 < γ) (hd₀ : 0 < d₀) (h : d₀ < γ / 4)
    (h1mem : dTree₁ ∈ Set.Ico (critHigh γ d₀) γ)
    (h2mem : dTree₂ ∈ Set.Ico (critHigh γ d₀) γ)
    (h1eq : divDrift μ r₁ γ d₀ dTree₁ = 0)
    (h2eq : divDrift μ r₂ γ d₀ dTree₂ = 0) :
    dTree₂ < dTree₁ := by
  sorry

/-- Variational increment identity between two recombination rates `r₁` and `r₂`:
    `(U_{r₂}(b) - U_{r₂}(a)) - (U_{r₁}(b) - U_{r₁}(a)) = (r₂ - r₁) (g(a) - g(b))`. -/
theorem quasiPotential_diff_recomb (μ r₁ r₂ γ d₀ a b : ℝ) :
    (quasiPotential μ r₂ γ d₀ b - quasiPotential μ r₂ γ d₀ a) -
      (quasiPotential μ r₁ γ d₀ b - quasiPotential μ r₁ γ d₀ a) =
      (r₂ - r₁) * (exchangePotentialKernel d₀ a - exchangePotentialKernel d₀ b) := by
  sorry

/-- **Variational Comparative Statics I — Higher recombination strictly deepens the
    forward speciation barrier (`r₁ < r₂ ⟹ ΔU_fwd(r₁) < ΔU_fwd(r₂)`).** -/
theorem forward_barrier_strictMono_recomb
    {μ r₁ r₂ γ d₀ dStar₁ dSep₁ dStar₂ dSep₂ : ℝ}
    (hμ : 0 < μ) (hr₁ : 0 < r₁) (hrlt : r₁ < r₂)
    (hγ : 0 < γ) (hd₀ : 0 < d₀) (h : d₀ < γ / 4)
    (hS1 : dStar₁ ∈ Set.Ioo 0 (critLow γ d₀))
    (hP1 : dSep₁ ∈ Set.Ioo (critLow γ d₀) (critHigh γ d₀))
    (hS2 : dStar₂ ∈ Set.Ioo 0 (critLow γ d₀))
    (hP2 : dSep₂ ∈ Set.Ioo (critLow γ d₀) (critHigh γ d₀))
    (eS1 : divDrift μ r₁ γ d₀ dStar₁ = 0)
    (eP1 : divDrift μ r₁ γ d₀ dSep₁ = 0)
    (eS2 : divDrift μ r₂ γ d₀ dStar₂ = 0)
    (eP2 : divDrift μ r₂ γ d₀ dSep₂ = 0) :
    forwardSpeciationBarrier μ r₁ γ d₀ dStar₁ dSep₁ <
      forwardSpeciationBarrier μ r₂ γ d₀ dStar₂ dSep₂ := by
  sorry

/-- **Variational Comparative Statics II — Higher recombination strictly lowers the
    reverse fusion barrier (`r₁ < r₂ ⟹ ΔU_rev(r₂) < ΔU_rev(r₁)`).** -/
theorem reverse_barrier_strictAnti_recomb
    {μ r₁ r₂ γ d₀ dSep₁ dTree₁ dSep₂ dTree₂ : ℝ}
    (hμ : 0 < μ) (hr₁ : 0 < r₁) (hrlt : r₁ < r₂)
    (hγ : 0 < γ) (hd₀ : 0 < d₀) (h : d₀ < γ / 4)
    (hP1 : dSep₁ ∈ Set.Ioo (critLow γ d₀) (critHigh γ d₀))
    (hT1 : dTree₁ ∈ Set.Ioo (critHigh γ d₀) γ)
    (hP2 : dSep₂ ∈ Set.Ioo (critLow γ d₀) (critHigh γ d₀))
    (hT2 : dTree₂ ∈ Set.Ioo (critHigh γ d₀) γ)
    (eP1 : divDrift μ r₁ γ d₀ dSep₁ = 0)
    (eT1 : divDrift μ r₁ γ d₀ dTree₁ = 0)
    (eP2 : divDrift μ r₂ γ d₀ dSep₂ = 0)
    (eT2 : divDrift μ r₂ γ d₀ dTree₂ = 0) :
    reverseFusionBarrier μ r₂ γ d₀ dSep₂ dTree₂ <
      reverseFusionBarrier μ r₁ γ d₀ dSep₁ dTree₁ := by
  sorry

/-- **Variational Comparative Statics III — Higher recombination strictly tilts free
    energy toward the cohesive species well (`r₁ < r₂ ⟹ U(d_tree) - U(d₋)` increases).** -/
theorem well_tilt_strictMono_recomb
    {μ r₁ r₂ γ d₀ dStar₁ dTree₁ dStar₂ dTree₂ : ℝ}
    (hμ : 0 < μ) (hr₁ : 0 < r₁) (hrlt : r₁ < r₂)
    (hγ : 0 < γ) (hd₀ : 0 < d₀) (h : d₀ < γ / 4)
    (hS1 : dStar₁ ∈ Set.Icc 0 (critLow γ d₀))
    (hT1 : dTree₁ ∈ Set.Ico (critHigh γ d₀) γ)
    (hS2 : dStar₂ ∈ Set.Icc 0 (critLow γ d₀))
    (hT2 : dTree₂ ∈ Set.Ico (critHigh γ d₀) γ)
    (eS1 : divDrift μ r₁ γ d₀ dStar₁ = 0)
    (eT1 : divDrift μ r₁ γ d₀ dTree₁ = 0)
    (eS2 : divDrift μ r₂ γ d₀ dStar₂ = 0)
    (eT2 : divDrift μ r₂ γ d₀ dTree₂ = 0) :
    quasiPotential μ r₁ γ d₀ dTree₁ - quasiPotential μ r₁ γ d₀ dStar₁ <
      quasiPotential μ r₂ γ d₀ dTree₂ - quasiPotential μ r₂ γ d₀ dStar₂ := by
  sorry

/-- Elementary right-inverse continuity on `[f(a), f(b)]` for any `StrictMonoOn` function
    `f` on `[a, b]` (`a < b`): requires only order properties of `ℝ`. -/
theorem continuousOn_rightInv_of_strictMonoOn {a b : ℝ} {f g : ℝ → ℝ}
    (_hab : a < b) (hf : StrictMonoOn f (Set.Icc a b))
    (hg : ∀ y ∈ Set.Icc (f a) (f b), g y ∈ Set.Icc a b ∧ f (g y) = y) :
    ContinuousOn g (Set.Icc (f a) (f b)) := by
  sorry

/-- **Exact Maxwell Phase-Coexistence Theorem:**
    For every mutation rate `μ > 0`, alphabet saturation `γ > 0`, and sharp reader
    tolerance `0 < d₀ < γ / 4`, there exists a **unique** Maxwell recombination rate
    `r_Maxwell ∈ (2μ / h_max, 2μ / h_min)` inside the bistable speciation corridor
    at which the cohesive species well `d₋` and frozen tree well `d_tree` have equal
    variational free energy `U(d₋) = U(d_tree)`. Moreover:
      * For `2μ / h_max < r₀ < r_Maxwell`, `U(d_tree) < U(d₋)` (**metastable species phase**:
        cohesive species are locally protected by `ΔU_fwd > 0` while the frozen tree has
        lower global potential).
      * For `r_Maxwell < r₀ < 2μ / h_min`, `U(d₋) < U(d_tree)` (**globally stable species phase**:
        the cohesive species star is the global free-energy ground state while diverged
        branches remain locally protected against re-fusion by `ΔU_rev > 0`). -/
theorem exists_unique_maxwell_coexistence {μ γ d₀ : ℝ}
    (hμ : 0 < μ) (hγ : 0 < γ) (hd₀ : 0 < d₀) (h : d₀ < γ / 4) :
    ∃! rMax : ℝ,
      rMax ∈ Set.Ioo (2 * μ / hMax γ d₀) (2 * μ / hMin γ d₀) ∧
      (∃ dStar dTree : ℝ,
        dStar ∈ Set.Ioo 0 (critLow γ d₀) ∧
        dTree ∈ Set.Ioo (critHigh γ d₀) γ ∧
        divDrift μ rMax γ d₀ dStar = 0 ∧
        divDrift μ rMax γ d₀ dTree = 0 ∧
        quasiPotential μ rMax γ d₀ dStar = quasiPotential μ rMax γ d₀ dTree) ∧
      (∀ r₀ ∈ Set.Ioo (2 * μ / hMax γ d₀) rMax,
        ∀ dStar ∈ Set.Ioo 0 (critLow γ d₀), ∀ dTree ∈ Set.Ioo (critHigh γ d₀) γ,
          divDrift μ r₀ γ d₀ dStar = 0 → divDrift μ r₀ γ d₀ dTree = 0 →
            quasiPotential μ r₀ γ d₀ dTree < quasiPotential μ r₀ γ d₀ dStar) ∧
      (∀ r₀ ∈ Set.Ioo rMax (2 * μ / hMin γ d₀),
        ∀ dStar ∈ Set.Ioo 0 (critLow γ d₀), ∀ dTree ∈ Set.Ioo (critHigh γ d₀) γ,
          divDrift μ r₀ γ d₀ dStar = 0 → divDrift μ r₀ γ d₀ dTree = 0 →
            quasiPotential μ r₀ γ d₀ dStar < quasiPotential μ r₀ γ d₀ dTree) := by
  sorry

/-! ### 2. Multi-Locus Kramers Escape & Modular Linkage-Block Rescue -/

/-- Multi-locus Kramers mean speciation escape time across `d₊`:
    `τ_spec = A⁻¹ exp(N_e · n_b · ΔU / σ²)`. -/
noncomputable def kramersEscapeTime (A Ne nb dU σsq : ℝ) : ℝ :=
  A⁻¹ * Real.exp (Ne * nb * dU / σsq)

/-- Reciprocal multi-locus Kramers escape rate `k_spec = A exp(-(N_e · n_b · ΔU / σ²))`. -/
noncomputable def kramersEscapeRate (A Ne nb dU σsq : ℝ) : ℝ :=
  A * Real.exp (-(Ne * nb * dU / σsq))

/-- Effective population size on a chromosome of length `L` partitioned into `n_b`
    recombining linkage blocks (`c_eff = κ₀ / n_b`):
    `N_e(L, n_b) = N₀ exp(-(κ₀ / n_b) μ L)`. -/
noncomputable def modularBgsEffectivePop (N₀ κ₀ μ L nb : ℝ) : ℝ :=
  bgsEffectivePop N₀ (κ₀ / nb) μ L

theorem kramersEscapeTime_mul_rate {A : ℝ} (hA : A ≠ 0) (Ne nb dU σsq : ℝ) :
    kramersEscapeTime A Ne nb dU σsq * kramersEscapeRate A Ne nb dU σsq = 1 := by
  sorry

theorem kramersEscapeTime_gt_prefactor {A Ne nb dU σsq : ℝ}
    (hA : 0 < A) (hNe : 0 < Ne) (hnb : 0 < nb) (hdU : 0 < dU) (hσ : 0 < σsq) :
    A⁻¹ < kramersEscapeTime A Ne nb dU σsq := by
  sorry

/-- Larger effective population size `N_e` strictly and exponentially stabilizes
    cohesive species against stochastic escape across `d₊` (equivalently, population
    bottlenecks `N_e₁ < N_e₂` exponentially accelerate speciation escape). -/
theorem kramersEscapeTime_strictMono_Ne {A Ne₁ Ne₂ nb dU σsq : ℝ}
    (hA : 0 < A) (hlt : Ne₁ < Ne₂) (hnb : 0 < nb) (hdU : 0 < dU) (hσ : 0 < σsq) :
    kramersEscapeTime A Ne₁ nb dU σsq < kramersEscapeTime A Ne₂ nb dU σsq := by
  sorry

/-- Partitioning a genome into more recombining blocks `n_b₁ < n_b₂` strictly
    suppresses multi-locus barrier crossing, requiring coordinated multi-block escape. -/
theorem kramersEscapeTime_strictMono_nb {A Ne nb₁ nb₂ dU σsq : ℝ}
    (hA : 0 < A) (hNe : 0 < Ne) (hlt : nb₁ < nb₂) (hdU : 0 < dU) (hσ : 0 < σsq) :
    kramersEscapeTime A Ne nb₁ dU σsq < kramersEscapeTime A Ne nb₂ dU σsq := by
  sorry

/-- Deeper variational barrier `ΔU₁ < ΔU₂` strictly increases Kramers lifetime. -/
theorem kramersEscapeTime_strictMono_barrier {A Ne nb dU₁ dU₂ σsq : ℝ}
    (hA : 0 < A) (hNe : 0 < Ne) (hnb : 0 < nb) (hlt : dU₁ < dU₂) (hσ : 0 < σsq) :
    kramersEscapeTime A Ne nb dU₁ σsq < kramersEscapeTime A Ne nb dU₂ σsq := by
  sorry

/-- **Higher recombination boosts Kramers species lifetime:** raising `r₁ < r₂`
    deepens `ΔU_fwd` and strictly increases `τ_spec` at fixed `(N_e, n_b)`. -/
theorem recombination_boosts_kramers_lifetime
    {A Ne nb σsq μ r₁ r₂ γ d₀ dStar₁ dSep₁ dStar₂ dSep₂ : ℝ}
    (hA : 0 < A) (hNe : 0 < Ne) (hnb : 0 < nb) (hσ : 0 < σsq)
    (hμ : 0 < μ) (hr₁ : 0 < r₁) (hrlt : r₁ < r₂)
    (hγ : 0 < γ) (hd₀ : 0 < d₀) (h : d₀ < γ / 4)
    (hS1 : dStar₁ ∈ Set.Ioo 0 (critLow γ d₀))
    (hP1 : dSep₁ ∈ Set.Ioo (critLow γ d₀) (critHigh γ d₀))
    (hS2 : dStar₂ ∈ Set.Ioo 0 (critLow γ d₀))
    (hP2 : dSep₂ ∈ Set.Ioo (critLow γ d₀) (critHigh γ d₀))
    (eS1 : divDrift μ r₁ γ d₀ dStar₁ = 0)
    (eP1 : divDrift μ r₁ γ d₀ dSep₁ = 0)
    (eS2 : divDrift μ r₂ γ d₀ dStar₂ = 0)
    (eP2 : divDrift μ r₂ γ d₀ dSep₂ = 0) :
    kramersEscapeTime A Ne nb (forwardSpeciationBarrier μ r₁ γ d₀ dStar₁ dSep₁) σsq <
      kramersEscapeTime A Ne nb (forwardSpeciationBarrier μ r₂ γ d₀ dStar₂ dSep₂) σsq := by
  sorry

/-- **Modular Linkage-Block Rescue Identity:** when recombination partitions a
    chromosome of length `L > 0` into linkage blocks of physical length `ℓ_b > 0`
    (`n_b = L / ℓ_b`), effective population size `N_e(L, L / ℓ_b) = N₀ exp(-κ₀ μ ℓ_b)`
    is **strictly independent of total genome length `L`**. -/
theorem modular_linkage_length_invariant {N₀ κ₀ μ L ℓb : ℝ}
    (hL : 0 < L) (hℓ : 0 < ℓb) :
    modularBgsEffectivePop N₀ κ₀ μ L (L / ℓb) = N₀ * Real.exp (-κ₀ * μ * ℓb) := by
  sorry

/-- **Modular Linkage Preserves Deep-Time Power-Law Memory:** under proportional
    modular recombination (`n_b = L / ℓ_b`), the rate-weighted reading-depth exponent
    equals a fixed constant in `(0, 1/2)` for *every* genome length `L > 0`, escaping
    the `L → ∞` linked background-selection collapse! -/
theorem modular_linkage_preserves_depth_exponent {N₀ κ₀ μ L ℓb sbar : ℝ}
    (hN : 0 < N₀) (hs : 0 < sbar) (hL : 0 < L) (hℓ : 0 < ℓb) :
    let NeMod := N₀ * Real.exp (-κ₀ * μ * ℓb)
    selWeightedExp (modularBgsEffectivePop N₀ κ₀ μ L (L / ℓb)) sbar =
      selWeightedExp NeMod sbar ∧
    0 < selUnweightedExp NeMod sbar ∧
    selUnweightedExp NeMod sbar < selWeightedExp NeMod sbar ∧
    selWeightedExp NeMod sbar < 1 / 2 := by
  sorry

/-- Finer modular recombination blocks (`0 < ℓ₂ < ℓ₁`) strictly raise `N_e` and
    strictly boost the length-invariant deep-time reading-depth exponent. -/
theorem finer_modular_blocks_boost_depth_exponent {N₀ κ₀ μ L ℓ₁ ℓ₂ sbar : ℝ}
    (hN : 0 < N₀) (hκ : 0 < κ₀) (hμ : 0 < μ) (hs : 0 < sbar) (hL : 0 < L)
    (hℓ₂ : 0 < ℓ₂) (hlt : ℓ₂ < ℓ₁) :
    selWeightedExp (modularBgsEffectivePop N₀ κ₀ μ L (L / ℓ₁)) sbar <
      selWeightedExp (modularBgsEffectivePop N₀ κ₀ μ L (L / ℓ₂)) sbar := by
  sorry

/-- By contrast, any *fixed* finite block count `n_b > 0` (such as a single linked
    chromosome `n_b = 1`) still suffers complete deep-time exponent collapse as `L → ∞`. -/
theorem fixed_block_count_collapses_as_L_grows {N₀ κ₀ μ nb sbar : ℝ}
    (hN : 0 < N₀) (hκ : 0 < κ₀) (hμ : 0 < μ) (hnb : 0 < nb) (hs : 0 < sbar) :
    Tendsto (fun L : ℝ => selWeightedExp (modularBgsEffectivePop N₀ κ₀ μ L nb) sbar)
      atTop (𝓝 0) := by
  sorry

/-! ### 3. The Coherence–Legibility State Equation & Strict Pareto Frontier -/

/-- Expected single-coordinate present retention across horizon `t` at clock rate `ρ`:
    `F(ρ, t) = exp(-ρ t) ∈ (0, 1]`. -/
noncomputable def presentRetention (ρ t : ℝ) : ℝ :=
  Real.exp (-ρ * t)

/-- Dimensionless historical split Fisher-information state curve as a function of
    present coordinate retention `F ∈ (0, 1]`:
    `Ψ(F) = F⁴ (log F)²`. -/
noncomputable def retentionInfoCurve (F : ℝ) : ℝ :=
  F ^ 4 * (Real.log F) ^ 2

/-- Optimal retention fraction `F* = exp(-1/2) ≈ 0.6065`, corresponding to the
    depth-matched clock rate `ρ* = 1 / (2 t)`. -/
noncomputable def paretoOptimalRetention : ℝ :=
  Real.exp (-(1 / 2 : ℝ))

theorem paretoOptimalRetention_pos : 0 < paretoOptimalRetention := by
  sorry

theorem paretoOptimalRetention_lt_one : paretoOptimalRetention < 1 := by
  sorry

theorem log_paretoOptimalRetention : Real.log paretoOptimalRetention = -(1 / 2 : ℝ) := by
  sorry

/-- **The Coherence–Legibility State Equation:**
    For every clock rate `ρ` and depth `t`, single-site split Fisher information
    `I(ρ; t, τ) = ρ² τ² exp(-4 ρ t)` and present retention `F = exp(-ρ t)` obey the
    exact dimensionless equation of state `t² · I(ρ; t, τ) = τ² · Ψ(F)`. -/
theorem retention_state_equation (ρ t τ : ℝ) :
    t ^ 2 * siteFisher ρ t τ = τ ^ 2 * retentionInfoCurve (presentRetention ρ t) := by
  sorry

/-- **Stasis limit (`F = 1`, `ρ = 0`):** perfect preservation of the present state
    carries **zero** historical legibility. -/
theorem retentionInfoCurve_one : retentionInfoCurve 1 = 0 := by
  sorry

/-- Non-asymptotic erasure envelope on `(0, 1]`: `0 ≤ Ψ(F) ≤ F² / e²`. -/
theorem retentionInfoCurve_le_sq_div_e_sq {F : ℝ} (hF0 : 0 < F) (hF1 : F ≤ 1) :
    retentionInfoCurve F ≤ F ^ 2 / Real.exp 1 ^ 2 := by
  sorry

/-- **Amnesia limit (`F → 0⁺`, `ρ t → +∞`):** complete turnover of the present state
    carries **zero** historical legibility (`lim_{F → 0⁺} Ψ(F) = 0`). -/
theorem retentionInfoCurve_tendsto_zero :
    Tendsto retentionInfoCurve (𝓝[>] 0) (𝓝 0) := by
  sorry

/-- Exact value at the optimal retention fraction `F* = exp(-1/2)`:
    `Ψ(exp(-1/2)) = 1 / (4 e²)`. -/
theorem retentionInfoCurve_at_opt :
    retentionInfoCurve paretoOptimalRetention = 1 / (4 * Real.exp 1 ^ 2) := by
  sorry

/-- Exact derivative of the state curve for `F > 0`:
    `Ψ'(F) = 2 F³ (log F) (2 log F + 1)`. -/
theorem retentionInfoCurve_hasDerivAt {F : ℝ} (hF : 0 < F) :
    HasDerivAt retentionInfoCurve (2 * F ^ 3 * Real.log F * (2 * Real.log F + 1)) F := by
  sorry

theorem retentionInfoCurve_continuousOn :
    ContinuousOn retentionInfoCurve (Set.Ioi 0) := by
  sorry

/-- Below `F* = exp(-1/2)` (the over-erased regime `(0, exp(-1/2)]`), increasing
    present retention strictly increases historical legibility. -/
theorem retentionInfoCurve_strictMonoOn_erasure :
    StrictMonoOn retentionInfoCurve (Set.Ioc 0 paretoOptimalRetention) := by
  sorry

/-- **The Coherence–Legibility Pareto Frontier:**
    Across the high-retention regime `[exp(-1/2), 1]`, `Ψ` is **strictly decreasing**:
    every gain in present retention `F₁ < F₂ ≤ 1` strictly reduces historical split
    Fisher information `Ψ(F₂) < Ψ(F₁)`, and every gain in historical legibility along
    this frontier strictly costs present retention. -/
theorem retentionInfoCurve_strictAntiOn_pareto :
    StrictAntiOn retentionInfoCurve (Set.Icc paretoOptimalRetention 1) := by
  sorry

/-- **Unique global optimum of the state curve on `(0, 1]`:**
    `Ψ(F) ≤ 1 / (4 e²)` for all `F ∈ (0, 1]`, with equality **if and only if**
    `F = exp(-1/2)`. -/
theorem retentionInfoCurve_le_max_and_eq_iff {F : ℝ} (hF0 : 0 < F) (hF1 : F ≤ 1) :
    retentionInfoCurve F ≤ 1 / (4 * Real.exp 1 ^ 2) ∧
    (retentionInfoCurve F = 1 / (4 * Real.exp 1 ^ 2) ↔ F = paretoOptimalRetention) := by
  sorry

/-! ### 4. Master Three-Organ Conservation Theorem -/

/-- **Four-Boundary Collapse of a Self-Reading Medium:**
    Breaking *any one* of the three coupled organs destroys either present coherence
    or historical legibility:
      1. **Broken clock (`ρ = 0`, i.e. `F = 1`):** zero historical Fisher information
         (`siteFisher 0 t τ = 0` and `Ψ(1) = 0`).
      2. **Broken selective timescale filter (`s̄ → 0⁺`):** deep-time power-law exponent
         collapses to `0` (`selWeightedExp N_e s̄ → 0`, reverting to `O(log L)`).
      3. **Closed or unmodular exchange valve (`r₀ = 0` or fixed `n_b` as `L → ∞`):**
         at `r₀ = 0`, divergence velocity is strictly positive everywhere on `[0, γ)`
         (no cohesive star exists); at any fixed block count `n_b > 0`, linked background
         selection drives the deep-time exponent to `0` as `L → ∞`.
      4. **Sloppy or ungated exchange valve (`d₀ ≥ γ / 4` or `2μ / r₀ < h_min`):**
         either `d₀ ≥ γ / 4` collapses `quasiPotential` to a single global minimum with
         zero speciation barrier, or `2μ / r₀ < h_min` eliminates `d_tree` so no frozen
         historical branch can exist. -/
theorem four_organ_boundary_collapses
    {μ r_sloppy r_soup γ d₀_sloppy d₀_sharp Ne N₀ κ₀ nb sbar t τ : ℝ}
    (hμ : 0 < μ) (hr_sloppy : 0 < r_sloppy) (hr_soup : 0 < r_soup)
    (hγ : 0 < γ) (hsloppy : γ / 4 ≤ d₀_sloppy)
    (hd₀_sharp : 0 < d₀_sharp) (hsharp : d₀_sharp < γ / 4)
    (hsoup : 2 * μ / r_soup < hMin γ d₀_sharp)
    (hNe : 0 < Ne) (hN₀ : 0 < N₀) (hκ₀ : 0 < κ₀) (hnb : 0 < nb) (hsbar : 0 < sbar) :
    -- (1) Broken clock ⇒ stasis with zero historical information
    (siteFisher 0 t τ = 0 ∧ retentionInfoCurve 1 = 0) ∧
    -- (2) Broken selective filter ⇒ neutral power-law collapse
    Tendsto (fun s : ℝ => selWeightedExp Ne s) (𝓝[>] 0) (𝓝 0) ∧
    -- (3) Closed / unmodular exchange ⇒ zero star cohesion & linked BGS memory collapse
    ((∀ d < γ, 0 < divDrift μ 0 γ d₀_sharp d) ∧
      Tendsto (fun L : ℝ => selWeightedExp (modularBgsEffectivePop N₀ κ₀ μ L nb) sbar)
        atTop (𝓝 0)) ∧
    -- (4) Sloppy or overwhelming exchange ⇒ single-well or communal-soup branch collapse
    ((∃! dstar : ℝ, dstar ∈ Set.Ioo 0 γ ∧ divDrift μ r_sloppy γ d₀_sloppy dstar = 0 ∧
        ∀ d ∈ Set.Icc 0 γ, d ≠ dstar →
          quasiPotential μ r_sloppy γ d₀_sloppy dstar <
            quasiPotential μ r_sloppy γ d₀_sloppy d) ∧
      (∀ d ∈ Set.Ico (critLow γ d₀_sharp) γ, divDrift μ r_soup γ d₀_sharp d < 0)) := by
  sorry

/-- **Three-Organ Joint Viability & Conservation Theorem:**
    Whenever a self-reading medium operates with all three coupled organs active inside
    their viable corridor —
      (i)   a nonzero write/erase clock `μ > 0`,
      (ii)  heterogeneous selective constraint `s̄ > 0` in population `N₀ > 0`, and
      (iii) a sharp similarity-gated exchange valve (`0 < d₀ < γ / 4`,
            `h_min < 2μ / r₀ < h_max`) with modular recombination blocks `n_b = L / ℓ_b`
            (`ℓ_b > 0`) —
    all five conservation invariants hold simultaneously for *every* tape length `L > 0`:
      1. **Present cohesion barrier:** `ΔU_fwd = U(d₊) - U(d₋) > 0`;
      2. **Historical branch-freezing barrier:** `ΔU_rev = U(d₊) - U(d_tree) > 0`;
      3. **Exact Maxwell coexistence point:** unique `r_Maxwell ∈ (2μ/h_max, 2μ/h_min)`
         separating metastable from globally stable species;
      4. **Modular deep-time rescue:** `N_e(L, L/ℓ_b) = N₀ exp(-κ₀ μ ℓ_b)` is independent
         of `L`, preserving `0 < γ_unwt < γ_wt < 1/2` as `L → ∞`;
      5. **Pareto state frontier:** every site obeys `t² I = τ² Ψ(F)` with `Ψ` strictly
         decreasing along the high-retention frontier `[exp(-1/2), 1]`. -/
theorem three_organ_joint_viability
    {μ r₀ γ d₀ N₀ κ₀ ℓb sbar L ρ t τ : ℝ}
    (hμ : 0 < μ) (hr₀ : 0 < r₀) (hγ : 0 < γ) (hd₀ : 0 < d₀) (hsharp : d₀ < γ / 4)
    (hlow : hMin γ d₀ < 2 * μ / r₀) (hhigh : 2 * μ / r₀ < hMax γ d₀)
    (hN₀ : 0 < N₀) (hℓ : 0 < ℓb) (hsbar : 0 < sbar) (hL : 0 < L) :
    (∃ dStar dSep dTree : ℝ,
      0 < dStar ∧ dStar < dSep ∧ dSep < dTree ∧ dTree < γ ∧
      divDrift μ r₀ γ d₀ dStar = 0 ∧
      divDrift μ r₀ γ d₀ dSep = 0 ∧
      divDrift μ r₀ γ d₀ dTree = 0 ∧
      0 < forwardSpeciationBarrier μ r₀ γ d₀ dStar dSep ∧
      0 < reverseFusionBarrier μ r₀ γ d₀ dSep dTree) ∧
    (∃! rMax : ℝ,
      rMax ∈ Set.Ioo (2 * μ / hMax γ d₀) (2 * μ / hMin γ d₀) ∧
      (∃ dStar dTree : ℝ,
        dStar ∈ Set.Ioo 0 (critLow γ d₀) ∧
        dTree ∈ Set.Ioo (critHigh γ d₀) γ ∧
        divDrift μ rMax γ d₀ dStar = 0 ∧
        divDrift μ rMax γ d₀ dTree = 0 ∧
        quasiPotential μ rMax γ d₀ dStar = quasiPotential μ rMax γ d₀ dTree) ∧
      (∀ r' ∈ Set.Ioo (2 * μ / hMax γ d₀) rMax,
        ∀ dStar ∈ Set.Ioo 0 (critLow γ d₀), ∀ dTree ∈ Set.Ioo (critHigh γ d₀) γ,
          divDrift μ r' γ d₀ dStar = 0 → divDrift μ r' γ d₀ dTree = 0 →
            quasiPotential μ r' γ d₀ dTree < quasiPotential μ r' γ d₀ dStar) ∧
      (∀ r' ∈ Set.Ioo rMax (2 * μ / hMin γ d₀),
        ∀ dStar ∈ Set.Ioo 0 (critLow γ d₀), ∀ dTree ∈ Set.Ioo (critHigh γ d₀) γ,
          divDrift μ r' γ d₀ dStar = 0 → divDrift μ r' γ d₀ dTree = 0 →
            quasiPotential μ r' γ d₀ dStar < quasiPotential μ r' γ d₀ dTree)) ∧
    (modularBgsEffectivePop N₀ κ₀ μ L (L / ℓb) = N₀ * Real.exp (-κ₀ * μ * ℓb) ∧
      0 < selUnweightedExp (modularBgsEffectivePop N₀ κ₀ μ L (L / ℓb)) sbar ∧
      selUnweightedExp (modularBgsEffectivePop N₀ κ₀ μ L (L / ℓb)) sbar <
        selWeightedExp (modularBgsEffectivePop N₀ κ₀ μ L (L / ℓb)) sbar ∧
      selWeightedExp (modularBgsEffectivePop N₀ κ₀ μ L (L / ℓb)) sbar < 1 / 2) ∧
    (t ^ 2 * siteFisher ρ t τ = τ ^ 2 * retentionInfoCurve (presentRetention ρ t) ∧
      StrictAntiOn retentionInfoCurve (Set.Icc paretoOptimalRetention 1)) := by
  sorry

/-! ### 5. Concentric-Shell Scale-Invariance Iff Manning Saturation (Paper I §6.4) -/

noncomputable def manningCurvature (h_nats n : ℝ) : ℝ :=
  (h_nats / (n - 1)) ^ 2

noncomputable def manningCurvatureBits (η h_eff n : ℝ) : ℝ :=
  manningCurvature (η * h_eff * Real.log 2) n

noncomputable def shellSisterScale (κ h_nats n R : ℝ) : ℝ :=
  Real.sinh (Real.sqrt κ * R) * Real.sin (Real.pi * Real.exp (-(h_nats / (n - 1)) * R))

theorem hasDerivAt_real_sin (x : ℝ) : HasDerivAt Real.sin (Real.cos x) x := by
  sorry

theorem tendsto_sin_div_pi_exp_neg {γ : ℝ} (hγ : 0 < γ) :
    Tendsto (fun R : ℝ =>
      Real.sin (Real.pi * Real.exp (-γ * R)) / (Real.pi * Real.exp (-γ * R)))
      atTop (𝓝 1) := by
  sorry

theorem shellSisterScale_factor {κ h_nats n R : ℝ} :
    let α := Real.sqrt κ
    let γ := h_nats / (n - 1)
    let θ := Real.pi * Real.exp (-γ * R)
    shellSisterScale κ h_nats n R =
      (Real.pi / 2) * (Real.exp ((α - γ) * R) - Real.exp (-(α + γ) * R)) *
        (Real.sin θ / θ) := by
  sorry

theorem shellSisterScale_tendsto_zero_of_lt {κ h_nats n : ℝ}
    (hκ : 0 < κ) (hh : 0 < h_nats) (hn : 1 < n)
    (hlt : κ < manningCurvature h_nats n) :
    Tendsto (shellSisterScale κ h_nats n) atTop (𝓝 0) := by
  sorry

theorem shellSisterScale_tendsto_pi_div_two_of_eq {κ h_nats n : ℝ}
    (hh : 0 < h_nats) (hn : 1 < n)
    (heq : κ = manningCurvature h_nats n) :
    Tendsto (shellSisterScale κ h_nats n) atTop (𝓝 (Real.pi / 2)) := by
  sorry

theorem shellSisterScale_tendsto_atTop_of_gt {κ h_nats n : ℝ}
    (hh : 0 < h_nats) (hn : 1 < n)
    (hgt : manningCurvature h_nats n < κ) :
    Tendsto (shellSisterScale κ h_nats n) atTop atTop := by
  sorry

theorem shellSisterScale_nondegenerate_iff_manning {κ η h_eff n : ℝ}
    (hκ : 0 < κ) (hη : 0 < η) (hh : 0 < h_eff) (hn : 1 < n) :
    (∃ L : ℝ, 0 < L ∧
      Tendsto (shellSisterScale κ (η * h_eff * Real.log 2) n) atTop (𝓝 L)) ↔
      κ = manningCurvatureBits η h_eff n := by
  sorry

end Challenges.ConservationLaw
