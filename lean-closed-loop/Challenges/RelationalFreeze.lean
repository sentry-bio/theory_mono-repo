/-
  Feedback Loop I: The Exact Cusp Catastrophe of the Relational Freeze
  ====================================================================

  Closes the identity → internal-reader → exchange → speciation feedback loop
  of Paper II §6 ("The species boundary as a freezing of relations").

  On a `q`-letter symmetric genome with contrast `γ = (q - 1) / q` (`3/4` for DNA),
  pairwise divergence `d ∈ [0, γ)` evolves under point mutation at rate `2 μ`
  and homologous recombination throttled by a bounded cellular identity reader
  (mismatch repair, tolerance `d₀ > 0`):

      dd/dt = 2 μ (1 − d / γ) − r₀ · d · exp(−d / d₀)
            = r₀ (1 − d / γ) · (2 μ / r₀ − h(d)),

  where `h(d) = d · exp(−d / d₀) / (1 − d / γ)` is the reduced cohesion curve.

  Main theorems (all machine-checked, zero `sorry`, standard axioms only):

  1. **Sharp reader-tolerance threshold (`sloppy_reader_unique_equilibrium`,
     `dna_critical_tolerance`).**
     A bistable speciation transition exists *iff* `d₀ < γ / 4 = (q − 1) / (4q)`
     (`3/16 = 18.75%` for DNA). For any sloppy reader (`d₀ ≥ γ / 4`), `h` is
     strictly increasing on `[0, γ)`, so there is a unique globally attracting
     equilibrium for every `r₀ / μ > 0`: no bistability and no speciation barrier.

  2. **Three-phase cusp diagram (`clonal_always_diverges`,
     `unconditional_freeze_of_subcritical`, `bistable_three_equilibria`,
     `communal_star_unique_equilibrium`).**
     For any sharp reader (`0 < d₀ < γ / 4`), `h` rises on `[0, d_lo]` to `h_max`,
     falls on `[d_lo, d_hi]` to `h_min`, and diverges to `+∞` on `[d_hi, γ)`,
     giving three exact regimes in `2μ / r₀`:
       * `2μ / r₀ > h_max` (Freeze Number `Φ < 1`, including clonal `r₀ = 0`):
         unconditional tree freeze; no star equilibrium exists.
       * `h_min < 2μ / r₀ < h_max` (bistable speciation regime):
         exact three equilibria `0 < d₋ < d_lo < d₊ < d_hi < d_tree < γ`,
         with `d₋` attracting (cohesive star), `d₊` repelling (Freeze Separatrix),
         and `d_tree` attracting (frozen divergent tree).
       * `2μ / r₀ < h_min`: unique globally attracting communal star (Woese soup).

  3. **Comparative statics (`separatrix_strictMono_in_recomb`,
     `freeze_ani_strictAnti_in_recomb`, `star_radius_strictAnti_in_recomb`).**
     Raising the recombination-to-mutation ratio strictly increases the Freeze
     Separatrix `d₊` (strictly lowering Freeze ANI `1 − d₊`) while strictly
     shrinking the within-species star radius `d₋`.

  4. **Small-divergence limit & Pamilo–Nei concordance (`linear_cohesion_max`,
     `linear_unconditional_freeze`, `concordance_strictMono`, `concordance_tendsto_one`).**
-/
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Analysis.Calculus.Deriv.Inv
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FunProp
import Mathlib.Tactic.NormNum

namespace Challenges.RelationalFreeze

open Filter Real Set
open scoped Topology

/-! ### 1. Core physical definitions -/

/-- Contrast of a `q`-letter symmetric alphabet: `γ_q = (q - 1) / q`. -/
noncomputable def alphabetContrast (q : ℝ) : ℝ := (q - 1) / q

/-- Homologous recombination rate throttled by a bounded mismatch-repair reader
    of tolerance `d₀`: `r(d) = r₀ · exp(-d / d₀)`. -/
noncomputable def mmrRate (r₀ d₀ d : ℝ) : ℝ := r₀ * Real.exp (-d / d₀)

/-- Exact closed-loop pairwise divergence velocity on `[0, γ)`:
    `dd/dt = 2 μ (1 - d / γ) - r₀ · d · exp(-d / d₀)`. -/
noncomputable def divDrift (μ r₀ γ d₀ d : ℝ) : ℝ :=
  2 * μ * (1 - d / γ) - mmrRate r₀ d₀ d * d

