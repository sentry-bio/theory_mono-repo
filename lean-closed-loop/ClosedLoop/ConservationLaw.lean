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

namespace ActiveGeometry.ConservationLaw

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
  unfold exchangePotentialKernel
  have hlin : HasDerivAt (fun x : ℝ => d₀ * (x + d₀)) (d₀ * 1) d := by
    simpa using ((hasDerivAt_id d).add_const d₀).const_mul d₀
  have hexp : HasDerivAt (fun x : ℝ => Real.exp (-x / d₀))
      (Real.exp (-d / d₀) * (-1 / d₀)) d := by
    have h1 : HasDerivAt (fun x : ℝ => -x / d₀) (-1 / d₀) d := by
      simpa using (hasDerivAt_id d).neg.div_const d₀
    simpa [mul_comm] using h1.exp
  refine (hlin.fun_mul hexp).congr_deriv ?_
  field_simp [hd₀]
  ring

theorem exchangePotentialKernel_continuous (d₀ : ℝ) :
    Continuous (exchangePotentialKernel d₀) := by
  unfold exchangePotentialKernel
  fun_prop

/-- For `d₀ > 0`, the exchange potential kernel `d₀ (d + d₀) exp(-d / d₀)` is
    strictly decreasing on `[0, ∞)`. -/
