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

namespace ActiveGeometry.RelationalFreeze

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
  unfold alphabetContrast; norm_num

/-- **Sharp DNA reader-tolerance ceiling.** On a four-letter genome (`γ₄ = 3/4`),
    a bistable speciation cusp exists iff mismatch tolerance `d₀ < 3/16 = 18.75%`. -/
theorem dna_critical_tolerance : alphabetContrast 4 / 4 = 3 / 16 := by
  rw [alphabetContrast_dna]; norm_num

theorem alphabetContrast_pos {q : ℝ} (hq : 1 < q) : 0 < alphabetContrast q := by
  unfold alphabetContrast
  exact div_pos (by linarith) (by linarith)

theorem mmrRate_pos {r₀ d₀ d : ℝ} (hr₀ : 0 < r₀) : 0 < mmrRate r₀ d₀ d := by
  unfold mmrRate; positivity

theorem mmrRate_strictAnti {r₀ d₀ : ℝ} (hr₀ : 0 < r₀) (hd₀ : 0 < d₀) :
    StrictAnti (mmrRate r₀ d₀) := by
  intro d₁ d₂ hlt
  unfold mmrRate
  have h1 : -d₂ / d₀ < -d₁ / d₀ := div_lt_div_of_pos_right (by linarith) hd₀
  exact mul_lt_mul_of_pos_left (Real.exp_lt_exp.mpr h1) hr₀

theorem one_sub_div_pos {γ d : ℝ} (hγ : 0 < γ) (hd : d < γ) : 0 < 1 - d / γ := by
  have : d / γ < 1 := (div_lt_one hγ).mpr hd
  linarith

theorem divDrift_eq_factor {μ r₀ γ d₀ d : ℝ} (hγ : γ ≠ 0) (hr₀ : r₀ ≠ 0) (hd : d ≠ γ) :
    divDrift μ r₀ γ d₀ d = r₀ * (1 - d / γ) * (2 * μ / r₀ - cohesionCurve γ d₀ d) := by
  unfold divDrift mmrRate cohesionCurve
  have h1 : 1 - d / γ ≠ 0 := by
    intro h
    have : d / γ = 1 := by linarith
    exact hd ((div_eq_one_iff_eq hγ).mp this)
  field_simp [hr₀, h1]

theorem divDrift_eq_zero_iff {μ r₀ γ d₀ d : ℝ} (hγ : 0 < γ) (hr₀ : 0 < r₀) (hd : d < γ) :
    divDrift μ r₀ γ d₀ d = 0 ↔ cohesionCurve γ d₀ d = 2 * μ / r₀ := by
  rw [divDrift_eq_factor hγ.ne' hr₀.ne' hd.ne]
  have hfac : 0 < r₀ * (1 - d / γ) := mul_pos hr₀ (one_sub_div_pos hγ hd)
  constructor
  · intro h
    have h0 : 2 * μ / r₀ - cohesionCurve γ d₀ d = 0 :=
      (mul_eq_zero.mp h).resolve_left hfac.ne'
    linarith
  · intro h
    rw [h, sub_self, mul_zero]

theorem divDrift_pos_iff {μ r₀ γ d₀ d : ℝ} (hγ : 0 < γ) (hr₀ : 0 < r₀) (hd : d < γ) :
    0 < divDrift μ r₀ γ d₀ d ↔ cohesionCurve γ d₀ d < 2 * μ / r₀ := by
  rw [divDrift_eq_factor hγ.ne' hr₀.ne' hd.ne]
  have hfac : 0 < r₀ * (1 - d / γ) := mul_pos hr₀ (one_sub_div_pos hγ hd)
  rw [mul_pos_iff_of_pos_left hfac]
  exact sub_pos

theorem divDrift_neg_iff {μ r₀ γ d₀ d : ℝ} (hγ : 0 < γ) (hr₀ : 0 < r₀) (hd : d < γ) :
    divDrift μ r₀ γ d₀ d < 0 ↔ 2 * μ / r₀ < cohesionCurve γ d₀ d := by
  rw [divDrift_eq_factor hγ.ne' hr₀.ne' hd.ne]
  have hfac : 0 < r₀ * (1 - d / γ) := mul_pos hr₀ (one_sub_div_pos hγ hd)
  constructor <;> intro h <;> nlinarith

theorem cohesionCurve_zero (γ d₀ : ℝ) : cohesionCurve γ d₀ 0 = 0 := by
  unfold cohesionCurve; simp

theorem cohesionCurve_pos {γ d₀ d : ℝ} (hγ : 0 < γ) (hd0 : 0 < d) (hdγ : d < γ) :
    0 < cohesionCurve γ d₀ d := by
  unfold cohesionCurve
  exact div_pos (mul_pos hd0 (Real.exp_pos _)) (one_sub_div_pos hγ hdγ)

/-! ### 3. Exact derivative, continuity, and vertical asymptote at `d ↑ γ` -/

/-- Exact derivative of the reduced cohesion curve on `d ≠ γ`:
    `h'(d) = exp(-d / d₀) · (d² - γ d + γ d₀) / (d₀ · γ · (1 - d / γ)²)`. -/
theorem cohesionCurve_hasDerivAt {γ d₀ d : ℝ} (hγ : γ ≠ 0) (hd₀ : d₀ ≠ 0) (hd : d ≠ γ) :
    HasDerivAt (cohesionCurve γ d₀)
      (Real.exp (-d / d₀) * cohesionQuad γ d₀ d / (d₀ * γ * (1 - d / γ) ^ 2)) d := by
  have hden : 1 - d / γ ≠ 0 := by
    intro h
    have : d / γ = 1 := by linarith
    exact hd ((div_eq_one_iff_eq hγ).mp this)
  have hexp : HasDerivAt (fun x => Real.exp (-x / d₀)) (Real.exp (-d / d₀) * (-1 / d₀)) d := by
    have hlin : HasDerivAt (fun x => -x / d₀) (-1 / d₀) d := by
      simpa using (hasDerivAt_id d).neg.div_const d₀
    simpa [mul_comm] using hlin.exp
  have hnum : HasDerivAt (fun x => x * Real.exp (-x / d₀))
      (1 * Real.exp (-d / d₀) + d * (Real.exp (-d / d₀) * (-1 / d₀))) d :=
    (hasDerivAt_id d).fun_mul hexp
  have hbot : HasDerivAt (fun x => 1 - x / γ) (-(1 / γ)) d := by
    simpa using ((hasDerivAt_id d).div_const γ).const_sub 1
  have hquot := HasDerivAt.fun_div hnum hbot hden
  refine hquot.congr_deriv ?_
  unfold cohesionQuad
  field_simp [hγ, hd₀, hden]
  ring

theorem cohesionCurve_continuousOn {γ d₀ : ℝ} (hγ : 0 < γ) (hd₀ : 0 < d₀) :
    ContinuousOn (cohesionCurve γ d₀) (Set.Ico 0 γ) := by
  intro d hd
  have hne : d ≠ γ := ne_of_lt hd.2
  exact (cohesionCurve_hasDerivAt hγ.ne' hd₀.ne' hne).continuousAt.continuousWithinAt

/-- As divergence approaches saturation (`d ↑ γ`), the reduced cohesion curve
    diverges to `+∞` (recombination can never overcome saturation if `d → γ⁻`). -/