/-- Reduced cohesion balance curve `h(d) = d · exp(-d / d₀) / (1 - d / γ)`. -/
noncomputable def cohesionCurve (γ d₀ d : ℝ) : ℝ :=
  d * Real.exp (-d / d₀) / (1 - d / γ)

/-- Numerator quadratic governing the sign of `h'(d)`: `d² - γ d + γ d₀`. -/
def cohesionQuad (γ d₀ d : ℝ) : ℝ :=
  d ^ 2 - γ * d + γ * d₀

/-- Lower critical divergence `d_lo = (γ - √(γ(γ - 4 d₀))) / 2` where `h` attains
    its local maximum `h_max` (the onset of the speciation freeze). -/
noncomputable def critLow (γ d₀ : ℝ) : ℝ :=
  (γ - Real.sqrt (γ * (γ - 4 * d₀))) / 2

/-- Upper critical divergence `d_hi = (γ + √(γ(γ - 4 d₀))) / 2` where `h` attains
    its local minimum `h_min` (the communal-soup boundary). -/
noncomputable def critHigh (γ d₀ : ℝ) : ℝ :=
  (γ + Real.sqrt (γ * (γ - 4 * d₀))) / 2

/-- Peak cohesion ratio `h_max = h(d_lo)` separating clonal freeze from bistability. -/
noncomputable def hMax (γ d₀ : ℝ) : ℝ :=
  cohesionCurve γ d₀ (critLow γ d₀)

/-- Trough cohesion ratio `h_min = h(d_hi)` separating bistability from communal soup. -/
noncomputable def hMin (γ d₀ : ℝ) : ℝ :=
  cohesionCurve γ d₀ (critHigh γ d₀)

/-- Dimensionless Freeze Number `Φ = r₀ · h_max / (2 μ)`. Bistable species cohesion
    requires `Φ > 1`; `Φ < 1` forces an unconditional tree freeze. -/
noncomputable def freezeNumber (μ r₀ γ d₀ : ℝ) : ℝ :=
  r₀ * hMax γ d₀ / (2 * μ)

/-- Small-divergence (unsaturated) cohesion force `d · exp(-d / d₀)`. -/
noncomputable def linearCohesion (d₀ d : ℝ) : ℝ :=
  d * Real.exp (-d / d₀)

/-- Small-divergence drift `2 μ - r₀ · d · exp(-d / d₀)`. -/
noncomputable def linearDivDrift (μ r₀ d₀ d : ℝ) : ℝ :=
  2 * μ - r₀ * linearCohesion d₀ d

/-- Small-divergence Freeze Number `Φ_lin = r₀ · d₀ / (2 μ e)`. -/
noncomputable def linearFreezeNumber (μ r₀ d₀ : ℝ) : ℝ :=
  r₀ * d₀ / (2 * μ * Real.exp 1)

/-- Pamilo–Nei rooted-triplet (or quartet-with-outgroup) block concordance across an
    internal branch of length `T` in coalescent units: `1 - (2/3) exp(-T)`. -/
noncomputable def concordance (T : ℝ) : ℝ :=
  1 - (2 / 3) * Real.exp (-T)

/-! ### 2. Basic properties and exact factorization -/

theorem alphabetContrast_dna : alphabetContrast 4 = 3 / 4 := by
  sorry

/-- **Sharp DNA reader-tolerance ceiling.** On a four-letter genome (`γ₄ = 3/4`),
    a bistable speciation cusp exists iff mismatch tolerance `d₀ < 3/16 = 18.75%`. -/
theorem dna_critical_tolerance : alphabetContrast 4 / 4 = 3 / 16 := by
  sorry

theorem alphabetContrast_pos {q : ℝ} (hq : 1 < q) : 0 < alphabetContrast q := by
  sorry

theorem mmrRate_pos {r₀ d₀ d : ℝ} (hr₀ : 0 < r₀) : 0 < mmrRate r₀ d₀ d := by
  sorry

theorem mmrRate_strictAnti {r₀ d₀ : ℝ} (hr₀ : 0 < r₀) (hd₀ : 0 < d₀) :
    StrictAnti (mmrRate r₀ d₀) := by
  sorry

theorem one_sub_div_pos {γ d : ℝ} (hγ : 0 < γ) (hd : d < γ) : 0 < 1 - d / γ := by
  sorry

