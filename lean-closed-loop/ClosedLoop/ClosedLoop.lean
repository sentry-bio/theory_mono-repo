/-
  Master Synthesis: Closed-Loop Active Geometry
  =============================================

  Unifies Feedback Loops I, II, and III into a single coupled mathematical
  architecture showing how an evolving system's internal readers (mismatch
  repair and purifying/viability selection) dynamically sculpt all three walls
  of Paper II's depth window:

  1. **Recombination's two-sided window duality (`recombination_window_duality`):**
     Recombination controls *both* ends of the readable tree simultaneously:
       * Lower edge (Loop I): raising exchange raises the Freeze Separatrix `d₊`
         (lowering Freeze ANI `1 − d₊`) and shrinks within-species star divergence `d₋`;
         once a split crosses `d₊`, mismatch repair throttles exchange exponentially
         and Pamilo–Nei concordance locks toward `1`.
       * Upper edge (Loop II): breaking chromosomal linkage (`c₂ < c₁`) protects
         effective population size `N_e(L)` from linked background selection, keeping
         `α_eff = 1 / (2 N_e s̄)` small and preserving deep-time power-law reading depth.

  2. **Selection's two-wall duality (`selection_two_wall_duality`,
     `polynomial_trait_room_eventually_crowds`):**
     Purifying/viability selection acts with opposite signs on the sequence tape
     versus in phenotype/trait space:
       * On the sequence tape (clock-limited when `L > L_cross`), heterogeneous
         purifying selection generates the slow-rate tail `α_eff = 1 / (2 N_e s̄)`
         and strictly boosts the deep-time reading-depth exponent toward `1/2`.
       * In a polynomial viable trait space (`P(r) ≤ C · (1 + r)^m`, such as
         morphology or KEGG pathways), exponentially growing lineages `e^{β t}`
         eventually exceed `P(c t)`, forcing pigeonhole collisions (homoplasy).

  3. **Closed-loop Active Geometry master package (`active_geometry_closed_loop_summary`):**
     Packages the sharp DNA reader tolerance ceiling (`3/16 = 18.75%`), the bistable
     three-equilibrium speciation freeze, the Kimura–DFE `N_e`–Depth exponent hierarchy,
     and the universal `√L` fixed-`τ` multi-rate ceiling into one master theorem.
-/
import RelationalFreeze
import SelectionRateTail
import MultiRateRecorder
import Mathlib.Analysis.SpecialFunctions.Pow.Asymptotics
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

namespace ActiveGeometry.ClosedLoop

open Filter Real
open ActiveGeometry.RelationalFreeze
open ActiveGeometry.SelectionRateTail
open ActiveGeometry.MultiRateRecorder

/-! ### 1. Recombination controls both ends of the readable window -/

/-- **Recombination's two-sided window duality.**
    Comparing two recombination regimes (`0 < r₁ < r₂` for homologous exchange,
    and weaker chromosomal linkage `c₂ < c₁` for linked background selection):
      1. At the *shallow* edge (Loop I), higher exchange `r₂ > r₁` strictly raises
         the Freeze Separatrix `d₊` (strictly lowering Freeze ANI `1 - d₊`) while
         shrinking the cohesive within-species star divergence `d₋`.
      2. At the *deep* edge (Loop II), weaker linkage `c₂ < c₁` strictly raises
         `N_e(L)` and strictly increases the deep-time reading-depth exponent
         `selWeightedExp (N_e(L)) s̄`. -/