theorem exchangePotentialKernel_strictAntiOn {d₀ : ℝ} (hd₀ : 0 < d₀) :
    StrictAntiOn (exchangePotentialKernel d₀) (Set.Ici 0) := by
  apply strictAntiOn_of_deriv_neg (convex_Ici 0)
  · exact (exchangePotentialKernel_continuous d₀).continuousOn
  · intro x hx
    rw [interior_Ici] at hx
    have hx_pos : 0 < x := hx
    rw [(exchangePotentialKernel_hasDerivAt hd₀.ne').deriv]
    exact mul_neg_of_neg_of_pos (neg_neg_of_pos hx_pos) (Real.exp_pos _)

/-- **Exact gradient-flow derivative:** `U'(d) = -divDrift(μ, r₀, γ, d₀, d)`. -/
theorem quasiPotential_hasDerivAt {μ r₀ γ d₀ d : ℝ} (hγ : γ ≠ 0) (hd₀ : d₀ ≠ 0) :
    HasDerivAt (quasiPotential μ r₀ γ d₀) (-divDrift μ r₀ γ d₀ d) d := by
  unfold quasiPotential
  have hmut : HasDerivAt (fun x : ℝ => -2 * μ * (x - x ^ 2 / (2 * γ)))
      (-2 * μ * (1 - d / γ)) d := by
    have hsq : HasDerivAt (fun x : ℝ => x ^ 2) (2 * d) d := by
      simpa using (hasDerivAt_pow 2 d)
    have hdiv : HasDerivAt (fun x : ℝ => x ^ 2 / (2 * γ)) ((2 * d) / (2 * γ)) d :=
      hsq.div_const (2 * γ)
    have hsub := (hasDerivAt_id d).sub hdiv
    refine (hsub.const_mul (-2 * μ)).congr_deriv ?_
    field_simp [hγ]
  have hexch := (exchangePotentialKernel_hasDerivAt (d := d) hd₀).const_mul r₀
  refine (hmut.sub hexch).congr_deriv ?_
  unfold divDrift mmrRate
  ring

/-- Pointwise gradient-flow identity `deriv U(d) = -divDrift(d)`. -/
theorem gradient_flow_identity {μ r₀ γ d₀ d : ℝ} (hγ : γ ≠ 0) (hd₀ : d₀ ≠ 0) :
    deriv (quasiPotential μ r₀ γ d₀) d = -divDrift μ r₀ γ d₀ d :=
  (quasiPotential_hasDerivAt hγ hd₀).deriv

theorem quasiPotential_continuous (μ r₀ γ d₀ : ℝ) :
    Continuous (quasiPotential μ r₀ γ d₀) := by
  unfold quasiPotential exchangePotentialKernel
  fun_prop

/-- **Exact Lyapunov dissipation along trajectories:** for any differentiable
    solution `d'(t) = divDrift(d(t))`, `(d/dt) U(d(t)) = -(divDrift(d(t)))²`. -/
theorem quasiPotential_lyapunov_hasDerivAt {μ r₀ γ d₀ t : ℝ} {d : ℝ → ℝ}
    (hγ : γ ≠ 0) (hd₀ : d₀ ≠ 0)
    (hode : HasDerivAt d (divDrift μ r₀ γ d₀ (d t)) t) :
    HasDerivAt (fun u => quasiPotential μ r₀ γ d₀ (d u))
      (-(divDrift μ r₀ γ d₀ (d t)) ^ 2) t := by
  have hcomp := (quasiPotential_hasDerivAt (μ := μ) (r₀ := r₀) (d := d t) hγ hd₀).comp t hode
  refine hcomp.congr_deriv ?_
  ring

/-- The Lyapunov derivative of `quasiPotential` is nonpositive everywhere, and
    strictly negative away from equilibria. -/
theorem quasiPotential_lyapunov_nonpos (μ r₀ γ d₀ x : ℝ) :
    -(divDrift μ r₀ γ d₀ x) ^ 2 ≤ 0 := by
  nlinarith [sq_nonneg (divDrift μ r₀ γ d₀ x)]

theorem quasiPotential_strict_dissipation {μ r₀ γ d₀ x : ℝ}
    (hne : divDrift μ r₀ γ d₀ x ≠ 0) :
    -(divDrift μ r₀ γ d₀ x) ^ 2 < 0 := by
  have hpos : 0 < (divDrift μ r₀ γ d₀ x) ^ 2 := sq_pos_of_ne_zero hne
  linarith

/-- Whenever `divDrift > 0` on `(a, b)`, `quasiPotential` is strictly decreasing on `[a, b]`. -/
theorem quasiPotential_strictAntiOn_of_divDrift_pos {μ r₀ γ d₀ a b : ℝ}
    (hγ : γ ≠ 0) (hd₀ : d₀ ≠ 0)
    (hpos : ∀ x ∈ Set.Ioo a b, 0 < divDrift μ r₀ γ d₀ x) :
    StrictAntiOn (quasiPotential μ r₀ γ d₀) (Set.Icc a b) := by
  apply strictAntiOn_of_deriv_neg (convex_Icc a b)
  · exact (quasiPotential_continuous μ r₀ γ d₀).continuousOn
  · intro x hx
    rw [interior_Icc] at hx
    rw [gradient_flow_identity hγ hd₀]
    linarith [hpos x hx]

/-- Whenever `divDrift < 0` on `(a, b)`, `quasiPotential` is strictly increasing on `[a, b]`. -/
theorem quasiPotential_strictMonoOn_of_divDrift_neg {μ r₀ γ d₀ a b : ℝ}
    (hγ : γ ≠ 0) (hd₀ : d₀ ≠ 0)
    (hneg : ∀ x ∈ Set.Ioo a b, divDrift μ r₀ γ d₀ x < 0) :
    StrictMonoOn (quasiPotential μ r₀ γ d₀) (Set.Icc a b) := by
  apply strictMonoOn_of_deriv_pos (convex_Icc a b)
  · exact (quasiPotential_continuous μ r₀ γ d₀).continuousOn
  · intro x hx
    rw [interior_Icc] at hx
    rw [gradient_flow_identity hγ hd₀]
    linarith [hneg x hx]

/-- **Sloppy-reader single-well collapse (`d₀ ≥ γ / 4`):** when cellular mismatch
    tolerance is sloppy, the unique equilibrium `d* ∈ (0, γ)` is the strict global
    minimum of `quasiPotential` on `[0, γ]` — no double well or barrier exists. -/
theorem sloppy_reader_single_well {μ r₀ γ d₀ : ℝ}
    (hμ : 0 < μ) (hr₀ : 0 < r₀) (hγ : 0 < γ) (h : γ / 4 ≤ d₀) :
    ∃! dstar : ℝ, dstar ∈ Set.Ioo 0 γ ∧ divDrift μ r₀ γ d₀ dstar = 0 ∧
      ∀ d ∈ Set.Icc 0 γ, d ≠ dstar →
        quasiPotential μ r₀ γ d₀ dstar < quasiPotential μ r₀ γ d₀ d := by
  have hd₀ : 0 < d₀ := by linarith
  obtain ⟨dstar, ⟨hmem, heq, hleft_pos, hright_neg⟩, huniq⟩ :=
    sloppy_reader_unique_equilibrium hμ hr₀ hγ h
  have hanti := quasiPotential_strictAntiOn_of_divDrift_pos hγ.ne' hd₀.ne'
    (fun x hx => hleft_pos x ⟨hx.1.le, hx.2⟩)
  have hmono := quasiPotential_strictMonoOn_of_divDrift_neg hγ.ne' hd₀.ne' hright_neg
  refine ⟨dstar, ⟨hmem, heq, ?_⟩, ?_⟩
  · intro d hd hne
    rcases lt_trichotomy d dstar with hlt | rfl | hgt
    · exact hanti ⟨hd.1, hlt.le⟩ ⟨hmem.1.le, le_rfl⟩ hlt
    · exact absurd rfl hne
    · exact hmono ⟨le_rfl, hmem.2.le⟩ ⟨hgt.le, hd.2⟩ hgt
  · intro y ⟨hy_mem, hy_eq, _⟩
    have hy_val : cohesionCurve γ d₀ y = cohesionCurve γ d₀ dstar := by
      rw [(divDrift_eq_zero_iff hγ hr₀ hy_mem.2).mp hy_eq,
          (divDrift_eq_zero_iff hγ hr₀ hmem.2).mp heq]
    exact (cohesionCurve_strictMono_of_ge_quarter hγ h).injOn
      ⟨hy_mem.1.le, hy_mem.2⟩ ⟨hmem.1.le, hmem.2⟩ hy_val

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
  obtain ⟨dS, dP, dT, hS0, hSlo, hPlo, hPhi, hThi, hTγ, eS, eP, eT, b1, b2, b3, b4⟩ :=
    bistable_three_equilibria hμ hr₀ hγ hd₀ h hlow hhigh
  have hanti1 := quasiPotential_strictAntiOn_of_divDrift_pos hγ.ne' hd₀.ne'
    (fun x hx => b1 x ⟨hx.1.le, hx.2⟩)
  have hmono1 := quasiPotential_strictMonoOn_of_divDrift_neg hγ.ne' hd₀.ne' b2
  have hanti2 := quasiPotential_strictAntiOn_of_divDrift_pos hγ.ne' hd₀.ne' b3
  have hmono2 := quasiPotential_strictMonoOn_of_divDrift_neg hγ.ne' hd₀.ne' b4
  have hSP : dS < dP := lt_trans hSlo hPlo
  have hPT : dP < dT := lt_trans hPhi hThi
  have hfwd : 0 < forwardSpeciationBarrier μ r₀ γ d₀ dS dP := by
    unfold forwardSpeciationBarrier
    have hlt := hmono1 ⟨le_rfl, hSP.le⟩ ⟨hSP.le, le_rfl⟩ hSP
    linarith
  have hrev : 0 < reverseFusionBarrier μ r₀ γ d₀ dP dT := by
    unfold reverseFusionBarrier
    have hlt := hanti2 ⟨le_rfl, hPT.le⟩ ⟨hPT.le, le_rfl⟩ hPT
    linarith
  exact ⟨dS, dP, dT, hS0, hSlo, hPlo, hPhi, hThi, hTγ, eS, eP, eT,
    hanti1, hmono1, hanti2, hmono2, hfwd, hrev⟩

/-- **Frozen-tree equilibrium `d_tree` strictly shrinks slightly as recombination rises**
    (`0 < r₁ < r₂ ⟹ d_tree(r₂) < d_tree(r₁)`). -/
theorem tree_eq_strictAnti_in_recomb {μ r₁ r₂ γ d₀ dTree₁ dTree₂ : ℝ}
    (hμ : 0 < μ) (hr₁ : 0 < r₁) (hrlt : r₁ < r₂) (hγ : 0 < γ) (hd₀ : 0 < d₀) (h : d₀ < γ / 4)
    (h1mem : dTree₁ ∈ Set.Ico (critHigh γ d₀) γ)
    (h2mem : dTree₂ ∈ Set.Ico (critHigh γ d₀) γ)
    (h1eq : divDrift μ r₁ γ d₀ dTree₁ = 0)
    (h2eq : divDrift μ r₂ γ d₀ dTree₂ = 0) :
    dTree₂ < dTree₁ := by
  have hr₂ : 0 < r₂ := lt_trans hr₁ hrlt
  have hv1 := (divDrift_eq_zero_iff hγ hr₁ h1mem.2).mp h1eq
  have hv2 := (divDrift_eq_zero_iff hγ hr₂ h2mem.2).mp h2eq
  have hlt_val : cohesionCurve γ d₀ dTree₂ < cohesionCurve γ d₀ dTree₁ := by
    rw [hv1, hv2]
    exact div_lt_div_of_pos_left (by positivity) hr₁ hrlt
  by_contra hge
  push Not at hge
  rcases eq_or_lt_of_le hge with rfl | hgt
  · exact lt_irrefl _ hlt_val
  · have := cohesionCurve_strictMono_right hγ hd₀ h h1mem h2mem hgt
    linarith

/-- Variational increment identity between two recombination rates `r₁` and `r₂`:
    `(U_{r₂}(b) - U_{r₂}(a)) - (U_{r₁}(b) - U_{r₁}(a)) = (r₂ - r₁) (g(a) - g(b))`. -/
theorem quasiPotential_diff_recomb (μ r₁ r₂ γ d₀ a b : ℝ) :
    (quasiPotential μ r₂ γ d₀ b - quasiPotential μ r₂ γ d₀ a) -
      (quasiPotential μ r₁ γ d₀ b - quasiPotential μ r₁ γ d₀ a) =
      (r₂ - r₁) * (exchangePotentialKernel d₀ a - exchangePotentialKernel d₀ b) := by
  unfold quasiPotential
  ring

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
  have hr₂ : 0 < r₂ := lt_trans hr₁ hrlt
  have hhi_lt := critHigh_lt_gamma hγ hd₀
  have hlo_lt_hi := critLow_lt_critHigh hγ h
  -- Ordering: `0 < dStar₂ < dStar₁ < d_lo < dSep₁ < dSep₂ < d_hi`
  have hS_ord : dStar₂ < dStar₁ :=
    star_radius_strictAnti_in_recomb hμ hr₁ hrlt hγ hd₀ h
      ⟨hS1.1.le, hS1.2.le⟩ ⟨hS2.1.le, hS2.2.le⟩ eS1 eS2
  have hP_ord : dSep₁ < dSep₂ :=
    separatrix_strictMono_in_recomb hμ hr₁ hrlt hγ hd₀ h
      ⟨hP1.1.le, hP1.2.le⟩ ⟨hP2.1.le, hP2.2.le⟩ eP1 eP2
  -- Show `divDrift μ r₂ < 0` on `(dStar₂, dSep₂)`, so `U_{r₂}` is strictly increasing on `[dStar₂, dSep₂]`
  have hneg2 : ∀ x ∈ Set.Ioo dStar₂ dSep₂, divDrift μ r₂ γ d₀ x < 0 := by
    intro x hx
    have hxγ : x < γ := lt_trans (lt_trans hx.2 hP2.2) hhi_lt
    rw [divDrift_neg_iff hγ hr₂ hxγ]
    by_cases hle : x ≤ critLow γ d₀
    · rw [← (divDrift_eq_zero_iff hγ hr₂ (lt_trans hS2.2 (lt_trans hlo_lt_hi hhi_lt))).mp eS2]
      exact cohesionCurve_strictMono_left hγ hd₀ h
        ⟨hS2.1.le, hS2.2.le⟩ ⟨by linarith [hS2.1, hx.1], hle⟩ hx.1
    · push Not at hle
      rw [← (divDrift_eq_zero_iff hγ hr₂ (lt_trans hP2.2 hhi_lt)).mp eP2]
      exact cohesionCurve_strictAnti_mid hγ hd₀ h
        ⟨hle.le, (lt_trans hx.2 hP2.2).le⟩ ⟨hP2.1.le, hP2.2.le⟩ hx.2
  have hmono2 := quasiPotential_strictMonoOn_of_divDrift_neg hγ.ne' hd₀.ne' hneg2
  have hS1_lt_P1 : dStar₁ < dSep₁ := lt_trans hS1.2 hP1.1
  have hS2_lt_P2 : dStar₂ < dSep₂ := lt_trans hS_ord (lt_trans hS1_lt_P1 hP_ord)
  -- Variational comparison at the test pair `(dStar₁, dSep₁) ⊂ [dStar₂, dSep₂]`:
  have hU_S : quasiPotential μ r₂ γ d₀ dStar₂ < quasiPotential μ r₂ γ d₀ dStar₁ :=
    hmono2 ⟨le_rfl, hS2_lt_P2.le⟩ ⟨hS_ord.le, (lt_trans hS1_lt_P1 hP_ord).le⟩ hS_ord
  have hU_P : quasiPotential μ r₂ γ d₀ dSep₁ < quasiPotential μ r₂ γ d₀ dSep₂ :=
    hmono2 ⟨(lt_trans hS_ord hS1_lt_P1).le, hP_ord.le⟩ ⟨hS2_lt_P2.le, le_rfl⟩ hP_ord
  -- Kernel tilt across `dStar₁ < dSep₁`:
  have hg_lt : exchangePotentialKernel d₀ dSep₁ < exchangePotentialKernel d₀ dStar₁ :=
    exchangePotentialKernel_strictAntiOn hd₀ hS1.1.le (lt_trans hS1.1 hS1_lt_P1).le hS1_lt_P1
  have hdiff := quasiPotential_diff_recomb μ r₁ r₂ γ d₀ dStar₁ dSep₁
  have hpos_tilt : 0 < (r₂ - r₁) * (exchangePotentialKernel d₀ dStar₁ -
      exchangePotentialKernel d₀ dSep₁) := mul_pos (by linarith) (by linarith)
  unfold forwardSpeciationBarrier
  linarith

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
  have hlo_pos := critLow_pos hγ hd₀
  have hhi_lt := critHigh_lt_gamma hγ hd₀
  have hP_ord : dSep₁ < dSep₂ :=
    separatrix_strictMono_in_recomb hμ hr₁ hrlt hγ hd₀ h
      ⟨hP1.1.le, hP1.2.le⟩ ⟨hP2.1.le, hP2.2.le⟩ eP1 eP2
  have hT_ord : dTree₂ < dTree₁ :=
    tree_eq_strictAnti_in_recomb hμ hr₁ hrlt hγ hd₀ h
      ⟨hT1.1.le, hT1.2⟩ ⟨hT2.1.le, hT2.2⟩ eT1 eT2
  -- Show `divDrift μ r₁ > 0` on `(dSep₁, dTree₁)`, so `U_{r₁}` is strictly decreasing on `[dSep₁, dTree₁]`
  have hpos1 : ∀ x ∈ Set.Ioo dSep₁ dTree₁, 0 < divDrift μ r₁ γ d₀ x := by
    intro x hx
    have hxγ : x < γ := lt_trans hx.2 hT1.2
    rw [divDrift_pos_iff hγ hr₁ hxγ]
    by_cases hle : x ≤ critHigh γ d₀
    · rw [← (divDrift_eq_zero_iff hγ hr₁ (lt_trans hP1.2 hhi_lt)).mp eP1]
      exact cohesionCurve_strictAnti_mid hγ hd₀ h
        ⟨hP1.1.le, hP1.2.le⟩ ⟨(lt_trans hP1.1 hx.1).le, hle⟩ hx.1
    · push Not at hle
      rw [← (divDrift_eq_zero_iff hγ hr₁ hT1.2).mp eT1]
      exact cohesionCurve_strictMono_right hγ hd₀ h
        ⟨hle.le, hxγ⟩ ⟨hT1.1.le, hT1.2⟩ hx.2
  have hanti1 := quasiPotential_strictAntiOn_of_divDrift_pos hγ.ne' hd₀.ne' hpos1
  have hP2_lt_T2 : dSep₂ < dTree₂ := lt_trans hP2.2 hT2.1
  have hP1_lt_T1 : dSep₁ < dTree₁ := lt_trans hP_ord (lt_trans hP2_lt_T2 hT_ord)
  -- Variational comparison on `U_{r₁}` across `[dSep₂, dTree₂] ⊂ [dSep₁, dTree₁]`:
  have hU_P : quasiPotential μ r₁ γ d₀ dSep₂ < quasiPotential μ r₁ γ d₀ dSep₁ :=
    hanti1 ⟨le_rfl, hP1_lt_T1.le⟩ ⟨hP_ord.le, (lt_trans hP2_lt_T2 hT_ord).le⟩ hP_ord
  have hU_T : quasiPotential μ r₁ γ d₀ dTree₁ < quasiPotential μ r₁ γ d₀ dTree₂ :=
    hanti1 ⟨(lt_trans hP_ord hP2_lt_T2).le, hT_ord.le⟩ ⟨hP1_lt_T1.le, le_rfl⟩ hT_ord
  -- Kernel tilt across `dSep₂ < dTree₂`:
  have hP2_pos : 0 < dSep₂ := lt_trans hlo_pos hP2.1
  have hg_lt : exchangePotentialKernel d₀ dTree₂ < exchangePotentialKernel d₀ dSep₂ :=
    exchangePotentialKernel_strictAntiOn hd₀ hP2_pos.le (lt_trans hP2_pos hP2_lt_T2).le hP2_lt_T2
  have hdiff := quasiPotential_diff_recomb μ r₁ r₂ γ d₀ dTree₂ dSep₂
  have hneg_tilt : (r₂ - r₁) * (exchangePotentialKernel d₀ dTree₂ -
      exchangePotentialKernel d₀ dSep₂) < 0 :=
    mul_neg_of_pos_of_neg (by linarith) (by linarith)
  unfold reverseFusionBarrier
  linarith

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
  have hr₂ : 0 < r₂ := lt_trans hr₁ hrlt
  have hlo_lt_hi := critLow_lt_critHigh hγ h
  have hhi_lt := critHigh_lt_gamma hγ hd₀
  have hS_ord : dStar₂ < dStar₁ :=
    star_radius_strictAnti_in_recomb hμ hr₁ hrlt hγ hd₀ h hS1 hS2 eS1 eS2
  have hT_ord : dTree₂ < dTree₁ :=
    tree_eq_strictAnti_in_recomb hμ hr₁ hrlt hγ hd₀ h hT1 hT2 eT1 eT2
  -- `U_{r₂}(dStar₂) < U_{r₂}(dStar₁)` because `divDrift μ r₂ < 0` on `(dStar₂, critLow]`:
  have hneg_S : ∀ x ∈ Set.Ioo dStar₂ dStar₁, divDrift μ r₂ γ d₀ x < 0 := by
    intro x hx
    have hxγ : x < γ := lt_trans (lt_of_lt_of_le hx.2 hS1.2) (lt_trans hlo_lt_hi hhi_lt)
    rw [divDrift_neg_iff hγ hr₂ hxγ,
        ← (divDrift_eq_zero_iff hγ hr₂
          (lt_of_le_of_lt hS2.2 (lt_trans hlo_lt_hi hhi_lt))).mp eS2]
    exact cohesionCurve_strictMono_left hγ hd₀ h hS2
      ⟨le_trans hS2.1 hx.1.le, le_trans hx.2.le hS1.2⟩ hx.1
  have hU_S : quasiPotential μ r₂ γ d₀ dStar₂ < quasiPotential μ r₂ γ d₀ dStar₁ :=
    (quasiPotential_strictMonoOn_of_divDrift_neg hγ.ne' hd₀.ne' hneg_S)
      ⟨le_rfl, hS_ord.le⟩ ⟨hS_ord.le, le_rfl⟩ hS_ord
  -- `U_{r₁}(dTree₁) < U_{r₁}(dTree₂)` because `divDrift μ r₁ > 0` on `[critHigh, dTree₁)`:
  have hpos_T : ∀ x ∈ Set.Ioo dTree₂ dTree₁, 0 < divDrift μ r₁ γ d₀ x := by
    intro x hx
    have hxγ : x < γ := lt_trans hx.2 hT1.2
    rw [divDrift_pos_iff hγ hr₁ hxγ, ← (divDrift_eq_zero_iff hγ hr₁ hT1.2).mp eT1]
    exact cohesionCurve_strictMono_right hγ hd₀ h
      ⟨le_trans hT2.1 hx.1.le, hxγ⟩ hT1 hx.2
  have hU_T : quasiPotential μ r₁ γ d₀ dTree₁ < quasiPotential μ r₁ γ d₀ dTree₂ :=
    (quasiPotential_strictAntiOn_of_divDrift_pos hγ.ne' hd₀.ne' hpos_T)
      ⟨le_rfl, hT_ord.le⟩ ⟨hT_ord.le, le_rfl⟩ hT_ord
  -- Kernel tilt across `dStar₁ ≤ d_lo < d_hi ≤ dTree₂`:
  have hS1_lt_T2 : dStar₁ < dTree₂ :=
    lt_of_le_of_lt hS1.2 (lt_of_lt_of_le hlo_lt_hi hT2.1)
  have hg_lt : exchangePotentialKernel d₀ dTree₂ < exchangePotentialKernel d₀ dStar₁ :=
    exchangePotentialKernel_strictAntiOn hd₀ hS1.1 (le_trans hS1.1 hS1_lt_T2.le) hS1_lt_T2
  have hdiff := quasiPotential_diff_recomb μ r₁ r₂ γ d₀ dStar₁ dTree₂
  have hpos_tilt : 0 < (r₂ - r₁) * (exchangePotentialKernel d₀ dStar₁ -
      exchangePotentialKernel d₀ dTree₂) := mul_pos (by linarith) (by linarith)
  linarith

/-- Elementary right-inverse continuity on `[f(a), f(b)]` for any `StrictMonoOn` function
    `f` on `[a, b]` (`a < b`): requires only order properties of `ℝ`. -/
theorem continuousOn_rightInv_of_strictMonoOn {a b : ℝ} {f g : ℝ → ℝ}
    (_hab : a < b) (hf : StrictMonoOn f (Set.Icc a b))
    (hg : ∀ y ∈ Set.Icc (f a) (f b), g y ∈ Set.Icc a b ∧ f (g y) = y) :
    ContinuousOn g (Set.Icc (f a) (f b)) := by
  rw [Metric.continuousOn_iff]
  intro y₀ hy₀ ε hε
  set x₀ := g y₀ with hx₀_def
  have hx₀ : x₀ ∈ Set.Icc a b := (hg y₀ hy₀).1
  have hfx₀ : f x₀ = y₀ := (hg y₀ hy₀).2
  -- Lower δ₁ > 0 ensuring `y₀ - δ₁ < y ⟹ x₀ - ε < g y`
  have hlow : ∃ δ₁ > 0, ∀ y ∈ Set.Icc (f a) (f b), y₀ - δ₁ < y → x₀ - ε < g y := by
    by_cases hcase : x₀ - ε / 2 ≤ a
    · refine ⟨1, by norm_num, fun y hy _ => ?_⟩
      have hgy : a ≤ g y := (hg y hy).1.1
      linarith
    · push Not at hcase
      set x₁ := x₀ - ε / 2 with hx₁_def
      have hx₁ : x₁ ∈ Set.Icc a b := ⟨hcase.le, by linarith [hx₀.2, hx₁_def]⟩
      have hlt₁ : x₁ < x₀ := by linarith [hx₁_def]
      have hflt₁ : f x₁ < y₀ := by rw [← hfx₀]; exact hf hx₁ hx₀ hlt₁
      refine ⟨y₀ - f x₁, by linarith, fun y hy hgt => ?_⟩
      have hfy : f x₁ < f (g y) := by rw [(hg y hy).2]; linarith
      have hx₁_lt : x₁ < g y := by
        by_contra hle
        push Not at hle
        rcases eq_or_lt_of_le hle with heq | hlt
        · rw [heq] at hfy; exact lt_irrefl _ hfy
        · exact absurd (hf (hg y hy).1 hx₁ hlt) (not_lt.mpr hfy.le)
      linarith [hx₁_def]
  -- Upper δ₂ > 0 ensuring `y < y₀ + δ₂ ⟹ g y < x₀ + ε`
  have hhigh : ∃ δ₂ > 0, ∀ y ∈ Set.Icc (f a) (f b), y < y₀ + δ₂ → g y < x₀ + ε := by
    by_cases hcase : b ≤ x₀ + ε / 2
    · refine ⟨1, by norm_num, fun y hy _ => ?_⟩
      have hgy : g y ≤ b := (hg y hy).1.2
      linarith
    · push Not at hcase
      set x₂ := x₀ + ε / 2 with hx₂_def
      have hx₂ : x₂ ∈ Set.Icc a b := ⟨by linarith [hx₀.1, hx₂_def], hcase.le⟩
      have hlt₂ : x₀ < x₂ := by linarith [hx₂_def]
      have hflt₂ : y₀ < f x₂ := by rw [← hfx₀]; exact hf hx₀ hx₂ hlt₂
      refine ⟨f x₂ - y₀, by linarith, fun y hy hlt => ?_⟩
      have hfy : f (g y) < f x₂ := by rw [(hg y hy).2]; linarith
      have hgy_lt : g y < x₂ := by
        by_contra hge
        push Not at hge
        rcases eq_or_lt_of_le hge with heq | hgt
        · rw [heq] at hfy; exact lt_irrefl _ hfy
        · exact absurd (hf hx₂ (hg y hy).1 hgt) (not_lt.mpr hfy.le)
      linarith [hx₂_def]
  obtain ⟨δ₁, hδ₁, h1⟩ := hlow
  obtain ⟨δ₂, hδ₂, h2⟩ := hhigh
  refine ⟨min δ₁ δ₂, lt_min hδ₁ hδ₂, fun y hy hdist => ?_⟩
  rw [Real.dist_eq] at hdist ⊢
  have habs := abs_lt.mp hdist
  have hd1 : min δ₁ δ₂ ≤ δ₁ := min_le_left _ _
  have hd2 : min δ₁ δ₂ ≤ δ₂ := min_le_right _ _
  have hlo_y := h1 y hy (by linarith)
  have hhi_y := h2 y hy (by linarith)
  exact abs_lt.mpr ⟨by linarith, by linarith⟩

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
  have hlo_pos := critLow_pos hγ hd₀
  have hlo_lt_hi := critLow_lt_critHigh hγ h
  have hhi_lt := critHigh_lt_gamma hγ hd₀
  have hlo_lt_γ : critLow γ d₀ < γ := lt_trans hlo_lt_hi hhi_lt
  have hmin_pos := hMin_pos hγ hd₀ h
  have hmin_lt_max := hMin_lt_hMax hγ hd₀ h
  have hmax_pos := hMax_pos hγ hd₀ h
  set rLo := 2 * μ / hMax γ d₀
  set rHi := 2 * μ / hMin γ d₀
  have hrLo_pos : 0 < rLo := by positivity
  have hrLo_lt_Hi : rLo < rHi := div_lt_div_of_pos_left (by positivity) hmin_pos hmin_lt_max
  -- 1. Locate spinodal companion points `dStar_hi ∈ (0, d_lo)` and `dTree_lo ∈ (d_hi, γ)`
  have hcontL0 : ContinuousOn (cohesionCurve γ d₀) (Set.Icc 0 (critLow γ d₀)) :=
    (cohesionCurve_continuousOn hγ hd₀).mono (fun x hx => ⟨hx.1, lt_of_le_of_lt hx.2 hlo_lt_γ⟩)
  obtain ⟨dStarHi, hdSH_mem, hdSH_eq⟩ := intermediate_value_Icc hlo_pos.le hcontL0
    (show hMin γ d₀ ∈ Set.Icc (cohesionCurve γ d₀ 0) (cohesionCurve γ d₀ (critLow γ d₀)) by
      rw [cohesionCurve_zero]; exact ⟨hmin_pos.le, hmin_lt_max.le⟩)
  have hdSH_pos : 0 < dStarHi := by
    rcases eq_or_lt_of_le hdSH_mem.1 with h0 | hp
    · rw [← h0, cohesionCurve_zero] at hdSH_eq; linarith
    · exact hp
  have hdSH_lt : dStarHi < critLow γ d₀ := by
    rcases eq_or_lt_of_le hdSH_mem.2 with h0 | hlt
    · rw [h0] at hdSH_eq
      change hMax γ d₀ = hMin γ d₀ at hdSH_eq
      linarith
    · exact hlt
  obtain ⟨b, hb, hgt⟩ := exists_cohesionCurve_gt hγ hd₀ hhi_lt (M := hMax γ d₀)
  have hcontR0 : ContinuousOn (cohesionCurve γ d₀) (Set.Icc (critHigh γ d₀) b) :=
    (cohesionCurve_continuousOn hγ hd₀).mono
      (fun x hx => ⟨le_trans (lt_trans hlo_pos hlo_lt_hi).le hx.1, lt_of_le_of_lt hx.2 hb.2⟩)
  obtain ⟨dTreeLo, hdTL_mem, hdTL_eq⟩ := intermediate_value_Icc hb.1.le hcontR0
    (show hMax γ d₀ ∈ Set.Icc (cohesionCurve γ d₀ (critHigh γ d₀)) (cohesionCurve γ d₀ b) from
      ⟨hmin_lt_max.le, hgt.le⟩)
  have hdTL_gt : critHigh γ d₀ < dTreeLo := by
    rcases eq_or_lt_of_le hdTL_mem.1 with h0 | hlt
    · rw [← h0] at hdTL_eq
      change hMin γ d₀ = hMax γ d₀ at hdTL_eq
      linarith
    · exact hlt
  have hdTL_lt : dTreeLo < γ := lt_of_le_of_lt hdTL_mem.2 hb.2
  -- 2. Construct continuous right-inverses `gStar` and `gTree` on `[hMin, hMax]`
  have hmonoL : StrictMonoOn (cohesionCurve γ d₀) (Set.Icc dStarHi (critLow γ d₀)) :=
    (cohesionCurve_strictMono_left hγ hd₀ h).mono
      (fun x hx => ⟨le_trans hdSH_pos.le hx.1, hx.2⟩)
  have hmonoR : StrictMonoOn (cohesionCurve γ d₀) (Set.Icc (critHigh γ d₀) dTreeLo) :=
    (cohesionCurve_strictMono_right hγ hd₀ h).mono
      (fun x hx => ⟨hx.1, lt_of_le_of_lt hx.2 hdTL_lt⟩)
  have hexL : ∀ y ∈ Set.Icc (hMin γ d₀) (hMax γ d₀),
      ∃ x ∈ Set.Icc dStarHi (critLow γ d₀), cohesionCurve γ d₀ x = y := by
    intro y hy
    have hmem : y ∈ Set.Icc (cohesionCurve γ d₀ dStarHi) (cohesionCurve γ d₀ (critLow γ d₀)) := by
      rw [hdSH_eq]; exact hy
    exact intermediate_value_Icc hdSH_lt.le
      (hcontL0.mono (fun x hx => ⟨le_trans hdSH_pos.le hx.1, hx.2⟩)) hmem
  have hexR : ∀ y ∈ Set.Icc (hMin γ d₀) (hMax γ d₀),
      ∃ x ∈ Set.Icc (critHigh γ d₀) dTreeLo, cohesionCurve γ d₀ x = y := by
    intro y hy
    have hmem : y ∈ Set.Icc (cohesionCurve γ d₀ (critHigh γ d₀)) (cohesionCurve γ d₀ dTreeLo) := by
      rw [hdTL_eq]; exact hy
    exact intermediate_value_Icc hdTL_gt.le
      (hcontR0.mono (fun x hx => ⟨hx.1, le_trans hx.2 hdTL_mem.2⟩)) hmem
  classical
  let gStar : ℝ → ℝ := fun y =>
    if hy : y ∈ Set.Icc (hMin γ d₀) (hMax γ d₀) then Classical.choose (hexL y hy) else dStarHi
  let gTree : ℝ → ℝ := fun y =>
    if hy : y ∈ Set.Icc (hMin γ d₀) (hMax γ d₀) then Classical.choose (hexR y hy) else dTreeLo
  have hgStar_spec : ∀ y ∈ Set.Icc (hMin γ d₀) (hMax γ d₀),
      gStar y ∈ Set.Icc dStarHi (critLow γ d₀) ∧ cohesionCurve γ d₀ (gStar y) = y := by
    intro y hy
    simp only [gStar, hy, ↓reduceDIte]
    exact Classical.choose_spec (hexL y hy)
  have hgTree_spec : ∀ y ∈ Set.Icc (hMin γ d₀) (hMax γ d₀),
      gTree y ∈ Set.Icc (critHigh γ d₀) dTreeLo ∧ cohesionCurve γ d₀ (gTree y) = y := by
    intro y hy
    simp only [gTree, hy, ↓reduceDIte]
    exact Classical.choose_spec (hexR y hy)
  have hgStar_cont : ContinuousOn gStar (Set.Icc (hMin γ d₀) (hMax γ d₀)) := by
    have h1 := continuousOn_rightInv_of_strictMonoOn (g := gStar) hdSH_lt hmonoL
    rw [hdSH_eq] at h1
    exact h1 hgStar_spec
  have hgTree_cont : ContinuousOn gTree (Set.Icc (hMin γ d₀) (hMax γ d₀)) := by
    have h1 := continuousOn_rightInv_of_strictMonoOn (g := gTree) hdTL_gt hmonoR
    rw [hdTL_eq] at h1
    exact h1 hgTree_spec
  -- 3. Define continuous well-tilt `W(r) = U_r(gTree(2μ/r)) - U_r(gStar(2μ/r))` on `[rLo, rHi]`
  let yOf : ℝ → ℝ := fun r => 2 * μ / r
  have hyOf_maps : Set.MapsTo yOf (Set.Icc rLo rHi) (Set.Icc (hMin γ d₀) (hMax γ d₀)) := by
    intro r hr
    have hr_pos : 0 < r := lt_of_lt_of_le hrLo_pos hr.1
    refine ⟨?_, ?_⟩
    · have h1 : 2 * μ / rHi ≤ 2 * μ / r :=
        div_le_div_of_nonneg_left (by positivity) hr_pos hr.2
      have h2 : 2 * μ / rHi = hMin γ d₀ := by
        dsimp [rHi]; field_simp [hmin_pos.ne', hμ.ne']
      linarith
    · have h1 : 2 * μ / r ≤ 2 * μ / rLo :=
        div_le_div_of_nonneg_left (by positivity) hrLo_pos hr.1
      have h2 : 2 * μ / rLo = hMax γ d₀ := by
        dsimp [rLo]; field_simp [hmax_pos.ne', hμ.ne']
      linarith
  have hyOf_cont : ContinuousOn yOf (Set.Icc rLo rHi) := by
    apply ContinuousOn.div continuousOn_const continuousOn_id
    intro r hr; exact (lt_of_lt_of_le hrLo_pos hr.1).ne'
  have hdS_cont : ContinuousOn (fun r => gStar (yOf r)) (Set.Icc rLo rHi) :=
    hgStar_cont.comp hyOf_cont hyOf_maps
  have hdT_cont : ContinuousOn (fun r => gTree (yOf r)) (Set.Icc rLo rHi) :=
    hgTree_cont.comp hyOf_cont hyOf_maps
  let W : ℝ → ℝ := fun r =>
    quasiPotential μ r γ d₀ (gTree (yOf r)) - quasiPotential μ r γ d₀ (gStar (yOf r))
  have hU_cont : Continuous (fun p : ℝ × ℝ => quasiPotential μ p.1 γ d₀ p.2) := by
    unfold quasiPotential exchangePotentialKernel
    fun_prop
  have hW_cont : ContinuousOn W (Set.Icc rLo rHi) := by
    have hc1 : ContinuousOn (fun r => quasiPotential μ r γ d₀ (gTree (yOf r))) (Set.Icc rLo rHi) :=
      hU_cont.comp_continuousOn (continuousOn_id.prodMk hdT_cont)
    have hc2 : ContinuousOn (fun r => quasiPotential μ r γ d₀ (gStar (yOf r))) (Set.Icc rLo rHi) :=
      hU_cont.comp_continuousOn (continuousOn_id.prodMk hdS_cont)
    exact hc1.sub hc2
  -- 4. Evaluate spinodal signs: `W(rLo) < 0` and `W(rHi) > 0`
  have hy_rLo : yOf rLo = hMax γ d₀ := by
    dsimp [yOf, rLo]; field_simp [hmax_pos.ne', hμ.ne']
  have hy_rHi : yOf rHi = hMin γ d₀ := by
    dsimp [yOf, rHi]; field_simp [hmin_pos.ne', hμ.ne']
  have hmem_max : hMax γ d₀ ∈ Set.Icc (hMin γ d₀) (hMax γ d₀) := ⟨hmin_lt_max.le, le_rfl⟩
  have hmem_min : hMin γ d₀ ∈ Set.Icc (hMin γ d₀) (hMax γ d₀) := ⟨le_rfl, hmin_lt_max.le⟩
  have hgS_rLo : gStar (hMax γ d₀) = critLow γ d₀ :=
    hmonoL.injOn (hgStar_spec _ hmem_max).1 ⟨hdSH_lt.le, le_rfl⟩ (hgStar_spec _ hmem_max).2
  have hgT_rLo : gTree (hMax γ d₀) = dTreeLo :=
    hmonoR.injOn (hgTree_spec _ hmem_max).1 ⟨hdTL_gt.le, le_rfl⟩
      ((hgTree_spec _ hmem_max).2.trans hdTL_eq.symm)
  have hgS_rHi : gStar (hMin γ d₀) = dStarHi :=
    hmonoL.injOn (hgStar_spec _ hmem_min).1 ⟨le_rfl, hdSH_lt.le⟩
      ((hgStar_spec _ hmem_min).2.trans hdSH_eq.symm)
  have hgT_rHi : gTree (hMin γ d₀) = critHigh γ d₀ :=
    hmonoR.injOn (hgTree_spec _ hmem_min).1 ⟨le_rfl, hdTL_gt.le⟩ (hgTree_spec _ hmem_min).2
  have hW_lo_neg : W rLo < 0 := by
    dsimp [W]
    rw [hy_rLo, hgS_rLo, hgT_rLo]
    have hpos_lo : ∀ x ∈ Set.Ioo (critLow γ d₀) dTreeLo, 0 < divDrift μ rLo γ d₀ x := by
      intro x hx
      have hxγ : x < γ := lt_trans hx.2 hdTL_lt
      rw [divDrift_pos_iff hγ hrLo_pos hxγ]
      change cohesionCurve γ d₀ x < yOf rLo
      rw [hy_rLo]
      by_cases hle : x ≤ critHigh γ d₀
      · exact cohesionCurve_strictAnti_mid hγ hd₀ h
          ⟨le_rfl, hlo_lt_hi.le⟩ ⟨hx.1.le, hle⟩ hx.1
      · push Not at hle
        rw [← hdTL_eq]
        exact hmonoR ⟨hle.le, hx.2.le⟩ ⟨hdTL_gt.le, le_rfl⟩ hx.2
    have hanti := quasiPotential_strictAntiOn_of_divDrift_pos hγ.ne' hd₀.ne' hpos_lo
    have hlt_lo_TL : critLow γ d₀ < dTreeLo := lt_trans hlo_lt_hi hdTL_gt
    have := hanti ⟨le_rfl, hlt_lo_TL.le⟩ ⟨hlt_lo_TL.le, le_rfl⟩ hlt_lo_TL
    linarith
  have hW_hi_pos : 0 < W rHi := by
    dsimp [W]
    rw [hy_rHi, hgS_rHi, hgT_rHi]
    have hrHi_pos : 0 < rHi := lt_trans hrLo_pos hrLo_lt_Hi
    have hneg_hi : ∀ x ∈ Set.Ioo dStarHi (critHigh γ d₀), divDrift μ rHi γ d₀ x < 0 := by
      intro x hx
      have hxγ : x < γ := lt_trans hx.2 hhi_lt
      rw [divDrift_neg_iff hγ hrHi_pos hxγ]
      change yOf rHi < cohesionCurve γ d₀ x
      rw [hy_rHi]
      by_cases hle : x ≤ critLow γ d₀
      · rw [← hdSH_eq]
        exact hmonoL ⟨le_rfl, hdSH_lt.le⟩ ⟨hx.1.le, hle⟩ hx.1
      · push Not at hle
        exact cohesionCurve_strictAnti_mid hγ hd₀ h
          ⟨hle.le, hx.2.le⟩ ⟨hlo_lt_hi.le, le_rfl⟩ hx.2
    have hmono := quasiPotential_strictMonoOn_of_divDrift_neg hγ.ne' hd₀.ne' hneg_hi
    have hlt_SH_hi : dStarHi < critHigh γ d₀ := lt_trans hdSH_lt hlo_lt_hi
    have := hmono ⟨le_rfl, hlt_SH_hi.le⟩ ⟨hlt_SH_hi.le, le_rfl⟩ hlt_SH_hi
    linarith
  -- 5. Apply IVT on `[rLo, rHi]` to obtain `rMax ∈ (rLo, rHi)` with `W rMax = 0`
  obtain ⟨rMax, hrMax_mem, hrMax_zero⟩ := intermediate_value_Icc hrLo_lt_Hi.le hW_cont
    ⟨hW_lo_neg.le, hW_hi_pos.le⟩
  have hrMax_gt : rLo < rMax := by
    rcases eq_or_lt_of_le hrMax_mem.1 with h0 | hlt
    · rw [← h0] at hrMax_zero; linarith
    · exact hlt
  have hrMax_lt : rMax < rHi := by
    rcases eq_or_lt_of_le hrMax_mem.2 with h0 | hlt
    · rw [h0] at hrMax_zero; linarith
    · exact hlt
  have hrMax_pos : 0 < rMax := lt_trans hrLo_pos hrMax_gt
  -- Extract `dStarM` and `dTreeM` at `rMax`
  have hyM_lo : hMin γ d₀ < yOf rMax := by
    rw [← hy_rHi]; exact div_lt_div_of_pos_left (by positivity) hrMax_pos hrMax_lt
  have hyM_hi : yOf rMax < hMax γ d₀ := by
    rw [← hy_rLo]; exact div_lt_div_of_pos_left (by positivity) hrLo_pos hrMax_gt
  have hyM_mem : yOf rMax ∈ Set.Icc (hMin γ d₀) (hMax γ d₀) := ⟨hyM_lo.le, hyM_hi.le⟩
  have hdSM_spec : gStar (yOf rMax) ∈ Set.Icc dStarHi (critLow γ d₀) ∧
      cohesionCurve γ d₀ (gStar (yOf rMax)) = yOf rMax := hgStar_spec (yOf rMax) hyM_mem
  have hdTM_spec : gTree (yOf rMax) ∈ Set.Icc (critHigh γ d₀) dTreeLo ∧
      cohesionCurve γ d₀ (gTree (yOf rMax)) = yOf rMax := hgTree_spec (yOf rMax) hyM_mem
  set dStarM := gStar (yOf rMax)
  set dTreeM := gTree (yOf rMax)
  have hdSM_pos : 0 < dStarM := lt_of_lt_of_le hdSH_pos hdSM_spec.1.1
  have hdSM_lt : dStarM < critLow γ d₀ := by
    rcases eq_or_lt_of_le hdSM_spec.1.2 with heq | hlt
    · have hval : cohesionCurve γ d₀ (gStar (yOf rMax)) = hMax γ d₀ := by
        change cohesionCurve γ d₀ dStarM = hMax γ d₀; rw [heq]; rfl
      linarith [hdSM_spec.2, hyM_hi]
    · exact hlt
  have hdTM_gt : critHigh γ d₀ < dTreeM := by
    rcases eq_or_lt_of_le hdTM_spec.1.1 with heq | hlt
    · have hval : cohesionCurve γ d₀ (gTree (yOf rMax)) = hMin γ d₀ := by
        change cohesionCurve γ d₀ dTreeM = hMin γ d₀; rw [← heq]; rfl
      linarith [hdTM_spec.2, hyM_lo]
    · exact hlt
  have hdTM_lt : dTreeM < γ := lt_of_le_of_lt hdTM_spec.1.2 hdTL_lt
  have eSM : divDrift μ rMax γ d₀ dStarM = 0 :=
    (divDrift_eq_zero_iff hγ hrMax_pos (lt_trans hdSM_lt hlo_lt_γ)).mpr hdSM_spec.2
  have eTM : divDrift μ rMax γ d₀ dTreeM = 0 :=
    (divDrift_eq_zero_iff hγ hrMax_pos hdTM_lt).mpr hdTM_spec.2
  have hU_eq : quasiPotential μ rMax γ d₀ dStarM = quasiPotential μ rMax γ d₀ dTreeM := by
    dsimp [W] at hrMax_zero
    linarith
  refine ⟨rMax, ⟨⟨hrMax_gt, hrMax_lt⟩,
    ⟨dStarM, dTreeM, ⟨hdSM_pos, hdSM_lt⟩, ⟨hdTM_gt, hdTM_lt⟩, eSM, eTM, hU_eq⟩, ?_, ?_⟩, ?_⟩
  · -- Metastable species regime `rLo < r₀ < rMax`
    intro r₀ hr₀ dS hdS dT hdT eS eT
    have hr₀_pos : 0 < r₀ := lt_trans hrLo_pos hr₀.1
    have htilt := well_tilt_strictMono_recomb hμ hr₀_pos hr₀.2 hγ hd₀ h
      ⟨hdS.1.le, hdS.2.le⟩ ⟨hdT.1.le, hdT.2⟩
      ⟨hdSM_pos.le, hdSM_lt.le⟩ ⟨hdTM_gt.le, hdTM_lt⟩ eS eT eSM eTM
    linarith
  · -- Globally stable species regime `rMax < r₀ < rHi`
    intro r₀ hr₀ dS hdS dT hdT eS eT
    have htilt := well_tilt_strictMono_recomb hμ hrMax_pos hr₀.1 hγ hd₀ h
      ⟨hdSM_pos.le, hdSM_lt.le⟩ ⟨hdTM_gt.le, hdTM_lt⟩
      ⟨hdS.1.le, hdS.2.le⟩ ⟨hdT.1.le, hdT.2⟩ eSM eTM eS eT
    linarith
  · -- Uniqueness of `rMax`
    intro r' ⟨hr'_mem, ⟨dS', dT', hdS', hdT', eS', eT', hU'⟩, _, _⟩
    have hr'_pos : 0 < r' := lt_trans hrLo_pos hr'_mem.1
    rcases lt_trichotomy r' rMax with hlt | rfl | hgt
    · have htilt := well_tilt_strictMono_recomb hμ hr'_pos hlt hγ hd₀ h
        ⟨hdS'.1.le, hdS'.2.le⟩ ⟨hdT'.1.le, hdT'.2⟩
        ⟨hdSM_pos.le, hdSM_lt.le⟩ ⟨hdTM_gt.le, hdTM_lt⟩ eS' eT' eSM eTM
      linarith
    · rfl
    · have htilt := well_tilt_strictMono_recomb hμ hrMax_pos hgt hγ hd₀ h
        ⟨hdSM_pos.le, hdSM_lt.le⟩ ⟨hdTM_gt.le, hdTM_lt⟩
        ⟨hdS'.1.le, hdS'.2.le⟩ ⟨hdT'.1.le, hdT'.2⟩ eSM eTM eS' eT'
      linarith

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
  unfold kramersEscapeTime kramersEscapeRate
  have hexp : Real.exp (Ne * nb * dU / σsq) * Real.exp (-(Ne * nb * dU / σsq)) = 1 := by
    rw [← Real.exp_add, add_neg_cancel, Real.exp_zero]
  calc A⁻¹ * Real.exp (Ne * nb * dU / σsq) * (A * Real.exp (-(Ne * nb * dU / σsq)))
      = (A⁻¹ * A) * (Real.exp (Ne * nb * dU / σsq) * Real.exp (-(Ne * nb * dU / σsq))) := by ring
    _ = 1 := by rw [inv_mul_cancel₀ hA, hexp, one_mul]

theorem kramersEscapeTime_gt_prefactor {A Ne nb dU σsq : ℝ}
    (hA : 0 < A) (hNe : 0 < Ne) (hnb : 0 < nb) (hdU : 0 < dU) (hσ : 0 < σsq) :
    A⁻¹ < kramersEscapeTime A Ne nb dU σsq := by
  unfold kramersEscapeTime
  have h1 : 1 < Real.exp (Ne * nb * dU / σsq) :=
    Real.one_lt_exp_iff.mpr (by positivity)
  have hinv : 0 < A⁻¹ := inv_pos.mpr hA
  nlinarith

/-- Larger effective population size `N_e` strictly and exponentially stabilizes
    cohesive species against stochastic escape across `d₊` (equivalently, population
    bottlenecks `N_e₁ < N_e₂` exponentially accelerate speciation escape). -/
theorem kramersEscapeTime_strictMono_Ne {A Ne₁ Ne₂ nb dU σsq : ℝ}
    (hA : 0 < A) (hlt : Ne₁ < Ne₂) (hnb : 0 < nb) (hdU : 0 < dU) (hσ : 0 < σsq) :
    kramersEscapeTime A Ne₁ nb dU σsq < kramersEscapeTime A Ne₂ nb dU σsq := by
  unfold kramersEscapeTime
  apply mul_lt_mul_of_pos_left _ (inv_pos.mpr hA)
  apply Real.exp_lt_exp.mpr
  apply div_lt_div_of_pos_right _ hσ
  exact mul_lt_mul_of_pos_right (mul_lt_mul_of_pos_right hlt hnb) hdU

/-- Partitioning a genome into more recombining blocks `n_b₁ < n_b₂` strictly
    suppresses multi-locus barrier crossing, requiring coordinated multi-block escape. -/
theorem kramersEscapeTime_strictMono_nb {A Ne nb₁ nb₂ dU σsq : ℝ}
    (hA : 0 < A) (hNe : 0 < Ne) (hlt : nb₁ < nb₂) (hdU : 0 < dU) (hσ : 0 < σsq) :
    kramersEscapeTime A Ne nb₁ dU σsq < kramersEscapeTime A Ne nb₂ dU σsq := by
  unfold kramersEscapeTime
  apply mul_lt_mul_of_pos_left _ (inv_pos.mpr hA)
  apply Real.exp_lt_exp.mpr
  apply div_lt_div_of_pos_right _ hσ
  exact mul_lt_mul_of_pos_right (mul_lt_mul_of_pos_left hlt hNe) hdU

/-- Deeper variational barrier `ΔU₁ < ΔU₂` strictly increases Kramers lifetime. -/
theorem kramersEscapeTime_strictMono_barrier {A Ne nb dU₁ dU₂ σsq : ℝ}
    (hA : 0 < A) (hNe : 0 < Ne) (hnb : 0 < nb) (hlt : dU₁ < dU₂) (hσ : 0 < σsq) :
    kramersEscapeTime A Ne nb dU₁ σsq < kramersEscapeTime A Ne nb dU₂ σsq := by
  unfold kramersEscapeTime
  apply mul_lt_mul_of_pos_left _ (inv_pos.mpr hA)
  apply Real.exp_lt_exp.mpr
  apply div_lt_div_of_pos_right _ hσ
  exact mul_lt_mul_of_pos_left hlt (mul_pos hNe hnb)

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
      kramersEscapeTime A Ne nb (forwardSpeciationBarrier μ r₂ γ d₀ dStar₂ dSep₂) σsq :=
  kramersEscapeTime_strictMono_barrier hA hNe hnb
    (forward_barrier_strictMono_recomb hμ hr₁ hrlt hγ hd₀ h hS1 hP1 hS2 hP2 eS1 eP1 eS2 eP2) hσ

/-- **Modular Linkage-Block Rescue Identity:** when recombination partitions a
    chromosome of length `L > 0` into linkage blocks of physical length `ℓ_b > 0`
    (`n_b = L / ℓ_b`), effective population size `N_e(L, L / ℓ_b) = N₀ exp(-κ₀ μ ℓ_b)`
    is **strictly independent of total genome length `L`**. -/
theorem modular_linkage_length_invariant {N₀ κ₀ μ L ℓb : ℝ}
    (hL : 0 < L) (hℓ : 0 < ℓb) :
    modularBgsEffectivePop N₀ κ₀ μ L (L / ℓb) = N₀ * Real.exp (-κ₀ * μ * ℓb) := by
  unfold modularBgsEffectivePop bgsEffectivePop
  have hexp : -(κ₀ / (L / ℓb)) * μ * L = -κ₀ * μ * ℓb := by
    field_simp [hL.ne', hℓ.ne']
  rw [hexp]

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
  have hNeMod : 0 < N₀ * Real.exp (-κ₀ * μ * ℓb) := mul_pos hN (Real.exp_pos _)
  refine ⟨by rw [modular_linkage_length_invariant hL hℓ],
    selUnweightedExp_pos hNeMod hs,
    selUnweightedExp_lt_selWeightedExp hNeMod hs,
    selWeightedExp_lt_half hNeMod hs⟩

/-- Finer modular recombination blocks (`0 < ℓ₂ < ℓ₁`) strictly raise `N_e` and
    strictly boost the length-invariant deep-time reading-depth exponent. -/
theorem finer_modular_blocks_boost_depth_exponent {N₀ κ₀ μ L ℓ₁ ℓ₂ sbar : ℝ}
    (hN : 0 < N₀) (hκ : 0 < κ₀) (hμ : 0 < μ) (hs : 0 < sbar) (hL : 0 < L)
    (hℓ₂ : 0 < ℓ₂) (hlt : ℓ₂ < ℓ₁) :
    selWeightedExp (modularBgsEffectivePop N₀ κ₀ μ L (L / ℓ₁)) sbar <
      selWeightedExp (modularBgsEffectivePop N₀ κ₀ μ L (L / ℓ₂)) sbar := by
  have hℓ₁ : 0 < ℓ₁ := lt_trans hℓ₂ hlt
  rw [modular_linkage_length_invariant hL hℓ₁, modular_linkage_length_invariant hL hℓ₂]
  have hNe1 : 0 < N₀ * Real.exp (-κ₀ * μ * ℓ₁) := mul_pos hN (Real.exp_pos _)
  have hκμ : 0 < κ₀ * μ := mul_pos hκ hμ
  have hNe_lt : N₀ * Real.exp (-κ₀ * μ * ℓ₁) < N₀ * Real.exp (-κ₀ * μ * ℓ₂) :=
    mul_lt_mul_of_pos_left (Real.exp_lt_exp.mpr (by nlinarith)) hN
  exact selWeightedExp_strictMono_Ne hNe1 hNe_lt hs

/-- By contrast, any *fixed* finite block count `n_b > 0` (such as a single linked
    chromosome `n_b = 1`) still suffers complete deep-time exponent collapse as `L → ∞`. -/
theorem fixed_block_count_collapses_as_L_grows {N₀ κ₀ μ nb sbar : ℝ}
    (hN : 0 < N₀) (hκ : 0 < κ₀) (hμ : 0 < μ) (hnb : 0 < nb) (hs : 0 < sbar) :
    Tendsto (fun L : ℝ => selWeightedExp (modularBgsEffectivePop N₀ κ₀ μ L nb) sbar)
      atTop (𝓝 0) :=
  bgs_collapses_weightedExp_to_zero hN (div_pos hκ hnb) hμ hs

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

theorem paretoOptimalRetention_pos : 0 < paretoOptimalRetention :=
  Real.exp_pos _

theorem paretoOptimalRetention_lt_one : paretoOptimalRetention < 1 :=
  Real.exp_lt_one_iff.mpr (by norm_num)

theorem log_paretoOptimalRetention : Real.log paretoOptimalRetention = -(1 / 2 : ℝ) := by
  unfold paretoOptimalRetention
  exact Real.log_exp _

/-- **The Coherence–Legibility State Equation:**
    For every clock rate `ρ` and depth `t`, single-site split Fisher information
    `I(ρ; t, τ) = ρ² τ² exp(-4 ρ t)` and present retention `F = exp(-ρ t)` obey the
    exact dimensionless equation of state `t² · I(ρ; t, τ) = τ² · Ψ(F)`. -/
theorem retention_state_equation (ρ t τ : ℝ) :
    t ^ 2 * siteFisher ρ t τ = τ ^ 2 * retentionInfoCurve (presentRetention ρ t) := by
  unfold siteFisher retentionInfoCurve presentRetention
  rw [Real.log_exp (-ρ * t), ← Real.exp_nat_mul]
  push_cast
  have hexp : (4 : ℝ) * (-ρ * t) = -4 * ρ * t := by ring
  rw [hexp]
  ring

/-- **Stasis limit (`F = 1`, `ρ = 0`):** perfect preservation of the present state
    carries **zero** historical legibility. -/
theorem retentionInfoCurve_one : retentionInfoCurve 1 = 0 := by
  unfold retentionInfoCurve
  simp

/-- Non-asymptotic erasure envelope on `(0, 1]`: `0 ≤ Ψ(F) ≤ F² / e²`. -/
theorem retentionInfoCurve_le_sq_div_e_sq {F : ℝ} (hF0 : 0 < F) (hF1 : F ≤ 1) :
    retentionInfoCurve F ≤ F ^ 2 / Real.exp 1 ^ 2 := by
  set u := -Real.log F
  have hu_nn : 0 ≤ u := by
    have : Real.log F ≤ 0 := Real.log_nonpos hF0.le hF1
    linarith
  have hexp_u : Real.exp (-u) = F := by
    have : -u = Real.log F := by dsimp [u]; ring
    rw [this, Real.exp_log hF0]
  have h1 : u * Real.exp (-u) ≤ (Real.exp 1)⁻¹ := mul_exp_neg_le_inv_e u
  have hprod_nn : 0 ≤ u * Real.exp (-u) := mul_nonneg hu_nn (Real.exp_pos _).le
  have hsq : (u * Real.exp (-u)) ^ 2 ≤ ((Real.exp 1)⁻¹) ^ 2 :=
    pow_le_pow_left₀ hprod_nn h1 2
  rw [hexp_u] at hsq
  have hrew : retentionInfoCurve F = F ^ 2 * (u * F) ^ 2 := by
    unfold retentionInfoCurve
    dsimp [u]
    ring
  rw [hrew]
  calc F ^ 2 * (u * F) ^ 2
      ≤ F ^ 2 * ((Real.exp 1)⁻¹) ^ 2 := mul_le_mul_of_nonneg_left hsq (sq_nonneg F)
    _ = F ^ 2 / Real.exp 1 ^ 2 := by field_simp [(Real.exp_pos 1).ne']

/-- **Amnesia limit (`F → 0⁺`, `ρ t → +∞`):** complete turnover of the present state
    carries **zero** historical legibility (`lim_{F → 0⁺} Ψ(F) = 0`). -/
theorem retentionInfoCurve_tendsto_zero :
    Tendsto retentionInfoCurve (𝓝[>] 0) (𝓝 0) := by
  have htop : Tendsto (fun F : ℝ => F ^ 2 / Real.exp 1 ^ 2) (𝓝[>] 0) (𝓝 0) := by
    have hc : ContinuousAt (fun F : ℝ => F ^ 2 / Real.exp 1 ^ 2) 0 :=
      (show Continuous (fun F : ℝ => F ^ 2 / Real.exp 1 ^ 2) by fun_prop).continuousAt
    simpa using hc.tendsto.mono_left nhdsWithin_le_nhds
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds htop ?_ ?_
  · filter_upwards with F
    unfold retentionInfoCurve
    positivity
  · have hlt1 : ∀ᶠ F : ℝ in 𝓝[>] 0, F ≤ 1 := by
      have h1 : ∀ᶠ F : ℝ in 𝓝 0, F < 1 := eventually_lt_nhds (by norm_num)
      filter_upwards [eventually_nhdsWithin_of_eventually_nhds h1] with F hF
      exact hF.le
    filter_upwards [self_mem_nhdsWithin, hlt1] with F hF0 hF1
    exact retentionInfoCurve_le_sq_div_e_sq hF0 hF1

/-- Exact value at the optimal retention fraction `F* = exp(-1/2)`:
    `Ψ(exp(-1/2)) = 1 / (4 e²)`. -/
theorem retentionInfoCurve_at_opt :
    retentionInfoCurve paretoOptimalRetention = 1 / (4 * Real.exp 1 ^ 2) := by
  unfold retentionInfoCurve
  rw [log_paretoOptimalRetention]
  unfold paretoOptimalRetention
  rw [← Real.exp_nat_mul]
  push_cast
  have h1 : (4 : ℝ) * -(1 / 2 : ℝ) = -2 := by norm_num
  have h2 : Real.exp (-2) = (Real.exp 1 ^ 2)⁻¹ := by
    rw [Real.exp_neg, sq, ← Real.exp_add]
    norm_num
  rw [h1, h2]
  field_simp [(Real.exp_pos 1).ne']
  ring

/-- Exact derivative of the state curve for `F > 0`:
    `Ψ'(F) = 2 F³ (log F) (2 log F + 1)`. -/
theorem retentionInfoCurve_hasDerivAt {F : ℝ} (hF : 0 < F) :
    HasDerivAt retentionInfoCurve (2 * F ^ 3 * Real.log F * (2 * Real.log F + 1)) F := by
  unfold retentionInfoCurve
  have hp : HasDerivAt (fun x : ℝ => x ^ 4) (4 * F ^ 3) F := by
    simpa using (hasDerivAt_pow 4 F)
  have hlog : HasDerivAt Real.log F⁻¹ F := Real.hasDerivAt_log hF.ne'
  have hlog2 : HasDerivAt (fun x : ℝ => (Real.log x) ^ 2) (2 * Real.log F * F⁻¹) F := by
    have hm := (hlog.fun_mul hlog).congr_deriv (show F⁻¹ * Real.log F + Real.log F * F⁻¹ =
      2 * Real.log F * F⁻¹ by ring)
    simpa only [sq] using hm
  refine (hp.fun_mul hlog2).congr_deriv ?_
  have hcancel : F ^ 4 * (2 * Real.log F * F⁻¹) = 2 * F ^ 3 * Real.log F := by
    field_simp [hF.ne']
  rw [hcancel]
  ring

theorem retentionInfoCurve_continuousOn :
    ContinuousOn retentionInfoCurve (Set.Ioi 0) := by
  intro F hF
  exact (retentionInfoCurve_hasDerivAt hF).continuousAt.continuousWithinAt

/-- Below `F* = exp(-1/2)` (the over-erased regime `(0, exp(-1/2)]`), increasing
    present retention strictly increases historical legibility. -/
theorem retentionInfoCurve_strictMonoOn_erasure :
    StrictMonoOn retentionInfoCurve (Set.Ioc 0 paretoOptimalRetention) := by
  apply strictMonoOn_of_deriv_pos (convex_Ioc 0 paretoOptimalRetention)
  · exact retentionInfoCurve_continuousOn.mono
      (fun x hx => hx.1)
  · intro x hx
    rw [interior_Ioc] at hx
    have hx_pos : 0 < x := hx.1
    rw [(retentionInfoCurve_hasDerivAt hx_pos).deriv]
    have hlog_lt : Real.log x < -(1 / 2 : ℝ) := by
      rw [← log_paretoOptimalRetention]
      exact Real.log_lt_log hx_pos hx.2
    have h1 : Real.log x < 0 := by linarith
    have h2 : 2 * Real.log x + 1 < 0 := by linarith
    have h3 : 0 < Real.log x * (2 * Real.log x + 1) := mul_pos_of_neg_of_neg h1 h2
    have h4 : 0 < 2 * x ^ 3 := by positivity
    nlinarith

/-- **The Coherence–Legibility Pareto Frontier:**
    Across the high-retention regime `[exp(-1/2), 1]`, `Ψ` is **strictly decreasing**:
    every gain in present retention `F₁ < F₂ ≤ 1` strictly reduces historical split
    Fisher information `Ψ(F₂) < Ψ(F₁)`, and every gain in historical legibility along
    this frontier strictly costs present retention. -/
theorem retentionInfoCurve_strictAntiOn_pareto :
    StrictAntiOn retentionInfoCurve (Set.Icc paretoOptimalRetention 1) := by
  have hopt_pos := paretoOptimalRetention_pos
  apply strictAntiOn_of_deriv_neg (convex_Icc paretoOptimalRetention 1)
  · exact retentionInfoCurve_continuousOn.mono
      (fun x hx => lt_of_lt_of_le hopt_pos hx.1)
  · intro x hx
    rw [interior_Icc] at hx
    have hx_pos : 0 < x := lt_trans hopt_pos hx.1
    rw [(retentionInfoCurve_hasDerivAt hx_pos).deriv]
    have hlog_gt : -(1 / 2 : ℝ) < Real.log x := by
      rw [← log_paretoOptimalRetention]
      exact Real.log_lt_log hopt_pos hx.1
    have hlog_lt : Real.log x < 0 := Real.log_neg hx_pos hx.2
    have h2 : 0 < 2 * Real.log x + 1 := by linarith
    have hprod : Real.log x * (2 * Real.log x + 1) < 0 := mul_neg_of_neg_of_pos hlog_lt h2
    have h4 : 0 < 2 * x ^ 3 := by positivity
    nlinarith

/-- **Unique global optimum of the state curve on `(0, 1]`:**
    `Ψ(F) ≤ 1 / (4 e²)` for all `F ∈ (0, 1]`, with equality **if and only if**
    `F = exp(-1/2)`. -/
theorem retentionInfoCurve_le_max_and_eq_iff {F : ℝ} (hF0 : 0 < F) (hF1 : F ≤ 1) :
    retentionInfoCurve F ≤ 1 / (4 * Real.exp 1 ^ 2) ∧
    (retentionInfoCurve F = 1 / (4 * Real.exp 1 ^ 2) ↔ F = paretoOptimalRetention) := by
  have hopt_pos := paretoOptimalRetention_pos
  have hopt_lt1 := paretoOptimalRetention_lt_one
  rw [← retentionInfoCurve_at_opt]
  rcases lt_trichotomy F paretoOptimalRetention with hlt | rfl | hgt
  · have hstrict := retentionInfoCurve_strictMonoOn_erasure
      ⟨hF0, hlt.le⟩ ⟨hopt_pos, le_rfl⟩ hlt
    exact ⟨hstrict.le, ⟨fun heq => absurd heq hstrict.ne, fun heq => absurd heq hlt.ne⟩⟩
  · exact ⟨le_rfl, ⟨fun _ => rfl, fun _ => rfl⟩⟩
  · have hstrict := retentionInfoCurve_strictAntiOn_pareto
      ⟨le_rfl, hopt_lt1.le⟩ ⟨hgt.le, hF1⟩ hgt
    exact ⟨hstrict.le, ⟨fun heq => absurd heq hstrict.ne, fun heq => absurd heq hgt.ne'⟩⟩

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
  refine ⟨⟨by unfold siteFisher; ring, retentionInfoCurve_one⟩,
    selWeightedExp_tendsto_zero_neutral hNe,
    ⟨fun d hd => clonal_always_diverges hμ hγ hd,
     fixed_block_count_collapses_as_L_grows hN₀ hκ₀ hμ hnb hsbar⟩,
    ⟨sloppy_reader_single_well hμ hr_sloppy hγ hsloppy,
     (communal_star_unique_equilibrium hμ hr_soup hγ hd₀_sharp hsharp hsoup).1⟩⟩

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
  obtain ⟨dS, dP, dT, hS0, hSlo, hPlo, hPhi, hThi, hTγ, eS, eP, eT, _, _, _, _, hfwd, hrev⟩ :=
    bistable_double_well_landscape hμ hr₀ hγ hd₀ hsharp hlow hhigh
  have hmod := modular_linkage_preserves_depth_exponent
    (κ₀ := κ₀) (μ := μ) hN₀ hsbar hL hℓ
  have hlen := modular_linkage_length_invariant (N₀ := N₀) (κ₀ := κ₀) (μ := μ) hL hℓ
  refine ⟨⟨dS, dP, dT, hS0, lt_trans hSlo hPlo, lt_trans hPhi hThi, hTγ,
      eS, eP, eT, hfwd, hrev⟩,
    exists_unique_maxwell_coexistence hμ hγ hd₀ hsharp,
    ⟨hlen, ?_, ?_, ?_⟩,
    ⟨retention_state_equation ρ t τ, retentionInfoCurve_strictAntiOn_pareto⟩⟩
  · rw [hlen]; exact hmod.2.1
  · rw [hlen]; exact hmod.2.2.1
  · rw [hlen]; exact hmod.2.2.2

/-! ### 5. Concentric-Shell Scale-Invariance Iff Manning Saturation (Paper I §6.4) -/

/-- Manning hyperbolic saturation curvature `κ*(h_nats, n) = (h_nats / (n - 1))²`. -/
noncomputable def manningCurvature (h_nats n : ℝ) : ℝ :=
  (h_nats / (n - 1)) ^ 2

/-- Manning curvature expressed in bits (`h_eff`) and efficiency `η`:
    `κ*(η, h_eff, n) = (η · h_eff · log 2 / (n - 1))²`. -/
noncomputable def manningCurvatureBits (η h_eff n : ℝ) : ℝ :=
  manningCurvature (η * h_eff * Real.log 2) n

/-- Concentric-shell chord scale at radius `R` in `ℍ^n_κ`:
    `shellSisterScale(κ, h_nats, n, R) = sinh(√κ R) · sin(π exp(-h_nats R / (n - 1)))`,
    related to geodesic distance `d(R)` between points at angular separation `2θ(R)` via
    `cosh(√κ d(R)) = 1 + 2 · (shellSisterScale(κ, h_nats, n, R))²`. -/
noncomputable def shellSisterScale (κ h_nats n R : ℝ) : ℝ :=
  Real.sinh (Real.sqrt κ * R) * Real.sin (Real.pi * Real.exp (-(h_nats / (n - 1)) * R))

/-- Derivative of `Real.sin` at `x` from `Complex.sin` and `ExpDeriv`. -/
theorem hasDerivAt_real_sin (x : ℝ) : HasDerivAt Real.sin (Real.cos x) x := by
  have hc : HasStrictDerivAt Complex.sin (Complex.cos x) (x : ℂ) := by
    simp only [Complex.cos, div_eq_mul_inv]
    convert!
      ((((hasStrictDerivAt_id (x : ℂ)).fun_neg.mul_const Complex.I).cexp.sub
                ((hasStrictDerivAt_id (x : ℂ)).mul_const Complex.I).cexp).mul_const
            Complex.I).mul_const
        (2 : ℂ)⁻¹ using 1
    simp only [id]
    rw [sub_mul, mul_assoc, mul_assoc, Complex.I_mul_I, neg_one_mul, neg_neg, mul_one, one_mul,
      mul_assoc, Complex.I_mul_I, mul_neg_one, sub_neg_eq_add, add_comm]
  exact hc.real_of_complex.hasDerivAt

/-- Small-angle limit `lim_{R → +∞} sin(π exp(-γ R)) / (π exp(-γ R)) = 1` for `γ > 0`. -/
theorem tendsto_sin_div_pi_exp_neg {γ : ℝ} (hγ : 0 < γ) :
    Tendsto (fun R : ℝ =>
      Real.sin (Real.pi * Real.exp (-γ * R)) / (Real.pi * Real.exp (-γ * R)))
      atTop (𝓝 1) := by
  have hslope : Tendsto (fun θ : ℝ => Real.sin θ / θ) (𝓝[≠] 0) (𝓝 1) := by
    have hd := (hasDerivAt_real_sin 0).tendsto_slope_zero
    simpa [div_eq_inv_mul, Real.cos_zero, Real.sin_zero] using hd
  have hexp0 : Tendsto (fun R : ℝ => Real.pi * Real.exp (-γ * R)) atTop (𝓝 0) := by
    have hneg : Tendsto (fun R : ℝ => -γ * R) atTop atBot := by
      have h1 : Tendsto (fun R : ℝ => -(γ * R)) atTop atBot :=
        tendsto_neg_atTop_atBot.comp (tendsto_id.const_mul_atTop hγ)
      exact h1.congr (fun R => by ring)
    simpa using (Real.tendsto_exp_atBot.comp hneg).const_mul Real.pi
  have hne : ∀ᶠ R : ℝ in atTop, Real.pi * Real.exp (-γ * R) ∈ ({0} : Set ℝ)ᶜ := by
    filter_upwards with R
    simp only [Set.mem_compl_iff, Set.mem_singleton_iff]
    exact (mul_pos Real.pi_pos (Real.exp_pos _)).ne'
  exact hslope.comp (tendsto_nhdsWithin_iff.mpr ⟨hexp0, hne⟩)

/-- Algebraic factorization separating radial growth `sinh(α R) exp(-γ R)` from `sin(θ) / θ`. -/
theorem shellSisterScale_factor {κ h_nats n R : ℝ} :
    let α := Real.sqrt κ
    let γ := h_nats / (n - 1)
    let θ := Real.pi * Real.exp (-γ * R)
    shellSisterScale κ h_nats n R =
      (Real.pi / 2) * (Real.exp ((α - γ) * R) - Real.exp (-(α + γ) * R)) *
        (Real.sin θ / θ) := by
  intro α γ θ
  unfold shellSisterScale
  rw [Real.sinh_eq]
  have hnegγ : -(h_nats / (n - 1)) * R = -γ * R := rfl
  rw [hnegγ]
  change (Real.exp (α * R) - Real.exp (-(α * R))) / 2 * Real.sin θ =
    Real.pi / 2 * (Real.exp ((α - γ) * R) - Real.exp (-(α + γ) * R)) * (Real.sin θ / θ)
  have he1 : Real.exp ((α - γ) * R) = Real.exp (α * R) * Real.exp (-γ * R) := by
    rw [← Real.exp_add]; congr 1; ring
  have he2 : Real.exp (-(α + γ) * R) = Real.exp (-(α * R)) * Real.exp (-γ * R) := by
    rw [← Real.exp_add]; congr 1; ring
  rw [he1, he2]
  dsimp [θ]
  field_simp [Real.pi_pos.ne', (Real.exp_pos (-γ * R)).ne']

/-- Under-curved regime (`κ < (h_nats / (n - 1))²`): chord scale collapses to `0` as `R → +∞`. -/
theorem shellSisterScale_tendsto_zero_of_lt {κ h_nats n : ℝ}
    (hκ : 0 < κ) (hh : 0 < h_nats) (hn : 1 < n)
    (hlt : κ < manningCurvature h_nats n) :
    Tendsto (shellSisterScale κ h_nats n) atTop (𝓝 0) := by
  set α := Real.sqrt κ
  set γ := h_nats / (n - 1)
  have hγ_pos : 0 < γ := div_pos hh (by linarith)
  have hα_pos : 0 < α := Real.sqrt_pos.mpr hκ
  have hα_lt_γ : α < γ := by
    unfold manningCurvature at hlt
    have h1 : Real.sqrt κ < Real.sqrt (γ ^ 2) := Real.sqrt_lt_sqrt hκ.le hlt
    rwa [Real.sqrt_sq hγ_pos.le] at h1
  have h1 : Tendsto (fun R : ℝ => Real.exp ((α - γ) * R)) atTop (𝓝 0) := by
    have hneg : Tendsto (fun R : ℝ => (α - γ) * R) atTop atBot := by
      have hd : 0 < γ - α := by linarith
      have hb : Tendsto (fun R : ℝ => -((γ - α) * R)) atTop atBot :=
        tendsto_neg_atTop_atBot.comp (tendsto_id.const_mul_atTop hd)
      exact hb.congr (fun R => by ring)
    exact Real.tendsto_exp_atBot.comp hneg
  have h2 : Tendsto (fun R : ℝ => Real.exp (-(α + γ) * R)) atTop (𝓝 0) := by
    have hneg : Tendsto (fun R : ℝ => -(α + γ) * R) atTop atBot := by
      have hs : 0 < α + γ := by linarith
      have hb : Tendsto (fun R : ℝ => -((α + γ) * R)) atTop atBot :=
        tendsto_neg_atTop_atBot.comp (tendsto_id.const_mul_atTop hs)
      exact hb.congr (fun R => by ring)
    exact Real.tendsto_exp_atBot.comp hneg
  have hsin := tendsto_sin_div_pi_exp_neg hγ_pos
  have hprod := ((h1.sub h2).const_mul (Real.pi / 2)).mul hsin
  have hzero : Real.pi / 2 * (0 - 0) * 1 = (0 : ℝ) := by ring
  rw [hzero] at hprod
  refine hprod.congr (fun R => ?_)
  have hf := shellSisterScale_factor (κ := κ) (h_nats := h_nats) (n := n) (R := R)
  dsimp only at hf
  linarith [hf]

/-- Critical saturation (`κ = (h_nats / (n - 1))²`): chord scale converges to `π / 2`. -/
theorem shellSisterScale_tendsto_pi_div_two_of_eq {κ h_nats n : ℝ}
    (hh : 0 < h_nats) (hn : 1 < n)
    (heq : κ = manningCurvature h_nats n) :
    Tendsto (shellSisterScale κ h_nats n) atTop (𝓝 (Real.pi / 2)) := by
  set γ := h_nats / (n - 1)
  have hγ_pos : 0 < γ := div_pos hh (by linarith)
  have hα_eq : Real.sqrt κ = γ := by
    rw [heq, manningCurvature, Real.sqrt_sq hγ_pos.le]
  have h2 : Tendsto (fun R : ℝ => Real.exp (-(Real.sqrt κ + γ) * R)) atTop (𝓝 0) := by
    have hneg : Tendsto (fun R : ℝ => -(Real.sqrt κ + γ) * R) atTop atBot := by
      have hs : 0 < Real.sqrt κ + γ := by linarith [hα_eq, hγ_pos]
      have hb : Tendsto (fun R : ℝ => -((Real.sqrt κ + γ) * R)) atTop atBot :=
        tendsto_neg_atTop_atBot.comp (tendsto_id.const_mul_atTop hs)
      exact hb.congr (fun R => by ring)
    exact Real.tendsto_exp_atBot.comp hneg
  have h1 : Tendsto (fun R : ℝ => Real.exp ((Real.sqrt κ - γ) * R)) atTop (𝓝 1) := by
    have hcon : (fun R : ℝ => Real.exp ((Real.sqrt κ - γ) * R)) = fun _ => (1 : ℝ) := by
      ext R; rw [hα_eq, sub_self, zero_mul, Real.exp_zero]
    rw [hcon]; exact tendsto_const_nhds
  have hsin := tendsto_sin_div_pi_exp_neg hγ_pos
  have hprod := ((h1.sub h2).const_mul (Real.pi / 2)).mul hsin
  have htarget : Real.pi / 2 * (1 - 0) * 1 = Real.pi / 2 := by ring
  rw [htarget] at hprod
  refine hprod.congr (fun R => ?_)
  have hf := shellSisterScale_factor (κ := κ) (h_nats := h_nats) (n := n) (R := R)
  dsimp only at hf
  linarith [hf]

/-- Over-curved regime (`κ > (h_nats / (n - 1))²`): chord scale diverges to `+∞` as `R → +∞`. -/
theorem shellSisterScale_tendsto_atTop_of_gt {κ h_nats n : ℝ}
    (hh : 0 < h_nats) (hn : 1 < n)
    (hgt : manningCurvature h_nats n < κ) :
    Tendsto (shellSisterScale κ h_nats n) atTop atTop := by
  set α := Real.sqrt κ
  set γ := h_nats / (n - 1)
  have hγ_pos : 0 < γ := div_pos hh (by linarith)
  have hκ_pos : 0 < κ := lt_trans (by unfold manningCurvature; positivity) hgt
  have hγ_lt_α : γ < α := by
    unfold manningCurvature at hgt
    have h1 : Real.sqrt (γ ^ 2) < Real.sqrt κ := Real.sqrt_lt_sqrt (sq_nonneg γ) hgt
    rwa [Real.sqrt_sq hγ_pos.le] at h1
  have hgap : 0 < α - γ := by linarith
  have hexp_top : Tendsto (fun R : ℝ => Real.exp ((α - γ) * R)) atTop atTop :=
    Real.tendsto_exp_atTop.comp (tendsto_id.const_mul_atTop hgap)
  have hsin := tendsto_sin_div_pi_exp_neg hγ_pos
  have hsin_half : ∀ᶠ R : ℝ in atTop,
      (1 / 2 : ℝ) ≤ Real.sin (Real.pi * Real.exp (-γ * R)) /
        (Real.pi * Real.exp (-γ * R)) := by
    have hev : ∀ᶠ y : ℝ in 𝓝 (1 : ℝ), (1 / 2 : ℝ) < y := eventually_gt_nhds (by norm_num)
    filter_upwards [hsin.eventually hev] with R hR
    exact hR.le
  have hlow_top : Tendsto (fun R : ℝ => (Real.pi / 4) * (Real.exp ((α - γ) * R) - 1))
      atTop atTop :=
    (tendsto_atTop_add_const_right atTop (-1 : ℝ) hexp_top).const_mul_atTop
      (by positivity : 0 < Real.pi / 4)
  refine tendsto_atTop_mono' atTop ?_ hlow_top
  filter_upwards [eventually_gt_atTop (0 : ℝ), hsin_half] with R hR_pos hsin_ge
  have hf := shellSisterScale_factor (κ := κ) (h_nats := h_nats) (n := n) (R := R)
  dsimp only at hf
  rw [hf]
  have h2_le_one : Real.exp (-(α + γ) * R) ≤ 1 := by
    apply Real.exp_le_one_iff.mpr
    have hs : 0 < α + γ := by linarith
    nlinarith
  have h1_ge_one : 1 ≤ Real.exp ((α - γ) * R) := by
    apply Real.one_le_exp; nlinarith
  have hdiff_nn : 0 ≤ Real.exp ((α - γ) * R) - 1 := by linarith
  have hdiff_ge : Real.exp ((α - γ) * R) - 1 ≤
      Real.exp ((α - γ) * R) - Real.exp (-(α + γ) * R) := by linarith
  have hpi_pos : 0 ≤ Real.pi / 2 := by positivity
  calc (Real.pi / 4) * (Real.exp ((α - γ) * R) - 1)
      = (Real.pi / 2) * (Real.exp ((α - γ) * R) - 1) * (1 / 2) := by ring
    _ ≤ (Real.pi / 2) * (Real.exp ((α - γ) * R) - Real.exp (-(α + γ) * R)) * (1 / 2) := by
        nlinarith
    _ ≤ (Real.pi / 2) * (Real.exp ((α - γ) * R) - Real.exp (-(α + γ) * R)) *
          (Real.sin (Real.pi * Real.exp (-γ * R)) / (Real.pi * Real.exp (-γ * R))) :=
        mul_le_mul_of_nonneg_left hsin_ge (mul_nonneg hpi_pos (by linarith))

/-- **Concentric-Shell Scale-Invariance Equivalence (`Proposition 6.2` of Paper I):**
    For `κ > 0`, `η > 0`, `h_eff > 0` (in bits), and `n > 1`, the concentric-shell chord
    scale converges to a finite positive limit `L > 0` as `R → +∞` **if and only if**
    `κ = (η · h_eff · log 2 / (n - 1))²` (in which case `L = π / 2`). -/
theorem shellSisterScale_nondegenerate_iff_manning {κ η h_eff n : ℝ}
    (hκ : 0 < κ) (hη : 0 < η) (hh : 0 < h_eff) (hn : 1 < n) :
    (∃ L : ℝ, 0 < L ∧
      Tendsto (shellSisterScale κ (η * h_eff * Real.log 2) n) atTop (𝓝 L)) ↔
      κ = manningCurvatureBits η h_eff n := by
  have hlog2 : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have hhnats : 0 < η * h_eff * Real.log 2 := by positivity
  unfold manningCurvatureBits
  constructor
  · rintro ⟨L, hL_pos, hL_tend⟩
    rcases lt_trichotomy κ (manningCurvature (η * h_eff * Real.log 2) n) with hlt | heq | hgt
    · have h0 := shellSisterScale_tendsto_zero_of_lt hκ hhnats hn hlt
      have hL0 : L = 0 := tendsto_nhds_unique hL_tend h0
      linarith
    · exact heq
    · have htop := shellSisterScale_tendsto_atTop_of_gt hhnats hn hgt
      have hev1 : ∀ᶠ R : ℝ in atTop, L + 1 < shellSisterScale κ (η * h_eff * Real.log 2) n R :=
        htop.eventually (eventually_gt_atTop (L + 1))
      have hev2 : ∀ᶠ R : ℝ in atTop, shellSisterScale κ (η * h_eff * Real.log 2) n R < L + 1 :=
        hL_tend.eventually (eventually_lt_nhds (by linarith))
      obtain ⟨R₀, h1, h2⟩ := (hev1.and hev2).exists
      linarith
  · intro heq
    exact ⟨Real.pi / 2, by positivity, shellSisterScale_tendsto_pi_div_two_of_eq hhnats hn heq⟩

end ActiveGeometry.ConservationLaw