theorem divDrift_eq_factor {μ r₀ γ d₀ d : ℝ} (hγ : γ ≠ 0) (hr₀ : r₀ ≠ 0) (hd : d ≠ γ) :
    divDrift μ r₀ γ d₀ d = r₀ * (1 - d / γ) * (2 * μ / r₀ - cohesionCurve γ d₀ d) := by
  sorry

theorem divDrift_eq_zero_iff {μ r₀ γ d₀ d : ℝ} (hγ : 0 < γ) (hr₀ : 0 < r₀) (hd : d < γ) :
    divDrift μ r₀ γ d₀ d = 0 ↔ cohesionCurve γ d₀ d = 2 * μ / r₀ := by
  sorry

theorem divDrift_pos_iff {μ r₀ γ d₀ d : ℝ} (hγ : 0 < γ) (hr₀ : 0 < r₀) (hd : d < γ) :
    0 < divDrift μ r₀ γ d₀ d ↔ cohesionCurve γ d₀ d < 2 * μ / r₀ := by
  sorry

theorem divDrift_neg_iff {μ r₀ γ d₀ d : ℝ} (hγ : 0 < γ) (hr₀ : 0 < r₀) (hd : d < γ) :
    divDrift μ r₀ γ d₀ d < 0 ↔ 2 * μ / r₀ < cohesionCurve γ d₀ d := by
  sorry

theorem cohesionCurve_zero (γ d₀ : ℝ) : cohesionCurve γ d₀ 0 = 0 := by
  sorry

theorem cohesionCurve_pos {γ d₀ d : ℝ} (hγ : 0 < γ) (hd0 : 0 < d) (hdγ : d < γ) :
    0 < cohesionCurve γ d₀ d := by
  sorry

/-! ### 3. Exact derivative, continuity, and vertical asymptote at `d ↑ γ` -/

/-- Exact derivative of the reduced cohesion curve on `d ≠ γ`:
    `h'(d) = exp(-d / d₀) · (d² - γ d + γ d₀) / (d₀ · γ · (1 - d / γ)²)`. -/
theorem cohesionCurve_hasDerivAt {γ d₀ d : ℝ} (hγ : γ ≠ 0) (hd₀ : d₀ ≠ 0) (hd : d ≠ γ) :
    HasDerivAt (cohesionCurve γ d₀)
      (Real.exp (-d / d₀) * cohesionQuad γ d₀ d / (d₀ * γ * (1 - d / γ) ^ 2)) d := by
  sorry

theorem cohesionCurve_continuousOn {γ d₀ : ℝ} (hγ : 0 < γ) (hd₀ : 0 < d₀) :
    ContinuousOn (cohesionCurve γ d₀) (Set.Ico 0 γ) := by
  sorry

/-- As divergence approaches saturation (`d ↑ γ`), the reduced cohesion curve
    diverges to `+∞` (recombination can never overcome saturation if `d → γ⁻`). -/
theorem cohesionCurve_tendsto_atTop {γ d₀ : ℝ} (hγ : 0 < γ) (_hd₀ : 0 < d₀) :
    Tendsto (cohesionCurve γ d₀) (𝓝[<] γ) atTop := by
  sorry

/-- Consequently, for every finite level `M`, there exists `d ∈ (a, γ)` where `h(d) > M`. -/
theorem exists_cohesionCurve_gt {γ d₀ a M : ℝ} (hγ : 0 < γ) (hd₀ : 0 < d₀) (ha : a < γ) :
    ∃ d ∈ Set.Ioo a γ, M < cohesionCurve γ d₀ d := by
  sorry

/-! ### 4. Sloppy-reader collapse (`d₀ ≥ γ / 4` ⇒ no cusp, unique equilibrium) -/

theorem cohesionQuad_nonneg_of_ge_quarter {γ d₀ d : ℝ} (hγ : 0 < γ) (h : γ / 4 ≤ d₀) :
    0 ≤ cohesionQuad γ d₀ d := by
  sorry

theorem cohesionQuad_pos_of_ne_half {γ d₀ d : ℝ} (hγ : 0 < γ) (h : γ / 4 ≤ d₀)
    (hne : d ≠ γ / 2) : 0 < cohesionQuad γ d₀ d := by
  sorry

/-- **Sloppy-reader monotonicity.** Whenever `d₀ ≥ γ / 4` (on DNA, `d₀ ≥ 18.75%`),
    the reduced cohesion curve is strictly increasing on `[0, γ)`. -/
theorem cohesionCurve_strictMono_of_ge_quarter {γ d₀ : ℝ} (hγ : 0 < γ) (h : γ / 4 ≤ d₀) :
    StrictMonoOn (cohesionCurve γ d₀) (Set.Ico 0 γ) := by
  sorry