theorem recombination_window_duality
    {μ r₁ r₂ γ d₀ dStar₁ dStar₂ dSep₁ dSep₂ N₀ c₁ c₂ sbar L : ℝ}
    (hμ : 0 < μ) (hr₁ : 0 < r₁) (hrlt : r₁ < r₂)
    (hγ : 0 < γ) (hd₀ : 0 < d₀) (hsharp : d₀ < γ / 4)
    (hs1 : dStar₁ ∈ Set.Icc 0 (critLow γ d₀))
    (hs2 : dStar₂ ∈ Set.Icc 0 (critLow γ d₀))
    (hp1 : dSep₁ ∈ Set.Icc (critLow γ d₀) (critHigh γ d₀))
    (hp2 : dSep₂ ∈ Set.Icc (critLow γ d₀) (critHigh γ d₀))
    (hstar1 : divDrift μ r₁ γ d₀ dStar₁ = 0)
    (hstar2 : divDrift μ r₂ γ d₀ dStar₂ = 0)
    (hsep1 : divDrift μ r₁ γ d₀ dSep₁ = 0)
    (hsep2 : divDrift μ r₂ γ d₀ dSep₂ = 0)
    (hN₀ : 0 < N₀) (hsbar : 0 < sbar) (hL : 0 < L) (hclt : c₂ < c₁) :
    (dStar₂ < dStar₁) ∧
    (1 - dSep₂ < 1 - dSep₁) ∧
    (selWeightedExp (bgsEffectivePop N₀ c₁ μ L) sbar <
      selWeightedExp (bgsEffectivePop N₀ c₂ μ L) sbar) :=
  ⟨star_radius_strictAnti_in_recomb hμ hr₁ hrlt hγ hd₀ hsharp hs1 hs2 hstar1 hstar2,
   freeze_ani_strictAnti_in_recomb hμ hr₁ hrlt hγ hd₀ hsharp hp1 hp2 hsep1 hsep2,
   recombination_protects_depth_exponent hN₀ hμ hsbar hL hclt⟩

/-! ### 2. Selection's two-wall duality (slow-site memory vs. trait-space crowding) -/

/-- **Forced homoplasy in polynomial trait rooms.**
    If a clade diversifies exponentially (`exp(β t)`, `β > 0`) while viability
    and developmental constraints restrict its trait space to polynomial packing
    growth `C · (1 + c t)^m` (mirroring KEGG's `r²–r⁴` growth and Wagner's
    morphospace exhaustion), then for all sufficiently large depths `t`,
    lineages strictly outnumber distinguishable trait states — forcing
    convergence (homoplasy) by Paper I's finite-depth min form. -/