theorem cohesionCurve_tendsto_atTop {γ d₀ : ℝ} (hγ : 0 < γ) (_hd₀ : 0 < d₀) :
    Tendsto (cohesionCurve γ d₀) (𝓝[<] γ) atTop := by
  have hnum : Tendsto (fun d : ℝ => d * Real.exp (-d / d₀)) (𝓝[<] γ)
      (𝓝 (γ * Real.exp (-γ / d₀))) := by
    have hc : Continuous (fun d : ℝ => d * Real.exp (-d / d₀)) := by fun_prop
    exact hc.continuousAt.tendsto.mono_left nhdsWithin_le_nhds
  have hnum_pos : 0 < γ * Real.exp (-γ / d₀) := mul_pos hγ (Real.exp_pos _)
  have hden0 : Tendsto (fun d : ℝ => 1 - d / γ) (𝓝[<] γ) (𝓝[>] 0) := by
    rw [tendsto_nhdsWithin_iff]
    refine ⟨?_, ?_⟩
    · have hc : Continuous (fun d : ℝ => 1 - d / γ) := by fun_prop
      have hval : (1 : ℝ) - γ / γ = 0 := by rw [div_self hγ.ne', sub_self]
      rw [← hval]
      exact hc.continuousAt.tendsto.mono_left nhdsWithin_le_nhds
    · filter_upwards [self_mem_nhdsWithin] with d hd
      exact one_sub_div_pos hγ hd
  have hinv : Tendsto (fun d : ℝ => (1 - d / γ)⁻¹) (𝓝[<] γ) atTop :=
    tendsto_inv_nhdsGT_zero.comp hden0
  have hprod := Filter.Tendsto.pos_mul_atTop hnum_pos hnum hinv
  refine hprod.congr' ?_
  filter_upwards with d
  unfold cohesionCurve
  exact (div_eq_mul_inv _ _).symm

/-- Consequently, for every finite level `M`, there exists `d ∈ (a, γ)` where `h(d) > M`. -/
theorem exists_cohesionCurve_gt {γ d₀ a M : ℝ} (hγ : 0 < γ) (hd₀ : 0 < d₀) (ha : a < γ) :
    ∃ d ∈ Set.Ioo a γ, M < cohesionCurve γ d₀ d := by
  have h1 := (cohesionCurve_tendsto_atTop hγ hd₀).eventually (eventually_gt_atTop M)
  have h2 : ∀ᶠ d in 𝓝[<] γ, a < d :=
    eventually_nhdsWithin_of_eventually_nhds (eventually_gt_nhds ha)
  have h3 : ∀ᶠ d in 𝓝[<] γ, d < γ := self_mem_nhdsWithin
  have hcomb := (h1.and (h2.and h3)).exists
  rcases hcomb with ⟨d, hM, ha', hγ'⟩
  exact ⟨d, ⟨ha', hγ'⟩, hM⟩

/-! ### 4. Sloppy-reader collapse (`d₀ ≥ γ / 4` ⇒ no cusp, unique equilibrium) -/

theorem cohesionQuad_nonneg_of_ge_quarter {γ d₀ d : ℝ} (hγ : 0 < γ) (h : γ / 4 ≤ d₀) :
    0 ≤ cohesionQuad γ d₀ d := by
  unfold cohesionQuad
  nlinarith [sq_nonneg (d - γ / 2)]

theorem cohesionQuad_pos_of_ne_half {γ d₀ d : ℝ} (hγ : 0 < γ) (h : γ / 4 ≤ d₀)
    (hne : d ≠ γ / 2) : 0 < cohesionQuad γ d₀ d := by
  unfold cohesionQuad
  have hsq : 0 < (d - γ / 2) ^ 2 := sq_pos_of_ne_zero (sub_ne_zero.mpr hne)
  nlinarith

/-- **Sloppy-reader monotonicity.** Whenever `d₀ ≥ γ / 4` (on DNA, `d₀ ≥ 18.75%`),
    the reduced cohesion curve is strictly increasing on `[0, γ)`. -/
theorem cohesionCurve_strictMono_of_ge_quarter {γ d₀ : ℝ} (hγ : 0 < γ) (h : γ / 4 ≤ d₀) :
    StrictMonoOn (cohesionCurve γ d₀) (Set.Ico 0 γ) := by
  have hd₀ : 0 < d₀ := by linarith
  have hleft : StrictMonoOn (cohesionCurve γ d₀) (Set.Icc 0 (γ / 2)) := by
    apply strictMonoOn_of_deriv_pos (convex_Icc 0 (γ / 2))
    · exact (cohesionCurve_continuousOn hγ hd₀).mono (fun x hx => ⟨hx.1, by linarith [hx.2]⟩)
    · intro x hx
      rw [interior_Icc] at hx
      have hne : x ≠ γ := by linarith [hx.2]
      rw [(cohesionCurve_hasDerivAt hγ.ne' hd₀.ne' hne).deriv]
      have hq : 0 < cohesionQuad γ d₀ x :=
        cohesionQuad_pos_of_ne_half hγ h (ne_of_lt hx.2)
      have hden : 0 < d₀ * γ * (1 - x / γ) ^ 2 := by
        have := one_sub_div_pos hγ (by linarith [hx.2] : x < γ)
        positivity
      exact div_pos (mul_pos (Real.exp_pos _) hq) hden
  have hright : StrictMonoOn (cohesionCurve γ d₀) (Set.Ico (γ / 2) γ) := by
    apply strictMonoOn_of_deriv_pos (convex_Ico (γ / 2) γ)
    · exact (cohesionCurve_continuousOn hγ hd₀).mono (fun x hx => ⟨by linarith [hx.1], hx.2⟩)
    · intro x hx
      rw [interior_Ico] at hx
      have hne : x ≠ γ := ne_of_lt hx.2
      rw [(cohesionCurve_hasDerivAt hγ.ne' hd₀.ne' hne).deriv]
      have hq : 0 < cohesionQuad γ d₀ x :=
        cohesionQuad_pos_of_ne_half hγ h (ne_of_gt hx.1)
      have hden : 0 < d₀ * γ * (1 - x / γ) ^ 2 := by
        have := one_sub_div_pos hγ hx.2
        positivity
      exact div_pos (mul_pos (Real.exp_pos _) hq) hden
  intro a ha b hb hab
  by_cases ha' : a ≤ γ / 2
  · by_cases hb' : b ≤ γ / 2
    · exact hleft ⟨ha.1, ha'⟩ ⟨hb.1, hb'⟩ hab
    · push Not at hb'
      by_cases hae : a = γ / 2
      · rw [hae]
        exact hright ⟨le_rfl, by linarith⟩ ⟨hb'.le, hb.2⟩ hb'
      · have h1 := hleft ⟨ha.1, ha'⟩ ⟨by linarith, le_rfl⟩ (lt_of_le_of_ne ha' hae)
        have h2 := hright ⟨le_rfl, by linarith⟩ ⟨hb'.le, hb.2⟩ hb'
        exact h1.trans h2
  · push Not at ha'
    exact hright ⟨ha'.le, ha.2⟩ ⟨by linarith, hb.2⟩ hab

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
  have hd₀ : 0 < d₀ := by linarith
  have hmono := cohesionCurve_strictMono_of_ge_quarter hγ h
  set target := 2 * μ / r₀ with htarget_def
  have htarget_pos : 0 < target := by positivity
  obtain ⟨b, hb, hgt⟩ := exists_cohesionCurve_gt hγ hd₀ hγ (M := target)
  have hcont : ContinuousOn (cohesionCurve γ d₀) (Set.Icc 0 b) :=
    (cohesionCurve_continuousOn hγ hd₀).mono (fun x hx => ⟨hx.1, lt_of_le_of_lt hx.2 hb.2⟩)
  have hmem : target ∈ Set.Icc (cohesionCurve γ d₀ 0) (cohesionCurve γ d₀ b) := by
    rw [cohesionCurve_zero]
    exact ⟨htarget_pos.le, hgt.le⟩
  obtain ⟨dstar, hdstar_mem, hdstar_eq⟩ := intermediate_value_Icc hb.1.le hcont hmem
  rw [htarget_def] at hdstar_eq
  have hdstar_pos : 0 < dstar := by
    rcases eq_or_lt_of_le hdstar_mem.1 with h0 | hpos
    · rw [← h0, cohesionCurve_zero] at hdstar_eq; linarith
    · exact hpos
  have hdstar_lt : dstar < γ := lt_of_le_of_lt hdstar_mem.2 hb.2
  refine ⟨dstar, ⟨⟨hdstar_pos, hdstar_lt⟩, ?_, ?_, ?_⟩, ?_⟩
  · exact (divDrift_eq_zero_iff hγ hr₀ hdstar_lt).mpr hdstar_eq
  · intro d hd
    have hdγ : d < γ := lt_trans hd.2 hdstar_lt
    rw [divDrift_pos_iff hγ hr₀ hdγ, ← hdstar_eq]
    exact hmono ⟨hd.1, hdγ⟩ ⟨hdstar_pos.le, hdstar_lt⟩ hd.2
  · intro d hd
    rw [divDrift_neg_iff hγ hr₀ hd.2, ← hdstar_eq]
    exact hmono ⟨hdstar_pos.le, hdstar_lt⟩ ⟨by linarith [hd.1], hd.2⟩ hd.1
  · intro y ⟨hy_mem, hy_eq, _, _⟩
    have hy_val : cohesionCurve γ d₀ y = cohesionCurve γ d₀ dstar := by
      rw [(divDrift_eq_zero_iff hγ hr₀ hy_mem.2).mp hy_eq, hdstar_eq]
    exact hmono.injOn ⟨hy_mem.1.le, hy_mem.2⟩ ⟨hdstar_pos.le, hdstar_lt⟩ hy_val