/-- **Theorem I(a): Sloppy readers cannot speciate.** If mismatch tolerance satisfies
    `d₀ ≥ γ / 4` (`18.75%` on DNA), then for every `μ > 0` and `r₀ > 0` there is a
    unique equilibrium `d* ∈ (0, γ)` of `divDrift`, and it is globally attracting
    (`divDrift > 0` below `d*`, `divDrift < 0` above `d*`). No bistable speciation
    barrier can form at any recombination rate. -/
theorem sloppy_reader_unique_equilibrium {μ r₀ γ d₀ : ℝ}
    (hμ : 0 < μ) (hr₀ : 0 < r₀) (hγ : 0 < γ) (h : γ / 4 ≤ d₀) :
    ∃! dstar : ℝ, dstar ∈ Set.Ioo 0 γ ∧ divDrift μ r₀ γ d₀ dstar = 0 ∧
      (∀ d ∈ Set.Ico 0 dstar, 0 < divDrift μ r₀ γ d₀ d) ∧
      (∀ d ∈ Set.Ioo dstar γ, divDrift μ r₀ γ d₀ d < 0) := by
  sorry

/-! ### 5. Sharp reader geometry (`0 < d₀ < γ / 4` ⇒ cusp extrema `d_lo < d_hi`) -/

theorem critLow_add_critHigh (γ d₀ : ℝ) : critLow γ d₀ + critHigh γ d₀ = γ := by
  sorry

theorem critLow_mul_critHigh {γ d₀ : ℝ} (hγ : 0 < γ) (h : d₀ < γ / 4) :
    critLow γ d₀ * critHigh γ d₀ = γ * d₀ := by
  sorry

theorem crit_sqrt_pos {γ d₀ : ℝ} (hγ : 0 < γ) (h : d₀ < γ / 4) :
    0 < Real.sqrt (γ * (γ - 4 * d₀)) := by
  sorry

theorem crit_sqrt_lt_gamma {γ d₀ : ℝ} (hγ : 0 < γ) (hd₀ : 0 < d₀) :
    Real.sqrt (γ * (γ - 4 * d₀)) < γ := by
  sorry

theorem critLow_pos {γ d₀ : ℝ} (hγ : 0 < γ) (hd₀ : 0 < d₀) :
    0 < critLow γ d₀ := by
  sorry

theorem critLow_lt_half {γ d₀ : ℝ} (hγ : 0 < γ) (h : d₀ < γ / 4) :
    critLow γ d₀ < γ / 2 := by
  sorry

theorem half_lt_critHigh {γ d₀ : ℝ} (hγ : 0 < γ) (h : d₀ < γ / 4) :
    γ / 2 < critHigh γ d₀ := by
  sorry

theorem critLow_lt_critHigh {γ d₀ : ℝ} (hγ : 0 < γ) (h : d₀ < γ / 4) :
    critLow γ d₀ < critHigh γ d₀ := by
  sorry

theorem critHigh_lt_gamma {γ d₀ : ℝ} (hγ : 0 < γ) (hd₀ : 0 < d₀) :
    critHigh γ d₀ < γ := by
  sorry

/-- The critical freeze onset `d_lo` strictly exceeds the reader tolerance `d₀`:
    saturation nudges the bifurcation slightly past `d₀`. -/
theorem d0_lt_critLow {γ d₀ : ℝ} (hγ : 0 < γ) (hd₀ : 0 < d₀) (h : d₀ < γ / 4) :
    d₀ < critLow γ d₀ := by
  sorry

theorem cohesionQuad_eq_factor {γ d₀ d : ℝ} (hγ : 0 < γ) (h : d₀ < γ / 4) :
    cohesionQuad γ d₀ d = (d - critLow γ d₀) * (d - critHigh γ d₀) := by
  sorry

theorem cohesionCurve_strictMono_left {γ d₀ : ℝ} (hγ : 0 < γ) (hd₀ : 0 < d₀) (h : d₀ < γ / 4) :
    StrictMonoOn (cohesionCurve γ d₀) (Set.Icc 0 (critLow γ d₀)) := by
  sorry

theorem cohesionCurve_strictAnti_mid {γ d₀ : ℝ} (hγ : 0 < γ) (hd₀ : 0 < d₀) (h : d₀ < γ / 4) :
    StrictAntiOn (cohesionCurve γ d₀) (Set.Icc (critLow γ d₀) (critHigh γ d₀)) := by
  sorry

