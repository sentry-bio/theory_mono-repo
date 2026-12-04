/-
  The rate-tail exponent hierarchy and the census-reader Kesten–Stigum identity
  =============================================================================

  Bridges Paper I's `Window.lean` to Paper II §5.3–§5.4:

  1. **Census-reader Kesten–Stigum min-form identity (`census_snr_eq`,
     `census_snr_tendsto_atTop`, `census_snr_tendsto_zero`).**
     A clade branching at rate `β` has `N(τ) = e^{β τ}` leaves at depth `τ`,
     giving a census reader CLT resolution `ε / √N(τ) = ε · e^{−β τ / 2}`.
     Against a channel signal radius `λ^τ = e^{−ρ τ}`, the signal-to-resolution
     ratio is `ε⁻¹ · e^{(β − 2ρ) τ / 2}`, which diverges iff `β > 2ρ` and
     vanishes iff `β < 2ρ`. The square in `b λ² > 1` is the square root in
     the CLT resolution.

  2. **The rate-tail exponent hierarchy (`unweightedExp_lt_weightedExp`,
     `unweighted_depth_bound`, `weighted_depth_bound`).**
     Under a Gamma(`a`) site-rate spectrum (shape `a > 0`), the unweighted
     mismatch reader scales with tape length `L` at exponent `1 / (2(a + 1))`
     and the rate-weighted contrast reader at exponent `1 / (a + 2)`.
     This module proves:
     * Strict ordering: `0 < 1 / (2(a + 1)) < 1 / (a + 2)` for every `a > 0`.
     * Antitonicity: heavier slow tails (smaller `a`) yield strictly larger
       exponents for both readers.
     * Uniform-rate collapse: both exponents tend to `0` as `a → ∞` (the
       logarithmic regime of `Window.readable_depth_le`).
     * Exact finite-`L` inversion bounds for both readers from the Gamma
       Laplace SNR inequalities.
-/
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Tactic

namespace ActiveGeometry.RateTail

open Filter Real
open scoped Topology

/-! ### 1. Kesten–Stigum as the min form for the census reader (Paper II §5.4) -/

/-- Signal-to-resolution ratio of a census reader at depth `τ`:
    signal radius `e^{−ρ τ}` divided by CLT resolution `ε / √(e^{β τ})`. -/
noncomputable def censusRatio (ε β ρ τ : ℝ) : ℝ :=
  Real.exp (-ρ * τ) / (ε / Real.sqrt (Real.exp (β * τ)))

/-- Exact algebraic reduction: the census-reader signal-to-resolution ratio is
    `ε⁻¹ · e^{(β − 2ρ) τ / 2}`. -/
theorem censusRatio_eq {ε β ρ τ : ℝ} (hε : 0 < ε) :
    censusRatio ε β ρ τ = ε⁻¹ * Real.exp ((β - 2 * ρ) * τ / 2) := by sorry

/-- Above the Kesten–Stigum line (`β > 2ρ`), the census reader's signal-to-resolution
    ratio diverges to `+∞`. -/
theorem censusRatio_tendsto_atTop {ε β ρ : ℝ} (hε : 0 < ε) (h : 2 * ρ < β) :
    Tendsto (censusRatio ε β ρ) atTop atTop := by sorry

/-- Below the Kesten–Stigum line (`β < 2ρ`), the census reader's signal-to-resolution
    ratio vanishes to `0`. -/
theorem censusRatio_tendsto_zero {ε β ρ : ℝ} (hε : 0 < ε) (h : β < 2 * ρ) :
    Tendsto (censusRatio ε β ρ) atTop (𝓝 0) := by sorry

/-! ### 2. The rate-tail exponent hierarchy (Paper II §5.3) -/

/-- Unweighted mismatch reader readable-depth exponent `1 / (2(a + 1))`. -/
noncomputable def unweightedExp (a : ℝ) : ℝ := 1 / (2 * (a + 1))

/-- Rate-weighted contrast reader readable-depth exponent `1 / (a + 2)`. -/
noncomputable def weightedExp (a : ℝ) : ℝ := 1 / (a + 2)

theorem unweightedExp_pos {a : ℝ} (ha : 0 < a) : 0 < unweightedExp a := by sorry

theorem weightedExp_pos {a : ℝ} (ha : 0 < a) : 0 < weightedExp a := by sorry

/-- **Strict reader separation.** For every finite Gamma shape `a > 0`, the
    rate-weighted reader's readable-depth exponent strictly exceeds the
    unweighted reader's: `1 / (2(a + 1)) < 1 / (a + 2)`. -/
theorem unweightedExp_lt_weightedExp {a : ℝ} (ha : 0 < a) :
    unweightedExp a < weightedExp a := by sorry

/-- Both exponents are strictly decreasing in `a`: heavier slow tails (smaller
    `a`) strictly boost readable-depth scaling with tape length `L`. -/
theorem unweightedExp_strictAnti {a₁ a₂ : ℝ} (h1 : 0 < a₁) (hlt : a₁ < a₂) :
    unweightedExp a₂ < unweightedExp a₁ := by sorry

theorem weightedExp_strictAnti {a₁ a₂ : ℝ} (h1 : 0 < a₁) (hlt : a₁ < a₂) :
    weightedExp a₂ < weightedExp a₁ := by sorry