/-! ### 5. Sharp reader geometry (`0 < d₀ < γ / 4` ⇒ cusp extrema `d_lo < d_hi`) -/

theorem critLow_add_critHigh (γ d₀ : ℝ) : critLow γ d₀ + critHigh γ d₀ = γ := by
  unfold critLow critHigh; ring

theorem critLow_mul_critHigh {γ d₀ : ℝ} (hγ : 0 < γ) (h : d₀ < γ / 4) :
    critLow γ d₀ * critHigh γ d₀ = γ * d₀ := by
  unfold critLow critHigh
  have hnn : 0 ≤ γ * (γ - 4 * d₀) := by nlinarith
  have hsq : Real.sqrt (γ * (γ - 4 * d₀)) ^ 2 = γ * (γ - 4 * d₀) := Real.sq_sqrt hnn
  nlinarith

theorem crit_sqrt_pos {γ d₀ : ℝ} (hγ : 0 < γ) (h : d₀ < γ / 4) :
    0 < Real.sqrt (γ * (γ - 4 * d₀)) :=
  Real.sqrt_pos.mpr (by nlinarith)

theorem crit_sqrt_lt_gamma {γ d₀ : ℝ} (hγ : 0 < γ) (hd₀ : 0 < d₀) :
    Real.sqrt (γ * (γ - 4 * d₀)) < γ := by
  rw [Real.sqrt_lt' hγ]
  nlinarith

theorem critLow_pos {γ d₀ : ℝ} (hγ : 0 < γ) (hd₀ : 0 < d₀) :
    0 < critLow γ d₀ := by
  unfold critLow
  linarith [crit_sqrt_lt_gamma hγ hd₀]

theorem critLow_lt_half {γ d₀ : ℝ} (hγ : 0 < γ) (h : d₀ < γ / 4) :
    critLow γ d₀ < γ / 2 := by
  unfold critLow
  linarith [crit_sqrt_pos hγ h]

theorem half_lt_critHigh {γ d₀ : ℝ} (hγ : 0 < γ) (h : d₀ < γ / 4) :
    γ / 2 < critHigh γ d₀ := by
  unfold critHigh
  linarith [crit_sqrt_pos hγ h]

theorem critLow_lt_critHigh {γ d₀ : ℝ} (hγ : 0 < γ) (h : d₀ < γ / 4) :
    critLow γ d₀ < critHigh γ d₀ :=
  lt_trans (critLow_lt_half hγ h) (half_lt_critHigh hγ h)

theorem critHigh_lt_gamma {γ d₀ : ℝ} (hγ : 0 < γ) (hd₀ : 0 < d₀) :
    critHigh γ d₀ < γ := by
  unfold critHigh
  linarith [crit_sqrt_lt_gamma hγ hd₀]

/-- The critical freeze onset `d_lo` strictly exceeds the reader tolerance `d₀`:
    saturation nudges the bifurcation slightly past `d₀`. -/
theorem d0_lt_critLow {γ d₀ : ℝ} (hγ : 0 < γ) (hd₀ : 0 < d₀) (h : d₀ < γ / 4) :
    d₀ < critLow γ d₀ := by
  have hmul := critLow_mul_critHigh hγ h
  have hhi_pos : 0 < critHigh γ d₀ := lt_trans (by linarith) (half_lt_critHigh hγ h)
  have hhi_lt : critHigh γ d₀ < γ := critHigh_lt_gamma hγ hd₀
  nlinarith

theorem cohesionQuad_eq_factor {γ d₀ d : ℝ} (hγ : 0 < γ) (h : d₀ < γ / 4) :
    cohesionQuad γ d₀ d = (d - critLow γ d₀) * (d - critHigh γ d₀) := by
  have hadd := critLow_add_critHigh γ d₀
  have hmul := critLow_mul_critHigh hγ h
  have hexp : (d - critLow γ d₀) * (d - critHigh γ d₀) =
      d ^ 2 - (critLow γ d₀ + critHigh γ d₀) * d + critLow γ d₀ * critHigh γ d₀ := by ring
  rw [hexp, hadd, hmul]
  rfl

theorem cohesionCurve_strictMono_left {γ d₀ : ℝ} (hγ : 0 < γ) (hd₀ : 0 < d₀) (h : d₀ < γ / 4) :
    StrictMonoOn (cohesionCurve γ d₀) (Set.Icc 0 (critLow γ d₀)) := by
  have hlo_lt_γ : critLow γ d₀ < γ :=
    lt_trans (critLow_lt_critHigh hγ h) (critHigh_lt_gamma hγ hd₀)
  apply strictMonoOn_of_deriv_pos (convex_Icc 0 (critLow γ d₀))
  · exact (cohesionCurve_continuousOn hγ hd₀).mono (fun x hx => ⟨hx.1, lt_of_le_of_lt hx.2 hlo_lt_γ⟩)
  · intro x hx
    rw [interior_Icc] at hx
    have hxγ : x < γ := lt_trans hx.2 hlo_lt_γ
    rw [(cohesionCurve_hasDerivAt hγ.ne' hd₀.ne' hxγ.ne).deriv, cohesionQuad_eq_factor hγ h]
    have h1 : x - critLow γ d₀ < 0 := sub_neg.mpr hx.2
    have h2 : x - critHigh γ d₀ < 0 := sub_neg.mpr (lt_trans hx.2 (critLow_lt_critHigh hγ h))
    have hq : 0 < (x - critLow γ d₀) * (x - critHigh γ d₀) := mul_pos_of_neg_of_neg h1 h2
    have hden : 0 < d₀ * γ * (1 - x / γ) ^ 2 := by
      have := one_sub_div_pos hγ hxγ
      positivity
    exact div_pos (mul_pos (Real.exp_pos _) hq) hden

theorem cohesionCurve_strictAnti_mid {γ d₀ : ℝ} (hγ : 0 < γ) (hd₀ : 0 < d₀) (h : d₀ < γ / 4) :
    StrictAntiOn (cohesionCurve γ d₀) (Set.Icc (critLow γ d₀) (critHigh γ d₀)) := by
  have hlo_pos := critLow_pos hγ hd₀
  have hhi_lt := critHigh_lt_gamma hγ hd₀
  apply strictAntiOn_of_deriv_neg (convex_Icc (critLow γ d₀) (critHigh γ d₀))
  · exact (cohesionCurve_continuousOn hγ hd₀).mono
      (fun x hx => ⟨le_trans hlo_pos.le hx.1, lt_of_le_of_lt hx.2 hhi_lt⟩)
  · intro x hx
    rw [interior_Icc] at hx
    have hxγ : x < γ := lt_trans hx.2 hhi_lt
    rw [(cohesionCurve_hasDerivAt hγ.ne' hd₀.ne' hxγ.ne).deriv, cohesionQuad_eq_factor hγ h]
    have h1 : 0 < x - critLow γ d₀ := sub_pos.mpr hx.1
    have h2 : x - critHigh γ d₀ < 0 := sub_neg.mpr hx.2
    have hq : (x - critLow γ d₀) * (x - critHigh γ d₀) < 0 := mul_neg_of_pos_of_neg h1 h2
    have hden : 0 < d₀ * γ * (1 - x / γ) ^ 2 := by
      have := one_sub_div_pos hγ hxγ
      positivity
    exact div_neg_of_neg_of_pos (mul_neg_of_pos_of_neg (Real.exp_pos _) hq) hden

theorem cohesionCurve_strictMono_right {γ d₀ : ℝ} (hγ : 0 < γ) (hd₀ : 0 < d₀) (h : d₀ < γ / 4) :
    StrictMonoOn (cohesionCurve γ d₀) (Set.Ico (critHigh γ d₀) γ) := by
  have hhi_pos : 0 < critHigh γ d₀ :=
    lt_trans (critLow_pos hγ hd₀) (critLow_lt_critHigh hγ h)
  apply strictMonoOn_of_deriv_pos (convex_Ico (critHigh γ d₀) γ)
  · exact (cohesionCurve_continuousOn hγ hd₀).mono
      (fun x hx => ⟨le_trans hhi_pos.le hx.1, hx.2⟩)
  · intro x hx
    rw [interior_Ico] at hx
    rw [(cohesionCurve_hasDerivAt hγ.ne' hd₀.ne' hx.2.ne).deriv, cohesionQuad_eq_factor hγ h]
    have h1 : 0 < x - critLow γ d₀ :=
      sub_pos.mpr (lt_trans (critLow_lt_critHigh hγ h) hx.1)
    have h2 : 0 < x - critHigh γ d₀ := sub_pos.mpr hx.1
    have hq : 0 < (x - critLow γ d₀) * (x - critHigh γ d₀) := mul_pos h1 h2
    have hden : 0 < d₀ * γ * (1 - x / γ) ^ 2 := by
      have := one_sub_div_pos hγ hx.2
      positivity
    exact div_pos (mul_pos (Real.exp_pos _) hq) hden

theorem hMin_pos {γ d₀ : ℝ} (hγ : 0 < γ) (hd₀ : 0 < d₀) (h : d₀ < γ / 4) :
    0 < hMin γ d₀ :=
  cohesionCurve_pos hγ (lt_trans (critLow_pos hγ hd₀) (critLow_lt_critHigh hγ h))
    (critHigh_lt_gamma hγ hd₀)

theorem hMin_lt_hMax {γ d₀ : ℝ} (hγ : 0 < γ) (hd₀ : 0 < d₀) (h : d₀ < γ / 4) :
    hMin γ d₀ < hMax γ d₀ := by
  have hlt := critLow_lt_critHigh hγ h
  exact cohesionCurve_strictAnti_mid hγ hd₀ h ⟨le_rfl, hlt.le⟩ ⟨hlt.le, le_rfl⟩ hlt

theorem hMax_pos {γ d₀ : ℝ} (hγ : 0 < γ) (hd₀ : 0 < d₀) (h : d₀ < γ / 4) :
    0 < hMax γ d₀ :=
  lt_trans (hMin_pos hγ hd₀ h) (hMin_lt_hMax hγ hd₀ h)

theorem cohesionCurve_le_hMax_on_Icc {γ d₀ d : ℝ} (hγ : 0 < γ) (hd₀ : 0 < d₀) (h : d₀ < γ / 4)
    (hd0 : 0 ≤ d) (hdhi : d ≤ critHigh γ d₀) :
    cohesionCurve γ d₀ d ≤ hMax γ d₀ := by
  by_cases hle : d ≤ critLow γ d₀
  · rcases eq_or_lt_of_le hle with rfl | hlt
    · exact le_rfl
    · exact (cohesionCurve_strictMono_left hγ hd₀ h ⟨hd0, hle⟩
        ⟨(critLow_pos hγ hd₀).le, le_rfl⟩ hlt).le
  · push Not at hle
    exact (cohesionCurve_strictAnti_mid hγ hd₀ h ⟨le_rfl, (critLow_lt_critHigh hγ h).le⟩
      ⟨hle.le, hdhi⟩ hle).le

theorem hMin_le_cohesionCurve_on_Ico {γ d₀ d : ℝ} (hγ : 0 < γ) (hd₀ : 0 < d₀) (h : d₀ < γ / 4)
    (hdlo : critLow γ d₀ ≤ d) (hdγ : d < γ) :
    hMin γ d₀ ≤ cohesionCurve γ d₀ d := by
  by_cases hle : d ≤ critHigh γ d₀
  · rcases eq_or_lt_of_le hle with rfl | hlt
    · exact le_rfl
    · exact (cohesionCurve_strictAnti_mid hγ hd₀ h ⟨hdlo, hle⟩
        ⟨(critLow_lt_critHigh hγ h).le, le_rfl⟩ hlt).le
  · push Not at hle
    exact (cohesionCurve_strictMono_right hγ hd₀ h ⟨le_rfl, critHigh_lt_gamma hγ hd₀⟩
      ⟨hle.le, hdγ⟩ hle).le

/-! ### 6. Exact three-phase speciation diagram -/

/-- **Clonal baseline.** Strictly clonal lineages (`r₀ = 0`) have strictly positive
    divergence velocity across the entire state space `[0, γ)`: no star equilibrium
    and no speciation freeze exist. -/
theorem clonal_always_diverges {μ γ d₀ d : ℝ} (hμ : 0 < μ) (hγ : 0 < γ) (hd : d < γ) :
    0 < divDrift μ 0 γ d₀ d := by
  unfold divDrift mmrRate
  have h1 := one_sub_div_pos hγ hd
  nlinarith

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
  have hcrit : hMax γ d₀ < 2 * μ / r₀ := by
    unfold freezeNumber at hsub
    have h1 : r₀ * hMax γ d₀ < 2 * μ := (div_lt_one (by positivity)).mp hsub
    exact (lt_div_iff₀ hr₀).mpr (by linarith)
  have hhi_lt := critHigh_lt_gamma hγ hd₀
  have hpos_left : ∀ d ∈ Set.Icc 0 (critHigh γ d₀), 0 < divDrift μ r₀ γ d₀ d := by
    intro d hd
    have hdγ : d < γ := lt_of_le_of_lt hd.2 hhi_lt
    rw [divDrift_pos_iff hγ hr₀ hdγ]
    exact lt_of_le_of_lt (cohesionCurve_le_hMax_on_Icc hγ hd₀ h hd.1 hd.2) hcrit
  refine ⟨hpos_left, ?_⟩
  set target := 2 * μ / r₀ with htarget_def
  obtain ⟨b, hb, hgt⟩ := exists_cohesionCurve_gt hγ hd₀ hhi_lt (M := target)
  have hhi_pos : 0 < critHigh γ d₀ :=
    lt_trans (critLow_pos hγ hd₀) (critLow_lt_critHigh hγ h)
  have hcont : ContinuousOn (cohesionCurve γ d₀) (Set.Icc (critHigh γ d₀) b) :=
    (cohesionCurve_continuousOn hγ hd₀).mono
      (fun x hx => ⟨le_trans hhi_pos.le hx.1, lt_of_le_of_lt hx.2 hb.2⟩)
  have hmem : target ∈ Set.Icc (cohesionCurve γ d₀ (critHigh γ d₀)) (cohesionCurve γ d₀ b) :=
    ⟨(lt_trans (hMin_lt_hMax hγ hd₀ h) hcrit).le, hgt.le⟩
  obtain ⟨dtree, hd_mem, hd_eq⟩ := intermediate_value_Icc hb.1.le hcont hmem
  rw [htarget_def] at hd_eq
  have hd_gt : critHigh γ d₀ < dtree := by
    rcases eq_or_lt_of_le hd_mem.1 with h0 | hlt
    · rw [← h0] at hd_eq
      exact absurd (hd_eq.symm.trans_lt (lt_trans (hMin_lt_hMax hγ hd₀ h) hcrit)) (lt_irrefl _)
    · exact hlt
  have hd_lt : dtree < γ := lt_of_le_of_lt hd_mem.2 hb.2
  have hmonoR := cohesionCurve_strictMono_right hγ hd₀ h
  refine ⟨dtree, ⟨⟨hd_gt, hd_lt⟩, (divDrift_eq_zero_iff hγ hr₀ hd_lt).mpr hd_eq, ?_, ?_⟩, ?_⟩
  · intro d hd
    by_cases hle : d ≤ critHigh γ d₀
    · exact hpos_left d ⟨hd.1, hle⟩
    · push Not at hle
      have hdγ : d < γ := lt_trans hd.2 hd_lt
      rw [divDrift_pos_iff hγ hr₀ hdγ, ← hd_eq]
      exact hmonoR ⟨hle.le, hdγ⟩ ⟨hd_gt.le, hd_lt⟩ hd.2
  · intro d hd
    rw [divDrift_neg_iff hγ hr₀ hd.2, ← hd_eq]
    exact hmonoR ⟨hd_gt.le, hd_lt⟩ ⟨le_trans hd_gt.le hd.1.le, hd.2⟩ hd.1
  · intro y ⟨hy_mem, hy_eq, _, _⟩
    have hy_val : cohesionCurve γ d₀ y = cohesionCurve γ d₀ dtree := by
      rw [(divDrift_eq_zero_iff hγ hr₀ hy_mem.2).mp hy_eq, hd_eq]
    exact hmonoR.injOn ⟨hy_mem.1.le, hy_mem.2⟩ ⟨hd_gt.le, hd_lt⟩ hy_val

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
  set target := 2 * μ / r₀ with htarget_def
  have htarget_pos : 0 < target := by positivity
  have hlo_pos := critLow_pos hγ hd₀
  have hlo_lt_hi := critLow_lt_critHigh hγ h
  have hhi_lt_γ := critHigh_lt_gamma hγ hd₀
  have hlo_lt_γ : critLow γ d₀ < γ := lt_trans hlo_lt_hi hhi_lt_γ
  have hmonoL := cohesionCurve_strictMono_left hγ hd₀ h
  have hantiM := cohesionCurve_strictAnti_mid hγ hd₀ h
  have hmonoR := cohesionCurve_strictMono_right hγ hd₀ h
  -- 1. Existence of `dStar ∈ (0, d_lo)`
  have hcontL : ContinuousOn (cohesionCurve γ d₀) (Set.Icc 0 (critLow γ d₀)) :=
    (cohesionCurve_continuousOn hγ hd₀).mono (fun x hx => ⟨hx.1, lt_of_le_of_lt hx.2 hlo_lt_γ⟩)
  have hmemL : target ∈ Set.Icc (cohesionCurve γ d₀ 0) (cohesionCurve γ d₀ (critLow γ d₀)) := by
    rw [cohesionCurve_zero]; exact ⟨htarget_pos.le, hhigh.le⟩
  obtain ⟨dStar, hdS_mem, hdS_eq⟩ := intermediate_value_Icc hlo_pos.le hcontL hmemL
  rw [htarget_def] at hdS_eq
  have hdS_pos : 0 < dStar := by
    rcases eq_or_lt_of_le hdS_mem.1 with h0 | hpos
    · rw [← h0, cohesionCurve_zero] at hdS_eq; linarith
    · exact hpos
  have hdS_lt : dStar < critLow γ d₀ := by
    rcases eq_or_lt_of_le hdS_mem.2 with h0 | hlt
    · rw [h0] at hdS_eq; exact absurd (hhigh.trans_eq hdS_eq) (lt_irrefl _)
    · exact hlt
  -- 2. Existence of `dSep ∈ (d_lo, d_hi)`
  have hcontM : ContinuousOn (cohesionCurve γ d₀) (Set.Icc (critLow γ d₀) (critHigh γ d₀)) :=
    (cohesionCurve_continuousOn hγ hd₀).mono
      (fun x hx => ⟨le_trans hlo_pos.le hx.1, lt_of_le_of_lt hx.2 hhi_lt_γ⟩)
  have hmemM : target ∈ Set.Icc (cohesionCurve γ d₀ (critHigh γ d₀)) (cohesionCurve γ d₀ (critLow γ d₀)) :=
    ⟨hlow.le, hhigh.le⟩
  obtain ⟨dSep, hdP_mem, hdP_eq⟩ := intermediate_value_Icc' hlo_lt_hi.le hcontM hmemM
  rw [htarget_def] at hdP_eq
  have hdP_gt : critLow γ d₀ < dSep := by
    rcases eq_or_lt_of_le hdP_mem.1 with h0 | hlt
    · rw [← h0] at hdP_eq; exact absurd (hhigh.trans_eq hdP_eq) (lt_irrefl _)
    · exact hlt
  have hdP_lt : dSep < critHigh γ d₀ := by
    rcases eq_or_lt_of_le hdP_mem.2 with h0 | hlt
    · rw [h0] at hdP_eq; exact absurd (hlow.trans_eq hdP_eq.symm) (lt_irrefl _)
    · exact hlt
  -- 3. Existence of `dTree ∈ (d_hi, γ)`
  obtain ⟨b, hb, hgt⟩ := exists_cohesionCurve_gt hγ hd₀ hhi_lt_γ (M := target)
  have hcontR : ContinuousOn (cohesionCurve γ d₀) (Set.Icc (critHigh γ d₀) b) :=
    (cohesionCurve_continuousOn hγ hd₀).mono
      (fun x hx => ⟨le_trans (lt_trans hlo_pos hlo_lt_hi).le hx.1, lt_of_le_of_lt hx.2 hb.2⟩)
  have hmemR : target ∈ Set.Icc (cohesionCurve γ d₀ (critHigh γ d₀)) (cohesionCurve γ d₀ b) :=
    ⟨hlow.le, hgt.le⟩
  obtain ⟨dTree, hdT_mem, hdT_eq⟩ := intermediate_value_Icc hb.1.le hcontR hmemR
  rw [htarget_def] at hdT_eq
  have hdT_gt : critHigh γ d₀ < dTree := by
    rcases eq_or_lt_of_le hdT_mem.1 with h0 | hlt
    · rw [← h0] at hdT_eq; exact absurd (hlow.trans_eq hdT_eq.symm) (lt_irrefl _)
    · exact hlt
  have hdT_lt : dTree < γ := lt_of_le_of_lt hdT_mem.2 hb.2
  -- Assemble all three equilibria and exact basin signs
  refine ⟨dStar, dSep, dTree,
    hdS_pos, hdS_lt, hdP_gt, hdP_lt, hdT_gt, hdT_lt,
    (divDrift_eq_zero_iff hγ hr₀ (lt_trans hdS_lt hlo_lt_γ)).mpr hdS_eq,
    (divDrift_eq_zero_iff hγ hr₀ (lt_trans hdP_lt hhi_lt_γ)).mpr hdP_eq,
    (divDrift_eq_zero_iff hγ hr₀ hdT_lt).mpr hdT_eq,
    ?_, ?_, ?_, ?_⟩
  · -- `[0, dStar)`: `h < target` ⇒ `divDrift > 0`
    intro d hd
    have hdγ : d < γ := lt_trans (lt_trans hd.2 hdS_lt) hlo_lt_γ
    rw [divDrift_pos_iff hγ hr₀ hdγ, ← hdS_eq]
    exact hmonoL ⟨hd.1, (lt_trans hd.2 hdS_lt).le⟩ ⟨hdS_pos.le, hdS_lt.le⟩ hd.2
  · -- `(dStar, dSep)`: `h > target` ⇒ `divDrift < 0`
    intro d hd
    have hdγ : d < γ := lt_trans (lt_trans hd.2 hdP_lt) hhi_lt_γ
    rw [divDrift_neg_iff hγ hr₀ hdγ]
    by_cases hle : d ≤ critLow γ d₀
    · rw [← hdS_eq]
      exact hmonoL ⟨hdS_pos.le, hdS_lt.le⟩ ⟨by linarith [hd.1], hle⟩ hd.1
    · push Not at hle
      rw [← hdP_eq]
      exact hantiM ⟨hle.le, (lt_trans hd.2 hdP_lt).le⟩ ⟨hdP_gt.le, hdP_lt.le⟩ hd.2
  · -- `(dSep, dTree)`: `h < target` ⇒ `divDrift > 0`
    intro d hd
    have hdγ : d < γ := lt_trans hd.2 hdT_lt
    rw [divDrift_pos_iff hγ hr₀ hdγ]
    by_cases hle : d ≤ critHigh γ d₀
    · rw [← hdP_eq]
      exact hantiM ⟨hdP_gt.le, hdP_lt.le⟩ ⟨by linarith [hd.1], hle⟩ hd.1
    · push Not at hle
      rw [← hdT_eq]
      exact hmonoR ⟨hle.le, hdγ⟩ ⟨hdT_gt.le, hdT_lt⟩ hd.2
  · -- `(dTree, γ)`: `h > target` ⇒ `divDrift < 0`
    intro d hd
    rw [divDrift_neg_iff hγ hr₀ hd.2, ← hdT_eq]
    exact hmonoR ⟨hdT_gt.le, hdT_lt⟩ ⟨le_trans hdT_gt.le hd.1.le, hd.2⟩ hd.1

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
  have hlo_pos := critLow_pos hγ hd₀
  have hlo_lt_γ : critLow γ d₀ < γ := lt_trans (critLow_lt_critHigh hγ h) (critHigh_lt_gamma hγ hd₀)
  have hneg_right : ∀ d ∈ Set.Ico (critLow γ d₀) γ, divDrift μ r₀ γ d₀ d < 0 := by
    intro d hd
    rw [divDrift_neg_iff hγ hr₀ hd.2]
    exact lt_of_lt_of_le hcomm (hMin_le_cohesionCurve_on_Ico hγ hd₀ h hd.1 hd.2)
  refine ⟨hneg_right, ?_⟩
  set target := 2 * μ / r₀ with htarget_def
  have htarget_pos : 0 < target := by positivity
  have htarget_lt_max : target < hMax γ d₀ := lt_trans hcomm (hMin_lt_hMax hγ hd₀ h)
  have hcontL : ContinuousOn (cohesionCurve γ d₀) (Set.Icc 0 (critLow γ d₀)) :=
    (cohesionCurve_continuousOn hγ hd₀).mono (fun x hx => ⟨hx.1, lt_of_le_of_lt hx.2 hlo_lt_γ⟩)
  have hmemL : target ∈ Set.Icc (cohesionCurve γ d₀ 0) (cohesionCurve γ d₀ (critLow γ d₀)) := by
    rw [cohesionCurve_zero]; exact ⟨htarget_pos.le, htarget_lt_max.le⟩
  obtain ⟨dStar, hdS_mem, hdS_eq⟩ := intermediate_value_Icc hlo_pos.le hcontL hmemL
  rw [htarget_def] at hdS_eq htarget_lt_max
  have hdS_pos : 0 < dStar := by
    rcases eq_or_lt_of_le hdS_mem.1 with h0 | hpos
    · rw [← h0, cohesionCurve_zero] at hdS_eq; linarith
    · exact hpos
  have hdS_lt : dStar < critLow γ d₀ := by
    rcases eq_or_lt_of_le hdS_mem.2 with h0 | hlt
    · rw [h0] at hdS_eq; exact absurd (htarget_lt_max.trans_eq hdS_eq) (lt_irrefl _)
    · exact hlt
  have hmonoL := cohesionCurve_strictMono_left hγ hd₀ h
  refine ⟨dStar, ⟨⟨hdS_pos, hdS_lt⟩,
    (divDrift_eq_zero_iff hγ hr₀ (lt_trans hdS_lt hlo_lt_γ)).mpr hdS_eq, ?_, ?_⟩, ?_⟩
  · intro d hd
    have hdγ : d < γ := lt_trans (lt_trans hd.2 hdS_lt) hlo_lt_γ
    rw [divDrift_pos_iff hγ hr₀ hdγ, ← hdS_eq]
    exact hmonoL ⟨hd.1, (lt_trans hd.2 hdS_lt).le⟩ ⟨hdS_pos.le, hdS_lt.le⟩ hd.2
  · intro d hd
    by_cases hle : d ≤ critLow γ d₀
    · have hdγ : d < γ := lt_of_le_of_lt hle hlo_lt_γ
      rw [divDrift_neg_iff hγ hr₀ hdγ, ← hdS_eq]
      exact hmonoL ⟨hdS_pos.le, hdS_lt.le⟩ ⟨by linarith [hd.1], hle⟩ hd.1
    · push Not at hle
      exact hneg_right d ⟨hle.le, hd.2⟩
  · intro y ⟨hy_mem, hy_eq, _, _⟩
    have hy_val : cohesionCurve γ d₀ y = cohesionCurve γ d₀ dStar := by
      rw [(divDrift_eq_zero_iff hγ hr₀ (lt_trans hy_mem.2 hlo_lt_γ)).mp hy_eq, hdS_eq]
    exact hmonoL.injOn ⟨hy_mem.1.le, hy_mem.2.le⟩ ⟨hdS_pos.le, hdS_lt.le⟩ hy_val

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
  have hr₂ : 0 < r₂ := lt_trans hr₁ hrlt
  have hhi_lt := critHigh_lt_gamma hγ hd₀
  have hv1 := (divDrift_eq_zero_iff hγ hr₁ (lt_of_le_of_lt h1mem.2 hhi_lt)).mp h1eq
  have hv2 := (divDrift_eq_zero_iff hγ hr₂ (lt_of_le_of_lt h2mem.2 hhi_lt)).mp h2eq
  have hlt_val : cohesionCurve γ d₀ dSep₂ < cohesionCurve γ d₀ dSep₁ := by
    rw [hv1, hv2]
    exact div_lt_div_of_pos_left (by positivity) hr₁ hrlt
  by_contra hge
  push Not at hge
  rcases eq_or_lt_of_le hge with rfl | hgt
  · exact lt_irrefl _ hlt_val
  · have := cohesionCurve_strictAnti_mid hγ hd₀ h h2mem h1mem hgt
    linarith

/-- **Freeze ANI (`1 - d₊`) strictly decreases as recombination-to-mutation rises**
    (Paper II §6.6 Prediction 2). -/
theorem freeze_ani_strictAnti_in_recomb {μ r₁ r₂ γ d₀ dSep₁ dSep₂ : ℝ}
    (hμ : 0 < μ) (hr₁ : 0 < r₁) (hrlt : r₁ < r₂) (hγ : 0 < γ) (hd₀ : 0 < d₀) (h : d₀ < γ / 4)
    (h1mem : dSep₁ ∈ Set.Icc (critLow γ d₀) (critHigh γ d₀))
    (h2mem : dSep₂ ∈ Set.Icc (critLow γ d₀) (critHigh γ d₀))
    (h1eq : divDrift μ r₁ γ d₀ dSep₁ = 0)
    (h2eq : divDrift μ r₂ γ d₀ dSep₂ = 0) :
    1 - dSep₂ < 1 - dSep₁ := by
  have := separatrix_strictMono_in_recomb hμ hr₁ hrlt hγ hd₀ h h1mem h2mem h1eq h2eq
  linarith

/-- **Within-species star divergence `d₋` strictly shrinks as recombination rises.** -/
theorem star_radius_strictAnti_in_recomb {μ r₁ r₂ γ d₀ dStar₁ dStar₂ : ℝ}
    (hμ : 0 < μ) (hr₁ : 0 < r₁) (hrlt : r₁ < r₂) (hγ : 0 < γ) (hd₀ : 0 < d₀) (h : d₀ < γ / 4)
    (h1mem : dStar₁ ∈ Set.Icc 0 (critLow γ d₀))
    (h2mem : dStar₂ ∈ Set.Icc 0 (critLow γ d₀))
    (h1eq : divDrift μ r₁ γ d₀ dStar₁ = 0)
    (h2eq : divDrift μ r₂ γ d₀ dStar₂ = 0) :
    dStar₂ < dStar₁ := by
  have hr₂ : 0 < r₂ := lt_trans hr₁ hrlt
  have hlo_lt := lt_trans (critLow_lt_critHigh hγ h) (critHigh_lt_gamma hγ hd₀)
  have hv1 := (divDrift_eq_zero_iff hγ hr₁ (lt_of_le_of_lt h1mem.2 hlo_lt)).mp h1eq
  have hv2 := (divDrift_eq_zero_iff hγ hr₂ (lt_of_le_of_lt h2mem.2 hlo_lt)).mp h2eq
  have hlt_val : cohesionCurve γ d₀ dStar₂ < cohesionCurve γ d₀ dStar₁ := by
    rw [hv1, hv2]
    exact div_lt_div_of_pos_left (by positivity) hr₁ hrlt
  by_contra hge
  push Not at hge
  rcases eq_or_lt_of_le hge with rfl | hgt
  · exact lt_irrefl _ hlt_val
  · have := cohesionCurve_strictMono_left hγ hd₀ h h1mem h2mem hgt
    linarith

/-! ### 8. Small-divergence limit (`Φ_lin = r₀ d₀ / (2 μ e)`) and Pamilo–Nei concordance -/

/-- Exact global maximum of the unsaturated cohesion force:
    `d · exp(-d / d₀) ≤ d₀ / e` for all `d ≥ 0`, attained at `d = d₀`. -/
theorem linear_cohesion_le_max {d₀ d : ℝ} (hd₀ : 0 < d₀) :
    linearCohesion d₀ d ≤ d₀ / Real.exp 1 := by
  unfold linearCohesion
  have h1 : d / d₀ ≤ Real.exp (d / d₀ - 1) := by
    have := Real.add_one_le_exp (d / d₀ - 1)
    linarith
  have h2 : Real.exp (d / d₀ - 1) = Real.exp (d / d₀) / Real.exp 1 := by
    rw [Real.exp_sub]
  rw [h2] at h1
  have h3 : (d / d₀) * Real.exp (-d / d₀) ≤ (Real.exp 1)⁻¹ := by
    have hexp_pos : 0 < Real.exp (-d / d₀) := Real.exp_pos _
    have hmul := mul_le_mul_of_nonneg_right h1 hexp_pos.le
    have hcancel : Real.exp (d / d₀) / Real.exp 1 * Real.exp (-d / d₀) = (Real.exp 1)⁻¹ := by
      rw [div_mul_eq_mul_div, ← Real.exp_add]
      have : d / d₀ + -d / d₀ = 0 := by ring
      rw [this, Real.exp_zero, one_div]
    rwa [hcancel] at hmul
  have h4 := mul_le_mul_of_nonneg_left h3 hd₀.le
  have hlhs : d₀ * (d / d₀ * Real.exp (-d / d₀)) = d * Real.exp (-d / d₀) := by
    field_simp [hd₀.ne']
  rw [hlhs, ← div_eq_mul_inv] at h4
  exact h4

theorem linear_cohesion_at_d0 {d₀ : ℝ} (hd₀ : 0 < d₀) :
    linearCohesion d₀ d₀ = d₀ / Real.exp 1 := by
  unfold linearCohesion
  rw [neg_div, div_self hd₀.ne', Real.exp_neg, div_eq_mul_inv]

/-- **Unsaturated unconditional freeze:** when `Φ_lin = r₀ d₀ / (2 μ e) < 1`,
    divergence grows at least at rate `2 μ (1 - Φ_lin) > 0` for all `d`. -/
theorem linear_unconditional_freeze {μ r₀ d₀ d : ℝ}
    (hμ : 0 < μ) (hr₀ : 0 ≤ r₀) (hd₀ : 0 < d₀) :
    2 * μ * (1 - linearFreezeNumber μ r₀ d₀) ≤ linearDivDrift μ r₀ d₀ d := by
  unfold linearDivDrift linearFreezeNumber
  have hmax := linear_cohesion_le_max (d₀ := d₀) (d := d) hd₀
  have hmul := mul_le_mul_of_nonneg_left hmax hr₀
  have hsimp : 2 * μ * (1 - r₀ * d₀ / (2 * μ * Real.exp 1)) = 2 * μ - r₀ * (d₀ / Real.exp 1) := by
    have he : Real.exp 1 ≠ 0 := (Real.exp_pos 1).ne'
    field_simp [hμ.ne', he]
  linarith

/-- Pamilo–Nei concordance starts at `1/3` for a star (`T = 0`), rises strictly
    with internal branch length `T`, stays below `1`, and tends to `1` as `T → ∞`. -/
theorem concordance_zero : concordance 0 = 1 / 3 := by
  unfold concordance; norm_num

theorem concordance_strictMono : StrictMono concordance := by
  intro T₁ T₂ hlt
  unfold concordance
  have : Real.exp (-T₂) < Real.exp (-T₁) := Real.exp_lt_exp.mpr (by linarith)
  linarith

theorem concordance_lt_one (T : ℝ) : concordance T < 1 := by
  unfold concordance
  linarith [Real.exp_pos (-T)]

theorem concordance_tendsto_one : Tendsto concordance atTop (𝓝 1) := by
  unfold concordance
  have h0 : Tendsto (fun T : ℝ => Real.exp (-T)) atTop (𝓝 0) :=
    Real.tendsto_exp_atBot.comp tendsto_neg_atTop_atBot
  have h1 : Tendsto (fun T : ℝ => 1 - (2 / 3) * Real.exp (-T)) atTop (𝓝 (1 - (2 / 3) * 0)) :=
    tendsto_const_nhds.sub (h0.const_mul (2 / 3))
  simpa using h1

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
  by_contra hnot
  push Not at hnot
  rcases hnot with ⟨T, hT0, hTs⟩
  let S : Set ℝ := {t : ℝ | 0 ≤ t ∧ s ≤ d t}
  have hSne : S.Nonempty := ⟨T, hT0, hTs⟩
  have hSbd : BddBelow S := ⟨0, fun t ht => ht.1⟩
  set t₁ := sInf S with ht₁_def
  have ht₁_nn : 0 ≤ t₁ := le_csInf hSne (fun t ht => ht.1)
  have hcont_t₁ : ContinuousAt d t₁ := (hode t₁ ht₁_nn).continuousAt
  have ht₁_ge : s ≤ d t₁ := by
    by_contra hlt
    push Not at hlt
    obtain ⟨δ, hδpos, hδ⟩ := Metric.continuousAt_iff.mp hcont_t₁ (s - d t₁) (by linarith)
    obtain ⟨u, huS, hult⟩ := exists_lt_of_csInf_lt hSne (by linarith : t₁ < t₁ + δ)
    have hle : t₁ ≤ u := csInf_le hSbd huS
    have hdist : dist u t₁ < δ := by
      rw [Real.dist_eq, abs_of_nonneg (by linarith)]
      linarith
    have hdu := hδ hdist
    rw [Real.dist_eq, abs_lt] at hdu
    linarith [huS.2]
  have ht₁_pos : 0 < t₁ := by
    rcases eq_or_lt_of_le ht₁_nn with h0eq | hpos
    · rw [← h0eq] at ht₁_ge; linarith
    · exact hpos
  have hbelow : ∀ t, 0 ≤ t → t < t₁ → d t < s := by
    intro t ht0 htlt
    by_contra hge
    push Not at hge
    exact not_le_of_gt htlt (csInf_le hSbd ⟨ht0, hge⟩)
  have ht₁_eq : d t₁ = s := by
    apply le_antisymm _ ht₁_ge
    by_contra hgt
    push Not at hgt
    obtain ⟨δ, hδpos, hδ⟩ := Metric.continuousAt_iff.mp hcont_t₁ (d t₁ - s) (by linarith)
    set u := max 0 (t₁ - δ / 2)
    have hu0 : 0 ≤ u := le_max_left _ _
    have hult : u < t₁ := max_lt ht₁_pos (by linarith)
    have hdist : dist u t₁ < δ := by
      rw [Real.dist_eq, abs_of_nonpos (by linarith)]
      have : t₁ - δ / 2 ≤ u := le_max_right _ _
      linarith
    have hdu := hδ hdist
    rw [Real.dist_eq, abs_lt] at hdu
    have := hbelow u hu0 hult
    linarith
  obtain ⟨δ, hδpos, hδ⟩ := Metric.continuousAt_iff.mp hcont_t₁ (s - a) (by linarith)
  set t₀ := max 0 (t₁ - δ / 2)
  have ht₀_nn : 0 ≤ t₀ := le_max_left _ _
  have ht₀_lt : t₀ < t₁ := max_lt ht₁_pos (by linarith)
  have habove_a : ∀ x ∈ Set.Icc t₀ t₁, a < d x := by
    intro x hx
    have hdist : dist x t₁ < δ := by
      rw [Real.dist_eq, abs_of_nonpos (by linarith [hx.2])]
      have : t₁ - δ / 2 ≤ t₀ := le_max_right _ _
      linarith [hx.1]
    have hdx := hδ hdist
    rw [ht₁_eq, Real.dist_eq, abs_lt] at hdx
    linarith
  have hcont_on : ContinuousOn d (Set.Icc t₀ t₁) := fun x hx =>
    (hode x (le_trans ht₀_nn hx.1)).continuousAt.continuousWithinAt
  have hderiv_on : ∀ x ∈ Set.Ioo t₀ t₁, HasDerivAt d (f (d x)) x := fun x hx =>
    hode x (le_trans ht₀_nn hx.1.le)
  obtain ⟨c, hc_mem, hc_eq⟩ := exists_hasDerivAt_eq_slope d (fun x => f (d x))
    ht₀_lt hcont_on hderiv_on
  have hdc_mem : d c ∈ Set.Ioo a s :=
    ⟨habove_a c ⟨hc_mem.1.le, hc_mem.2.le⟩, hbelow c (le_trans ht₀_nn hc_mem.1.le) hc_mem.2⟩
  have hfneg : f (d c) < 0 := hneg (d c) hdc_mem
  have hslope_pos : 0 < (d t₁ - d t₀) / (t₁ - t₀) :=
    div_pos (by linarith [hbelow t₀ ht₀_nn ht₀_lt, ht₁_eq]) (by linarith)
  linarith

/-- **Abstract 1D repelling-threshold invariance (above):**
    if a vector field `f` is strictly positive on `(s, b)` and `d'(t) = f(d(t))`
    starts above `s` (`s < d(0)`), then `s < d(t)` for *all* `t ≥ 0`. -/
theorem repeller_invariant_above {f d : ℝ → ℝ} {s b : ℝ}
    (hb : s < b)
    (hpos : ∀ x ∈ Set.Ioo s b, 0 < f x)
    (hode : ∀ t ≥ 0, HasDerivAt d (f (d t)) t)
    (h0 : s < d 0) :
    ∀ t ≥ 0, s < d t := by
  have hneg : ∀ x ∈ Set.Ioo (-b) (-s), (-f (-x)) < 0 := by
    intro x hx
    have : -x ∈ Set.Ioo s b := ⟨by linarith [hx.2], by linarith [hx.1]⟩
    linarith [hpos (-x) this]
  have hode_neg : ∀ t ≥ 0, HasDerivAt (fun u => -d u) (-f (-(-d t))) t := by
    intro t ht
    simpa only [neg_neg] using (hode t ht).fun_neg
  have hbelow := repeller_invariant_below (f := fun x => -f (-x)) (d := fun u => -d u)
    (a := -b) (s := -s) (by linarith) hneg hode_neg (by linarith)
  intro t ht
  linarith [hbelow t ht]

/-- **Abstract 1D finite-time positive runaway:** if `f` is continuous and strictly positive
    on `(s, b)`, and `d` solves `d'(t) = f(d(t))` starting at `d(0) ∈ (s, M)` with `M < b`,
    then `d` surpasses `M` in finite time. -/
theorem drift_pos_reaches_threshold {f d : ℝ → ℝ} {s M b : ℝ}
    (hs : s < d 0) (hM : d 0 < M) (hb : M < b)
    (hpos : ∀ x ∈ Set.Ioo s b, 0 < f x)
    (hcont_f : ContinuousOn f (Set.Icc (d 0) M))
    (hode : ∀ t ≥ 0, HasDerivAt d (f (d t)) t) :
    ∃ T ≥ 0, M < d T := by
  by_contra hnot
  push Not at hnot
  have habove : ∀ t ≥ 0, s < d t :=
    repeller_invariant_above (lt_trans (lt_trans hs hM) hb) hpos hode hs
  have hderiv_pos : ∀ t ∈ interior (Set.Ici (0 : ℝ)), 0 < deriv d t := by
    intro t ht
    rw [interior_Ici] at ht
    rw [(hode t ht.le).deriv]
    exact hpos (d t) ⟨habove t ht.le, lt_of_le_of_lt (hnot t ht.le) hb⟩
  have hcont_d : ContinuousOn d (Set.Ici (0 : ℝ)) := fun t ht =>
    (hode t ht).continuousAt.continuousWithinAt
  have hmono : StrictMonoOn d (Set.Ici (0 : ℝ)) :=
    strictMonoOn_of_deriv_pos (convex_Ici 0) hcont_d hderiv_pos
  have hin_Icc : ∀ t ≥ 0, d t ∈ Set.Icc (d 0) M := by
    intro t ht
    refine ⟨?_, hnot t ht⟩
    rcases eq_or_lt_of_le ht with rfl | hpos_t
    · exact le_rfl
    · exact (hmono (Set.mem_Ici.mpr le_rfl) ht hpos_t).le
  obtain ⟨x₀, hx₀_mem, hx₀_min⟩ :=
    isCompact_Icc.exists_isMinOn ⟨d 0, le_rfl, hM.le⟩ hcont_f
  have hv_pos : 0 < f x₀ :=
    hpos x₀ ⟨lt_of_lt_of_le hs hx₀_mem.1, lt_of_le_of_lt hx₀_mem.2 hb⟩
  set T := (M - d 0) / f x₀ + 1
  have hT_pos : 0 < T := by positivity
  have hcont_on : ContinuousOn d (Set.Icc 0 T) := fun t ht =>
    (hode t ht.1).continuousAt.continuousWithinAt
  have hderiv_on : ∀ t ∈ Set.Ioo 0 T, HasDerivAt d (f (d t)) t := fun t ht =>
    hode t ht.1.le
  obtain ⟨c, hc_mem, hc_eq⟩ := exists_hasDerivAt_eq_slope d (fun t => f (d t))
    hT_pos hcont_on hderiv_on
  have hfc_ge : f x₀ ≤ f (d c) := hx₀_min (hin_Icc c hc_mem.1.le)
  rw [hc_eq, sub_zero, le_div_iff₀ hT_pos] at hfc_ge
  have hbound : d T ≤ M := hnot T hT_pos.le
  have hcalc : f x₀ * T = M - d 0 + f x₀ := by
    change f x₀ * ((M - d 0) / f x₀ + 1) = M - d 0 + f x₀
    field_simp [hv_pos.ne']
  linarith

/-- **Continuous-time Star-Basin Invariance (Loop I dynamical hysteresis, Part 1):**
    in the bistable regime, any solution `d(t)` of the closed-loop divergence ODE
    starting below the Freeze Separatrix (`d(0) < d₊`) remains strictly below `d₊`
    for all future time `t ≥ 0`. -/
theorem star_basin_forward_invariant {μ r₀ γ d₀ dStar dSep : ℝ} {d : ℝ → ℝ}
    (hord : dStar < dSep)
    (hneg : ∀ x ∈ Set.Ioo dStar dSep, divDrift μ r₀ γ d₀ x < 0)
    (hode : ∀ t ≥ 0, HasDerivAt d (divDrift μ r₀ γ d₀ (d t)) t)
    (h0 : d 0 < dSep) :
    ∀ t ≥ 0, d t < dSep :=
  repeller_invariant_below hord hneg hode h0

/-- **Continuous-time Tree-Basin Invariance (Loop I dynamical hysteresis, Part 2):**
    once a lineage pair crosses the Freeze Separatrix (`d₊ < d(0)`), any solution
    `d(t)` of the closed-loop divergence ODE remains strictly above `d₊` forever —
    speciation is dynamically irreversible without external perturbation. -/
theorem tree_basin_forward_invariant {μ r₀ γ d₀ dSep dTree : ℝ} {d : ℝ → ℝ}
    (hord : dSep < dTree)
    (hpos : ∀ x ∈ Set.Ioo dSep dTree, 0 < divDrift μ r₀ γ d₀ x)
    (hode : ∀ t ≥ 0, HasDerivAt d (divDrift μ r₀ γ d₀ (d t)) t)
    (h0 : dSep < d 0) :
    ∀ t ≥ 0, dSep < d t :=
  repeller_invariant_above hord hpos hode h0

/-- **Finite-time runaway to the frozen tree:** any solution of the closed-loop ODE
    starting past the Freeze Separatrix (`d₊ < d(0) < M < d_tree`) exceeds every
    intermediate divergence threshold `M < d_tree` in finite time. -/
theorem tree_basin_runaway_freeze {μ r₀ γ d₀ dSep dTree M : ℝ} {d : ℝ → ℝ}
    (hs : dSep < d 0) (hM : d 0 < M) (hMT : M < dTree)
    (hpos : ∀ x ∈ Set.Ioo dSep dTree, 0 < divDrift μ r₀ γ d₀ x)
    (hode : ∀ t ≥ 0, HasDerivAt d (divDrift μ r₀ γ d₀ (d t)) t) :
    ∃ T ≥ 0, M < d T := by
  have hcont_f : ContinuousOn (divDrift μ r₀ γ d₀) (Set.Icc (d 0) M) := by
    unfold divDrift mmrRate
    exact Continuous.continuousOn (by fun_prop)
  exact drift_pos_reaches_threshold hs hM hMT hpos hcont_f hode

/-- **Finite-time re-coalescence into the cohesive star:** any solution starting
    between the cohesive star and the Freeze Separatrix (`d₋ < M < d(0) < d₊`)
    contracts strictly below `M` in finite time. -/
theorem star_basin_recoalescence {μ r₀ γ d₀ dStar dSep M : ℝ} {d : ℝ → ℝ}
    (ha : dStar < M) (hM : M < d 0) (hs : d 0 < dSep)
    (hneg : ∀ x ∈ Set.Ioo dStar dSep, divDrift μ r₀ γ d₀ x < 0)
    (hode : ∀ t ≥ 0, HasDerivAt d (divDrift μ r₀ γ d₀ (d t)) t) :
    ∃ T ≥ 0, d T < M := by
  have hpos_neg : ∀ x ∈ Set.Ioo (-dSep) (-dStar), 0 < -(divDrift μ r₀ γ d₀ (-x)) := by
    intro x hx
    have : -x ∈ Set.Ioo dStar dSep := ⟨by linarith [hx.2], by linarith [hx.1]⟩
    linarith [hneg (-x) this]
  have hcont_neg : ContinuousOn (fun x => -(divDrift μ r₀ γ d₀ (-x))) (Set.Icc (-d 0) (-M)) := by
    unfold divDrift mmrRate
    exact Continuous.continuousOn (by fun_prop)
  have hode_neg : ∀ t ≥ 0, HasDerivAt (fun u => -d u) (-(divDrift μ r₀ γ d₀ (-(-d t)))) t := by
    intro t ht
    simpa only [neg_neg] using (hode t ht).fun_neg
  obtain ⟨T, hT0, hTM⟩ := drift_pos_reaches_threshold
    (f := fun x => -(divDrift μ r₀ γ d₀ (-x))) (d := fun u => -d u)
    (s := -dSep) (M := -M) (b := -dStar)
    (by linarith) (by linarith) (by linarith) hpos_neg hcont_neg hode_neg
  exact ⟨T, hT0, by linarith⟩

end ActiveGeometry.RelationalFreeze