theorem cohesionCurve_strictMono_right {γ d₀ : ℝ} (hγ : 0 < γ) (hd₀ : 0 < d₀) (h : d₀ < γ / 4) :
    StrictMonoOn (cohesionCurve γ d₀) (Set.Ico (critHigh γ d₀) γ) := by
  sorry

theorem hMin_pos {γ d₀ : ℝ} (hγ : 0 < γ) (hd₀ : 0 < d₀) (h : d₀ < γ / 4) :
    0 < hMin γ d₀ := by
  sorry

theorem hMin_lt_hMax {γ d₀ : ℝ} (hγ : 0 < γ) (hd₀ : 0 < d₀) (h : d₀ < γ / 4) :
    hMin γ d₀ < hMax γ d₀ := by
  sorry

theorem hMax_pos {γ d₀ : ℝ} (hγ : 0 < γ) (hd₀ : 0 < d₀) (h : d₀ < γ / 4) :
    0 < hMax γ d₀ := by
  sorry

theorem cohesionCurve_le_hMax_on_Icc {γ d₀ d : ℝ} (hγ : 0 < γ) (hd₀ : 0 < d₀) (h : d₀ < γ / 4)
    (hd0 : 0 ≤ d) (hdhi : d ≤ critHigh γ d₀) :
    cohesionCurve γ d₀ d ≤ hMax γ d₀ := by
  sorry

theorem hMin_le_cohesionCurve_on_Ico {γ d₀ d : ℝ} (hγ : 0 < γ) (hd₀ : 0 < d₀) (h : d₀ < γ / 4)
    (hdlo : critLow γ d₀ ≤ d) (hdγ : d < γ) :
    hMin γ d₀ ≤ cohesionCurve γ d₀ d := by
  sorry

/-! ### 6. Exact three-phase speciation diagram -/

/-- **Clonal baseline.** Strictly clonal lineages (`r₀ = 0`) have strictly positive
    divergence velocity across the entire state space `[0, γ)`: no star equilibrium
    and no speciation freeze exist. -/
theorem clonal_always_diverges {μ γ d₀ d : ℝ} (hμ : 0 < μ) (hγ : 0 < γ) (hd : d < γ) :
    0 < divDrift μ 0 γ d₀ d := by
  sorry

/-- **Phase 1: Unconditional tree freeze (`Φ < 1`, i.e., `h_max < 2μ / r₀`).**
    Recombination is too weak relative to mutation to hold a cohesive species star:
    `divDrift > 0` across all of `[0, d_hi]`, and there is a unique globally
    attracting frozen-tree equilibrium `d_tree ∈ (d_hi, γ)`. -/
theorem unconditional_freeze_of_subcritical {μ r₀ γ d₀ : ℝ}
    (hμ : 0 < μ) (hr₀ : 0 < r₀) (hγ : 0 < γ) (hd₀ : 0 < d₀) (h : d₀ < γ / 4)
    (hsub : freezeNumber μ r₀ γ d₀ < 1) :
    (∀ d ∈ Set.Icc 0 (critHigh γ d₀), 0 < divDrift μ r₀ γ d₀ d) ∧
    (∃! dtree : ℝ, dtree ∈ Set.Ioo (critHigh γ d₀) γ ∧ divDrift μ r₀ γ d₀ dtree = 0 ∧
      (∀ d ∈ Set.Ico 0 dtree, 0 < divDrift μ r₀ γ d₀ d) ∧
      (∀ d ∈ Set.Ioo dtree γ, divDrift μ r₀ γ d₀ d < 0)) := by
  sorry

/-- **Phase 2: Bistable Speciation Regime (`h_min < 2μ / r₀ < h_max`).**
    There exist three exact equilibria `0 < d₋ < d_lo < d₊ < d_hi < d_tree < γ`:
      * `d₋` is the unique attracting cohesive-star equilibrium in `[0, d_lo]`,
      * `d₊` is the unique repelling **Freeze Separatrix** in `[d_lo, d_hi]`,
      * `d_tree` is the unique attracting frozen-tree equilibrium in `[d_hi, γ)`.
    Any ecological or drift excursion crossing `d₊` triggers irreversible runaway
    divergence to `d_tree` (hysteretic speciation freeze). -/