theorem polynomial_trait_room_eventually_crowds
    {β C c : ℝ} (m : ℕ) (hβ : 0 < β) (hC : 0 < C) (hc : 0 < c) :
    ∀ᶠ t : ℝ in atTop, C * (1 + c * t) ^ m < Real.exp (β * t) := by
  have hlo := isLittleO_pow_exp_atTop (n := m)
  -- `u^m = o(exp u)` as `u → ∞`; substitute `u = β t` and bound `1 + c t ≤ ((c + 1)/β) · (β t)`
  set K : ℝ := C * ((c + 1) / β) ^ m with hK_def
  have hKpos : 0 < K := by positivity
  have hsmall : (0 : ℝ) < (2 * K)⁻¹ := by positivity
  have hev := hlo.bound hsmall
  have hcomp : Tendsto (fun t : ℝ => β * t) atTop atTop :=
    tendsto_id.const_mul_atTop hβ
  have hev_t := hcomp.eventually hev
  filter_upwards [hev_t, eventually_ge_atTop (1 : ℝ)] with t ht h1
  have htpos : 0 < t := by linarith
  have hβt : 0 < β * t := by positivity
  rw [Real.norm_eq_abs, Real.norm_eq_abs, abs_of_pos (pow_pos hβt m),
    abs_of_pos (Real.exp_pos _)] at ht
  have hbase : 1 + c * t ≤ ((c + 1) / β) * (β * t) := by
    have hsimp : ((c + 1) / β) * (β * t) = (c + 1) * t := by field_simp [hβ.ne']
    rw [hsimp]; nlinarith
  have hpow : (1 + c * t) ^ m ≤ ((c + 1) / β) ^ m * (β * t) ^ m := by
    rw [← mul_pow]
    exact pow_le_pow_left₀ (by positivity) hbase m
  have hmul : C * (1 + c * t) ^ m ≤ K * (β * t) ^ m := by
    calc C * (1 + c * t) ^ m
        ≤ C * (((c + 1) / β) ^ m * (β * t) ^ m) := mul_le_mul_of_nonneg_left hpow hC.le
      _ = K * (β * t) ^ m := by rw [hK_def]; ring
  have h2 : K * (β * t) ^ m ≤ Real.exp (β * t) / 2 := by
    have h := mul_le_mul_of_nonneg_left ht hKpos.le
    have hcancel : K * ((2 * K)⁻¹ * Real.exp (β * t)) = Real.exp (β * t) / 2 := by
      field_simp [hKpos.ne']
    linarith
  linarith [Real.exp_pos (β * t)]

/-- **Selection's two-wall duality.**
    Simultaneously:
      1. Increasing purifying constraint (`s₁ < s₂`) strictly *raises* the DNA tape's
         deep-time power-law reading exponent (staying strictly below `1/2`).
      2. For any tape exceeding the crossover length `L > L_cross`, the sequence tape
         is clock-limited (never room-limited).
      3. In any polynomial viable trait space (`C (1 + c t)^m`), exponential descent
         eventually crowds the trait room, forcing homoplasy. -/
theorem selection_two_wall_duality
    {Ne s₁ s₂ q β τ z₀ L C c : ℝ} (m : ℕ)
    (hNe : 0 < Ne) (hs1 : 0 < s₁) (hslt : s₁ < s₂)
    (hq : 1 < q) (hβ : 0 < β) (hτ : 0 < τ) (hz : 0 < z₀)
    (hL_cross : crossoverLength q β τ z₀ < L)
    (hC : 0 < C) (hc : 0 < c) :
    (selUnweightedExp Ne s₂ < selWeightedExp Ne s₂) ∧
    (selWeightedExp Ne s₁ < selWeightedExp Ne s₂) ∧
    (selWeightedExp Ne s₂ < 1 / 2) ∧
    (clockCeilingDepth τ z₀ L < roomWallDepth q β L) ∧
    (∀ᶠ t : ℝ in atTop, C * (1 + c * t) ^ m < Real.exp (β * t)) := by
  have hs2 : 0 < s₂ := lt_trans hs1 hslt
  have hLpos : 0 < L := lt_of_le_of_lt (sq_nonneg _) hL_cross
  exact ⟨selUnweightedExp_lt_selWeightedExp hNe hs2,
         selWeightedExp_strictMono_sbar hNe hs1 hslt,
         selWeightedExp_lt_half hNe hs2,
         (two_wall_clock_limited_iff hq hβ hτ hz hLpos).mpr hL_cross,
         polynomial_trait_room_eventually_crowds m hβ hC hc⟩

/-! ### 3. Master Closed-Loop Active Geometry Package -/

/-- **Master Theorem of Closed-Loop Active Geometry (DNA benchmark, `q = 4`).**
    For a four-letter genome (`γ₄ = 3/4`) with a sharp cellular reader (`0 < d₀ < 3/16`)
    in the bistable speciation regime (`h_min < 2μ/r₀ < h_max`), population-scaled
    purifying selection (`N_e > 0, s̄ > 0`), and any `L`-site independent rate vector:
      1. The DNA reader tolerance ceiling is exact: `γ₄ / 4 = 3 / 16`.
      2. Exactly three speciation equilibria exist (`0 < d₋ < d_lo < d₊ < d_hi < d_tree < 3/4`)
         separating the attracting cohesive star from the attracting frozen tree.
      3. Kimura-filtered purifying selection yields the strict exponent hierarchy
         `0 < N_e s̄ / (1 + 2 N_e s̄) < 2 N_e s̄ / (1 + 4 N_e s̄) < 1/2`.
      4. No `L`-site independent rate vector can beat the universal fixed-`τ` ceiling
         `t ≤ (τ / (2 e z₀)) · √L`. -/
theorem active_geometry_closed_loop_summary
    {μ r₀ d₀ Ne sbar t τ z₀ : ℝ} {L : ℕ} (rates : Fin L → ℝ)
    (hμ : 0 < μ) (hr₀ : 0 < r₀) (hd₀ : 0 < d₀) (hsharp : d₀ < alphabetContrast 4 / 4)
    (hlow : hMin (alphabetContrast 4) d₀ < 2 * μ / r₀)
    (hhigh : 2 * μ / r₀ < hMax (alphabetContrast 4) d₀)
    (hNe : 0 < Ne) (hsbar : 0 < sbar)
    (hrates : ∀ i, 0 ≤ rates i) (ht : 0 < t) (hτ : 0 ≤ τ) (hz : 0 < z₀)
    (hdet : z₀ ^ 2 ≤ totalFisher rates t τ) :
    (alphabetContrast 4 / 4 = 3 / 16) ∧
    (∃ dStar dSep dTree : ℝ,
      0 < dStar ∧ dStar < critLow (alphabetContrast 4) d₀ ∧
      critLow (alphabetContrast 4) d₀ < dSep ∧ dSep < critHigh (alphabetContrast 4) d₀ ∧
      critHigh (alphabetContrast 4) d₀ < dTree ∧ dTree < alphabetContrast 4 ∧
      divDrift μ r₀ (alphabetContrast 4) d₀ dStar = 0 ∧
      divDrift μ r₀ (alphabetContrast 4) d₀ dSep = 0 ∧
      divDrift μ r₀ (alphabetContrast 4) d₀ dTree = 0) ∧
    (0 < selUnweightedExp Ne sbar ∧
      selUnweightedExp Ne sbar < selWeightedExp Ne sbar ∧
      selWeightedExp Ne sbar < 1 / 2) ∧
    (t ≤ clockCeilingDepth τ z₀ (L : ℝ)) := by
  have hγ : 0 < alphabetContrast 4 := alphabetContrast_pos (by norm_num)
  obtain ⟨dS, dP, dT, h1, h2, h3, h4, h5, h6, e1, e2, e3, _, _, _, _⟩ :=
    bistable_three_equilibria hμ hr₀ hγ hd₀ hsharp hlow hhigh
  exact ⟨dna_critical_tolerance,
         ⟨dS, dP, dT, h1, h2, h3, h4, h5, h6, e1, e2, e3⟩,
         ⟨selUnweightedExp_pos hNe hsbar,
          selUnweightedExp_lt_selWeightedExp hNe hsbar,
          selWeightedExp_lt_half hNe hsbar⟩,
         universal_sqrt_depth_ceiling rates hrates ht hτ hz hdet⟩

/-- **Universal Active-Memory & Hysteretic-Speciation Synthesis:**
    combines continuous-time hysteretic basin trapping (Loop I), the exact
    evolution–thermodynamics exponent identity `2 N_e s̄ ↔ ΔĒ / (k_B T)` (Loop II),
    the exact finite-`τ` universal `√L` ceiling, and proportional-branch scale-free
    reading across an exponential depth span (Loop III). -/
theorem universal_active_memory_synthesis
    {μ r₀ γ d₀ dSep dTree Ne sbar kBT dEbar t τ z₀ ρmax q θ : ℝ}
    {L B M : ℕ} {d : ℝ → ℝ} (rates : Fin L → ℝ)
    -- Loop I: bistable basin signs and a trajectory past the Freeze Separatrix
    (hord : dSep < dTree)
    (hpos : ∀ x ∈ Set.Ioo dSep dTree, 0 < divDrift μ r₀ γ d₀ x)
    (hode : ∀ u ≥ 0, HasDerivAt d (divDrift μ r₀ γ d₀ (d u)) u)
    (h0 : dSep < d 0)
    -- Loop II: evolution–thermodynamics dictionary
    (hNe : 0 < Ne) (hsbar : 0 < sbar) (hk : 0 < kBT) (hdE : 0 < dEbar)
    (hdict : 2 * Ne * sbar = dEbar / kBT)
    -- Loop III: finite-`τ` recorder + geometric array
    (hrates : ∀ i, 0 ≤ rates i) (ht : 0 < t) (hτ : 0 ≤ τ) (hz : 0 < z₀)
    (hdet : z₀ ^ 2 ≤ totalExactContrast rates t τ)
    (hB : 0 < B) (hM : 1 ≤ M) (hρ : 0 < ρmax) (hq : 1 < q)
    (ht_lo : 1 / (2 * ρmax) ≤ t) (ht_hi : t ≤ q ^ (M - 1) / (2 * ρmax)) :
    (∀ u ≥ 0, dSep < d u) ∧
    (selWeightedExp Ne sbar = arrheniusWeightedExp kBT dEbar) ∧
    (t ≤ clockCeilingDepth τ z₀ (L : ℝ)) ∧
    ((B : ℝ) * (θ ^ 2 / (4 * q ^ 2 * Real.exp 1 ^ 2)) ≤
      totalFisher (blockGeometricRates B M ρmax q) t (θ * t)) :=
  ⟨tree_basin_forward_invariant hord hpos hode h0,
   evolution_thermodynamics_exponent_identity hNe hsbar hk hdE hdict,
   universal_sqrt_depth_ceiling_exact rates hrates ht hτ hz hdet,
   proportional_branch_geometric_constant_fisher hB hM hρ hq ht_lo ht_hi⟩

end ActiveGeometry.ClosedLoop