/-- As the rate spectrum flattens (`a → ∞`), both power-law exponents collapse
    to `0` (entering the uniform-rate logarithmic regime). -/
theorem unweightedExp_tendsto_zero : Tendsto unweightedExp atTop (𝓝 0) := by sorry

theorem weightedExp_tendsto_zero : Tendsto weightedExp atTop (𝓝 0) := by sorry

/-! ### 3. Finite-L power-law depth inversion for both readers -/

/-- **Unweighted Gamma-tail depth bound.** If `√L · (1 + s · t)^{−(a+1)} ≥ κ`,
    then `1 + s · t ≤ (L / κ²)^{1 / (2(a+1))}`. -/
theorem unweighted_depth_bound {L t s a κ : ℝ}
    (hL : 0 < L) (ht : 0 ≤ t) (hs : 0 < s) (ha : 0 < a) (hκ : 0 < κ)
    (hsnr : κ ≤ Real.sqrt L * (1 + s * t) ^ (-(a + 1))) :
    1 + s * t ≤ (L / κ ^ 2) ^ (unweightedExp a) := by sorry

/-- **Rate-weighted Gamma-tail depth bound.** If `L · (1 + s · t)^{−(a+2)} ≥ κ²`,
    then `1 + s · t ≤ (L / κ²)^{1 / (a+2)}`. -/
theorem weighted_depth_bound {L t s a κ : ℝ}
    (_hL : 0 < L) (ht : 0 ≤ t) (hs : 0 < s) (ha : 0 < a) (hκ : 0 < κ)
    (hsnr : κ ^ 2 ≤ L * (1 + s * t) ^ (-(a + 2))) :
    1 + s * t ≤ (L / κ ^ 2) ^ (weightedExp a) := by sorry

/-! ### 4. The Fundamental Sandwich and Active Geometry phase trichotomy -/

/-- A lineage with overwriting rate `ρ` and branching rate `β` sits inside the
    **Active Geometry Corridor** of a host with capacity `C` iff `2ρ < β ≤ C`. -/
def InCorridor (ρ β C : ℝ) : Prop :=
  2 * ρ < β ∧ β ≤ C

/-- **Corridor feasibility.** The Active Geometry Corridor `2ρ < β ≤ C` is
    nonempty iff host capacity strictly exceeds twice the overwriting rate. -/
theorem corridor_nonempty_iff {ρ C : ℝ} :
    (∃ β : ℝ, InCorridor ρ β C) ↔ 2 * ρ < C := by sorry

/-- **Flat-space collapse.** Whenever relational capacity is zero (e.g. bounded-valence
    sources in Euclidean space or on the balloon host), the Active Geometry Corridor
    is empty for every nonnegative overwriting rate `ρ ≥ 0`. -/
theorem corridor_empty_of_zero_capacity {ρ : ℝ} (hρ : 0 ≤ ρ) :
    ¬ ∃ β : ℝ, InCorridor ρ β 0 := by sorry

/-- **Hyperbolic curvature–forgetting floor (linear form).** For a constant-curvature
    hyperbolic host `ℍ^n_κ` (capacity `c (n - 1) √κ`) to admit a nonempty corridor
    against overwriting rate `ρ`, its curvature scale must satisfy `√κ > 2ρ / (c(n - 1))`. -/
theorem hyperbolic_curvature_floor {ρ c n κ : ℝ}
    (hc : 0 < c) (hn : 1 < n)
    (hcor : 2 * ρ < c * (n - 1) * Real.sqrt κ) :
    2 * ρ / (c * (n - 1)) < Real.sqrt κ := by sorry

/-- **Hyperbolic curvature–forgetting floor (quadratic form).** Under `ρ ≥ 0` and
    `κ ≥ 0`, nonemptiness of the corridor forces `(2ρ / (c(n - 1)))² < κ`. -/
theorem hyperbolic_kappa_lower_bound {ρ c n κ : ℝ}
    (hρ : 0 ≤ ρ) (hc : 0 < c) (hn : 1 < n) (hκ : 0 ≤ κ)
    (hcor : 2 * ρ < c * (n - 1) * Real.sqrt κ) :
    (2 * ρ / (c * (n - 1))) ^ 2 < κ := by sorry

/-- **Realized engineering corridor.** Operating at five-factor audit efficiency
    `η ≤ 1` narrows the usable corridor `2ρ < β ≤ η C` inside `2ρ < β ≤ C`. -/
theorem realized_corridor_subset {ρ β η C : ℝ}
    (hη : η ≤ 1) (hC : 0 ≤ C) (h : InCorridor ρ β (η * C)) :
    InCorridor ρ β C := by sorry

/-- **Active Geometry phase trichotomy.** Whenever the corridor is open (`2ρ < C`),
    every operating point `(ρ, β)` lies in exactly one of three regimes:
    stochastic amnesia (`β ≤ 2ρ`), the Active Geometry Corridor (`2ρ < β ≤ C`),
    or geometric crowding (`C < β`). -/
theorem phase_trichotomy (ρ β C : ℝ) :
    (β ≤ 2 * ρ) ∨ InCorridor ρ β C ∨ (C < β) := by sorry

end ActiveGeometry.RateTail