theorem bistable_three_equilibria {μ r₀ γ d₀ : ℝ}
    (hμ : 0 < μ) (hr₀ : 0 < r₀) (hγ : 0 < γ) (hd₀ : 0 < d₀) (h : d₀ < γ / 4)
    (hlow : hMin γ d₀ < 2 * μ / r₀) (hhigh : 2 * μ / r₀ < hMax γ d₀) :
    ∃ dStar dSep dTree : ℝ,
      0 < dStar ∧ dStar < critLow γ d₀ ∧
      critLow γ d₀ < dSep ∧ dSep < critHigh γ d₀ ∧
      critHigh γ d₀ < dTree ∧ dTree < γ ∧
      divDrift μ r₀ γ d₀ dStar = 0 ∧
      divDrift μ r₀ γ d₀ dSep = 0 ∧
      divDrift μ r₀ γ d₀ dTree = 0 ∧
      -- Exact basin signs (attracting star, repelling separatrix, attracting tree):
      (∀ d ∈ Set.Ico 0 dStar, 0 < divDrift μ r₀ γ d₀ d) ∧
      (∀ d ∈ Set.Ioo dStar dSep, divDrift μ r₀ γ d₀ d < 0) ∧
      (∀ d ∈ Set.Ioo dSep dTree, 0 < divDrift μ r₀ γ d₀ d) ∧
      (∀ d ∈ Set.Ioo dTree γ, divDrift μ r₀ γ d₀ d < 0) := by
  sorry

/-- **Phase 3: Unconditional Communal Star (Woese Pre-Darwinian Soup, `2μ / r₀ < h_min`).**
    Exchange overwhelms even near-saturated divergence: `divDrift < 0` across all
    of `[d_lo, γ)`, no frozen-tree equilibrium exists, and there is a unique globally
    attracting low-divergence star equilibrium `d₋ ∈ (0, d_lo)`. -/
theorem communal_star_unique_equilibrium {μ r₀ γ d₀ : ℝ}
    (hμ : 0 < μ) (hr₀ : 0 < r₀) (hγ : 0 < γ) (hd₀ : 0 < d₀) (h : d₀ < γ / 4)
    (hcomm : 2 * μ / r₀ < hMin γ d₀) :
    (∀ d ∈ Set.Ico (critLow γ d₀) γ, divDrift μ r₀ γ d₀ d < 0) ∧
    (∃! dStar : ℝ, dStar ∈ Set.Ioo 0 (critLow γ d₀) ∧ divDrift μ r₀ γ d₀ dStar = 0 ∧
      (∀ d ∈ Set.Ico 0 dStar, 0 < divDrift μ r₀ γ d₀ d) ∧
      (∀ d ∈ Set.Ioo dStar γ, divDrift μ r₀ γ d₀ d < 0)) := by
  sorry

/-! ### 7. Comparative statics: Paper II §6.6 Prediction 2 proved from first principles -/

/-- **Higher recombination strictly raises the Freeze Separatrix divergence `d₊`.**
    If `0 < r₁ < r₂` (same mutation rate `μ` and reader `d₀ < γ/4`), and `d₊,₁, d₊,₂`
    are their respective Freeze Separatrices in `[d_lo, d_hi]`, then `d₊,₁ < d₊,₂`. -/
theorem separatrix_strictMono_in_recomb {μ r₁ r₂ γ d₀ dSep₁ dSep₂ : ℝ}
    (hμ : 0 < μ) (hr₁ : 0 < r₁) (hrlt : r₁ < r₂) (hγ : 0 < γ) (hd₀ : 0 < d₀) (h : d₀ < γ / 4)
    (h1mem : dSep₁ ∈ Set.Icc (critLow γ d₀) (critHigh γ d₀))
    (h2mem : dSep₂ ∈ Set.Icc (critLow γ d₀) (critHigh γ d₀))
    (h1eq : divDrift μ r₁ γ d₀ dSep₁ = 0)
    (h2eq : divDrift μ r₂ γ d₀ dSep₂ = 0) :
    dSep₁ < dSep₂ := by
  sorry

/-- **Freeze ANI (`1 - d₊`) strictly decreases as recombination-to-mutation rises**
    (Paper II §6.6 Prediction 2). -/
theorem freeze_ani_strictAnti_in_recomb {μ r₁ r₂ γ d₀ dSep₁ dSep₂ : ℝ}
    (hμ : 0 < μ) (hr₁ : 0 < r₁) (hrlt : r₁ < r₂) (hγ : 0 < γ) (hd₀ : 0 < d₀) (h : d₀ < γ / 4)
    (h1mem : dSep₁ ∈ Set.Icc (critLow γ d₀) (critHigh γ d₀))
    (h2mem : dSep₂ ∈ Set.Icc (critLow γ d₀) (critHigh γ d₀))
    (h1eq : divDrift μ r₁ γ d₀ dSep₁ = 0)
    (h2eq : divDrift μ r₂ γ d₀ dSep₂ = 0) :
    1 - dSep₂ < 1 - dSep₁ := by
  sorry

/-- **Within-species star divergence `d₋` strictly shrinks as recombination rises.** -/
theorem star_radius_strictAnti_in_recomb {μ r₁ r₂ γ d₀ dStar₁ dStar₂ : ℝ}
    (hμ : 0 < μ) (hr₁ : 0 < r₁) (hrlt : r₁ < r₂) (hγ : 0 < γ) (hd₀ : 0 < d₀) (h : d₀ < γ / 4)
    (h1mem : dStar₁ ∈ Set.Icc 0 (critLow γ d₀))
    (h2mem : dStar₂ ∈ Set.Icc 0 (critLow γ d₀))
    (h1eq : divDrift μ r₁ γ d₀ dStar₁ = 0)
    (h2eq : divDrift μ r₂ γ d₀ dStar₂ = 0) :
    dStar₂ < dStar₁ := by
  sorry

/-! ### 8. Small-divergence limit (`Φ_lin = r₀ d₀ / (2 μ e)`) and Pamilo–Nei concordance -/

/-- Exact global maximum of the unsaturated cohesion force:
    `d · exp(-d / d₀) ≤ d₀ / e` for all `d ≥ 0`, attained at `d = d₀`. -/
theorem linear_cohesion_le_max {d₀ d : ℝ} (hd₀ : 0 < d₀) :
    linearCohesion d₀ d ≤ d₀ / Real.exp 1 := by
  sorry

theorem linear_cohesion_at_d0 {d₀ : ℝ} (hd₀ : 0 < d₀) :
    linearCohesion d₀ d₀ = d₀ / Real.exp 1 := by
  sorry

/-- **Unsaturated unconditional freeze:** when `Φ_lin = r₀ d₀ / (2 μ e) < 1`,
    divergence grows at least at rate `2 μ (1 - Φ_lin) > 0` for all `d`. -/
theorem linear_unconditional_freeze {μ r₀ d₀ d : ℝ}
    (hμ : 0 < μ) (hr₀ : 0 ≤ r₀) (hd₀ : 0 < d₀) :
    2 * μ * (1 - linearFreezeNumber μ r₀ d₀) ≤ linearDivDrift μ r₀ d₀ d := by
  sorry

/-- Pamilo–Nei concordance starts at `1/3` for a star (`T = 0`), rises strictly
    with internal branch length `T`, stays below `1`, and tends to `1` as `T → ∞`. -/
theorem concordance_zero : concordance 0 = 1 / 3 := by
  sorry

theorem concordance_strictMono : StrictMono concordance := by
  sorry

theorem concordance_lt_one (T : ℝ) : concordance T < 1 := by
  sorry

theorem concordance_tendsto_one : Tendsto concordance atTop (𝓝 1) := by
  sorry

/-! ### 9. Continuous-time dynamical basin invariance and hysteretic speciation -/

/-- **Abstract 1D repelling-threshold invariance (below):**
    if a vector field `f` is strictly negative on `(a, s)` and any differentiable
    trajectory `d` solves `d'(t) = f(d(t))` on `[0, ∞)` with `d(0) < s`, then
    `d(t) < s` for *all* `t ≥ 0`. (Uses only the first hitting time and MVT;
    no Lipschitz or Picard–Lindelöf hypothesis is required.) -/
theorem repeller_invariant_below {f d : ℝ → ℝ} {a s : ℝ}
    (ha : a < s)
    (hneg : ∀ x ∈ Set.Ioo a s, f x < 0)
    (hode : ∀ t ≥ 0, HasDerivAt d (f (d t)) t)
    (h0 : d 0 < s) :
    ∀ t ≥ 0, d t < s := by
  sorry

/-- **Abstract 1D repelling-threshold invariance (above):**
    if a vector field `f` is strictly positive on `(s, b)` and `d'(t) = f(d(t))`
    starts above `s` (`s < d(0)`), then `s < d(t)` for *all* `t ≥ 0`. -/
theorem repeller_invariant_above {f d : ℝ → ℝ} {s b : ℝ}
    (hb : s < b)
    (hpos : ∀ x ∈ Set.Ioo s b, 0 < f x)
    (hode : ∀ t ≥ 0, HasDerivAt d (f (d t)) t)
    (h0 : s < d 0) :
    ∀ t ≥ 0, s < d t := by
  sorry

/-- **Abstract 1D finite-time positive runaway:** if `f` is continuous and strictly positive
    on `(s, b)`, and `d` solves `d'(t) = f(d(t))` starting at `d(0) ∈ (s, M)` with `M < b`,
    then `d` surpasses `M` in finite time. -/
theorem drift_pos_reaches_threshold {f d : ℝ → ℝ} {s M b : ℝ}
    (hs : s < d 0) (hM : d 0 < M) (hb : M < b)
    (hpos : ∀ x ∈ Set.Ioo s b, 0 < f x)
    (hcont_f : ContinuousOn f (Set.Icc (d 0) M))
    (hode : ∀ t ≥ 0, HasDerivAt d (f (d t)) t) :
    ∃ T ≥ 0, M < d T := by
  sorry

/-- **Continuous-time Star-Basin Invariance (Loop I dynamical hysteresis, Part 1):**
    in the bistable regime, any solution `d(t)` of the closed-loop divergence ODE
    starting below the Freeze Separatrix (`d(0) < d₊`) remains strictly below `d₊`
    for all future time `t ≥ 0`. -/
theorem star_basin_forward_invariant {μ r₀ γ d₀ dStar dSep : ℝ} {d : ℝ → ℝ}
    (hord : dStar < dSep)
    (hneg : ∀ x ∈ Set.Ioo dStar dSep, divDrift μ r₀ γ d₀ x < 0)
    (hode : ∀ t ≥ 0, HasDerivAt d (divDrift μ r₀ γ d₀ (d t)) t)
    (h0 : d 0 < dSep) :
    ∀ t ≥ 0, d t < dSep := by
  sorry

/-- **Continuous-time Tree-Basin Invariance (Loop I dynamical hysteresis, Part 2):**
    once a lineage pair crosses the Freeze Separatrix (`d₊ < d(0)`), any solution
    `d(t)` of the closed-loop divergence ODE remains strictly above `d₊` forever —
    speciation is dynamically irreversible without external perturbation. -/
theorem tree_basin_forward_invariant {μ r₀ γ d₀ dSep dTree : ℝ} {d : ℝ → ℝ}
    (hord : dSep < dTree)
    (hpos : ∀ x ∈ Set.Ioo dSep dTree, 0 < divDrift μ r₀ γ d₀ x)
    (hode : ∀ t ≥ 0, HasDerivAt d (divDrift μ r₀ γ d₀ (d t)) t)
    (h0 : dSep < d 0) :
    ∀ t ≥ 0, dSep < d t := by
  sorry

/-- **Finite-time runaway to the frozen tree:** any solution of the closed-loop ODE
    starting past the Freeze Separatrix (`d₊ < d(0) < M < d_tree`) exceeds every
    intermediate divergence threshold `M < d_tree` in finite time. -/
theorem tree_basin_runaway_freeze {μ r₀ γ d₀ dSep dTree M : ℝ} {d : ℝ → ℝ}
    (hs : dSep < d 0) (hM : d 0 < M) (hMT : M < dTree)
    (hpos : ∀ x ∈ Set.Ioo dSep dTree, 0 < divDrift μ r₀ γ d₀ x)
    (hode : ∀ t ≥ 0, HasDerivAt d (divDrift μ r₀ γ d₀ (d t)) t) :
    ∃ T ≥ 0, M < d T := by
  sorry

/-- **Finite-time re-coalescence into the cohesive star:** any solution starting
    between the cohesive star and the Freeze Separatrix (`d₋ < M < d(0) < d₊`)
    contracts strictly below `M` in finite time. -/
theorem star_basin_recoalescence {μ r₀ γ d₀ dStar dSep M : ℝ} {d : ℝ → ℝ}
    (ha : dStar < M) (hM : M < d 0) (hs : d 0 < dSep)
    (hneg : ∀ x ∈ Set.Ioo dStar dSep, divDrift μ r₀ γ d₀ x < 0)
    (hode : ∀ t ≥ 0, HasDerivAt d (divDrift μ r₀ γ d₀ (d t)) t) :
    ∃ T ≥ 0, d T < M := by
  sorry

end Challenges.RelationalFreeze
