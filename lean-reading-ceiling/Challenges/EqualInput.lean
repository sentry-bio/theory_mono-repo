/-
  EqualInput.lean   (sixth file; imports ReadingCeiling and RoomReadingBranching)

  The harmonic-mean ceiling for the equal-input model: any finite alphabet, any letter
  frequencies `π`. A branch copies its letter with probability `θ`, else redraws from `π`.
  This contains the symmetric `q`-letter chain and every two-letter chain.

    §1  pattern law = φ · star + (1 - φ) · (pair)(pair); only the second term sees the tree
    §2  information ≤ (1/2) Σ (difference)² / (φ · star)
    §3  pattern by pattern, then summed, against  H = Σ_{i≠j} π_i π_j / (π_i + π_j)
    §4  in rates:  information ≤ (τ/t)² · H ≤ (τ/t)² · (q - 1)/2   for τ ≤ t
    §5  every reader of L sites, each with its own frequencies and its own rate

  Axioms: propext, Classical.choice, Quot.sound.
-/
import ReadingCeiling
import RoomReadingBranching
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Analysis.Complex.Exponential
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.LinearCombination

namespace Challenges.EqualInput

set_option linter.unusedSectionVars false

namespace EqualInput

open BigOperators

variable {α : Type*} [Fintype α] [DecidableEq α]

noncomputable def d (a b : α) : ℝ := if a = b then 1 else 0

theorem d_self (a : α) : d a a = 1 := by
  sorry
theorem d_ne {a b : α} (h : a ≠ b) : d a b = 0 := by
  sorry
theorem sum_d_mul (a : α) (f : α → ℝ) : ∑ x, d a x * f x = f a := by
  sorry
theorem sum_d_mul' (a : α) (f : α → ℝ) : ∑ x, d x a * f x = f a := by
  sorry
/-- Copy with probability `θ`, else redraw from `π`. -/
noncomputable def ch (π : α → ℝ) (θ : ℝ) (x y : α) : ℝ := θ * d x y + (1 - θ) * π y

/-- Law of the leaf pattern on the tree `uv | wz`, summed over both hidden letters. -/
noncomputable def pat (π : α → ℝ) (θ φ : ℝ) (u v w z : α) : ℝ :=
  ∑ x, ∑ y, π x * ch π φ x y * ch π θ x u * ch π θ x v * ch π θ y w * ch π θ y z

/-- Two leaves under one hidden letter. -/
noncomputable def A (π : α → ℝ) (θ : ℝ) (u v : α) : ℝ := ∑ x, π x * (ch π θ x u * ch π θ x v)

/-- Four leaves under one hidden letter: the star. -/
noncomputable def S (π : α → ℝ) (θ : ℝ) (u v w z : α) : ℝ :=
  ∑ x, π x * (ch π θ x u * ch π θ x v * ch π θ x w * ch π θ x z)

/-! ## §1  The pattern law -/

theorem pat_decomp (π : α → ℝ) (θ φ : ℝ) (u v w z : α) :
    pat π θ φ u v w z = φ * S π θ u v w z + (1 - φ) * (A π θ u v * A π θ w z) := by
  sorry
theorem A_eq {π : α → ℝ} (h1 : ∑ x, π x = 1) (θ : ℝ) (u v : α) :
    A π θ u v = θ ^ 2 * (d u v * π u) + (1 - θ ^ 2) * (π u * π v) := by
  sorry
theorem A_comm (π : α → ℝ) (θ : ℝ) (u v : α) : A π θ u v = A π θ v u := by
  sorry
theorem S_swap (π : α → ℝ) (θ : ℝ) (u v w z : α) : S π θ u v w z = S π θ u w v z := by
  sorry
/-- What distinguishes the two trees. -/
noncomputable def Δ (π : α → ℝ) (θ : ℝ) (u v w z : α) : ℝ :=
  A π θ u v * A π θ w z - A π θ u w * A π θ v z

theorem pat_diff (π : α → ℝ) (θ φ : ℝ) (u v w z : α) :
    pat π θ φ u v w z - pat π θ φ u w v z = (1 - φ) * Δ π θ u v w z := by
  sorry
/-! ## Positivity and mass -/

theorem ch_pos {π : α → ℝ} (hπ : ∀ x, 0 < π x) {θ : ℝ} (h0 : 0 ≤ θ) (h1 : θ < 1) (x y : α) :
    0 < ch π θ x y := by
  sorry
theorem ch_mass {π : α → ℝ} (h1 : ∑ x, π x = 1) (θ : ℝ) (x : α) : ∑ y, ch π θ x y = 1 := by
  sorry
theorem S_pos [Nonempty α] {π : α → ℝ} (hπ : ∀ x, 0 < π x) {θ : ℝ} (h0 : 0 ≤ θ) (h1 : θ < 1)
    (u v w z : α) : 0 < S π θ u v w z := by
  sorry
theorem A_nonneg {π : α → ℝ} (hπ : ∀ x, 0 < π x) {θ : ℝ} (h0 : 0 ≤ θ) (h1 : θ < 1) (u v : α) :
    0 ≤ A π θ u v := by
  sorry
theorem pat_ge_star {π : α → ℝ} (hπ : ∀ x, 0 < π x) {θ φ : ℝ} (h0 : 0 ≤ θ) (h1 : θ < 1)
    (hφ1 : φ ≤ 1) (u v w z : α) : φ * S π θ u v w z ≤ pat π θ φ u v w z := by
  sorry
/-! ## §2  Information is at most half a chi-square against the star -/

/-- Divergence between the tree `uv | wz` and the tree `uw | vz`. -/
noncomputable def kl (π : α → ℝ) (θ φ : ℝ) : ℝ :=
  ∑ u, ∑ v, ∑ w, ∑ z, pat π θ φ u v w z * Real.log (pat π θ φ u v w z / pat π θ φ u w v z)

/-- `(p - r) log (p / r) ≤ (p - r)² / m` whenever `m` is below both. -/
theorem log_pair {p r m : ℝ} (hm : 0 < m) (hp : m ≤ p) (hr : m ≤ r) :
    p * Real.log (p / r) + r * Real.log (r / p) ≤ (p - r) ^ 2 / m := by
  sorry
theorem kl_le_chi [Nonempty α] {π : α → ℝ} (hπ : ∀ x, 0 < π x) {θ φ : ℝ} (h0 : 0 ≤ θ)
    (h1 : θ < 1) (hφ0 : 0 < φ) (hφ1 : φ ≤ 1) :
    2 * kl π θ φ ≤ (1 - φ) ^ 2 / φ * ∑ u, ∑ v, ∑ w, ∑ z, Δ π θ u v w z ^ 2 / S π θ u v w z := by
  sorry
/-! ## §3  Pattern by pattern -/

/-- Bound for a two-letter pattern, up to the factor `θ² / (1-θ)²`. -/
noncomputable def T₂ (π : α → ℝ) (g : ℝ) (i j : α) : ℝ :=
  π i * π j * (g + (1 - g) * (π i + π j)) ^ 2 / (π i + π j)

theorem star_ge_one {π : α → ℝ} (hπ : ∀ x, 0 < π x) {θ : ℝ} (h0 : 0 ≤ θ) (h1 : θ < 1)
    {i w z : α} : π i * (θ ^ 2 * (1 - θ) ^ 2 * (π w * π z)) ≤ S π θ i i w z := by
  sorry
theorem star_ge_two {π : α → ℝ} (hπ : ∀ x, 0 < π x) {θ : ℝ} (h0 : 0 ≤ θ) (h1 : θ < 1)
    {i j : α} (hij : i ≠ j) :
    θ ^ 2 * (1 - θ) ^ 2 * (π i * π j * (π i + π j)) ≤ S π θ i i j j := by
  sorry
theorem two_bound {π : α → ℝ} (hπ : ∀ x, 0 < π x) (hm : ∑ x, π x = 1) {θ : ℝ} (h0 : 0 < θ)
    (h1 : θ < 1) {i j : α} (hij : i ≠ j) :
    Δ π θ i i j j ^ 2 / S π θ i i j j ≤ θ ^ 2 / (1 - θ) ^ 2 * T₂ π (θ ^ 2) i j := by
  sorry
theorem three_bound {π : α → ℝ} (hπ : ∀ x, 0 < π x) (hm : ∑ x, π x = 1) {θ : ℝ} (h0 : 0 < θ)
    (h1 : θ < 1) {i w z : α} (hiw : i ≠ w) (hiz : i ≠ z) (hwz : w ≠ z) :
    Δ π θ i i w z ^ 2 / S π θ i i w z
      ≤ θ ^ 2 / (1 - θ) ^ 2 * ((1 - θ ^ 2) ^ 2 * (π i * π w * π z)) := by
  sorry
/-- Symmetries of the per-pattern quantity. -/
noncomputable def Y (π : α → ℝ) (θ : ℝ) (u v w z : α) : ℝ := Δ π θ u v w z ^ 2 / S π θ u v w z

theorem Y_swap (π : α → ℝ) (θ : ℝ) (u v w z : α) : Y π θ u v w z = Y π θ u w v z := by
  sorry
theorem Y_flip (π : α → ℝ) (θ : ℝ) (u v w z : α) : Y π θ u v w z = Y π θ w z u v := by
  sorry
/-- The indicator that three letters are distinct. -/
noncomputable def n₃ (a b c : α) : ℝ := (1 - d a b) * (1 - d a c) * (1 - d b c)

noncomputable def three (π : α → ℝ) (a b c : α) : ℝ := n₃ a b c * (π a * π b * π c)

/-- Everything a pattern can contribute, written with indicators. -/
noncomputable def N (π : α → ℝ) (g : ℝ) (u v w z : α) : ℝ :=
  d u v * d w z * ((1 - d u w) * T₂ π g u w) + d u w * d v z * ((1 - d u v) * T₂ π g u v)
    + (1 - g) ^ 2 * (d u v * three π u w z + d w z * three π w u v
        + d u w * three π u v z + d v z * three π v u w)

theorem Y_le {π : α → ℝ} (hπ : ∀ x, 0 < π x) (hm : ∑ x, π x = 1) {θ : ℝ} (h0 : 0 < θ)
    (h1 : θ < 1) (u v w z : α) :
    Y π θ u v w z ≤ θ ^ 2 / (1 - θ) ^ 2 * N π (θ ^ 2) u v w z := by
  sorry
/-! ## The sum over patterns -/

/-- The harmonic-mean sum over ordered pairs; as unordered pairs, `Σ 2 π_i π_j / (π_i + π_j)`. -/
noncomputable def H (π : α → ℝ) : ℝ := ∑ i, ∑ j, (1 - d i j) * (π i * π j / (π i + π j))

theorem sum_two (F : α → α → ℝ) : ∑ u, ∑ v, ∑ w, ∑ z, d u v * d w z * F u w = ∑ u, ∑ w, F u w := by
  sorry
theorem sum_two' (F : α → α → ℝ) : ∑ u, ∑ v, ∑ w, ∑ z, d u w * d v z * F u v = ∑ u, ∑ v, F u v := by
  sorry
theorem sum_th₁ (G : α → α → α → ℝ) :
    ∑ u, ∑ v, ∑ w, ∑ z, d u v * G u w z = ∑ a, ∑ b, ∑ c, G a b c := by
  sorry
theorem sum_th₂ (G : α → α → α → ℝ) :
    ∑ u, ∑ v, ∑ w, ∑ z, d w z * G w u v = ∑ a, ∑ b, ∑ c, G a b c := by
  sorry
theorem sum_th₃ (G : α → α → α → ℝ) :
    ∑ u, ∑ v, ∑ w, ∑ z, d u w * G u v z = ∑ a, ∑ b, ∑ c, G a b c := by
  sorry
theorem sum_th₄ (G : α → α → α → ℝ) :
    ∑ u, ∑ v, ∑ w, ∑ z, d v z * G v u w = ∑ a, ∑ b, ∑ c, G a b c := by
  sorry
theorem sum_three {π : α → ℝ} (hm : ∑ x, π x = 1) :
    ∑ a, ∑ b, ∑ c, three π a b c
      = ∑ a, ∑ b, (1 - d a b) * (π a * π b * (1 - (π a + π b))) := by
  sorry
/-- The whole pattern sum, reduced to pairs of letters. -/
theorem sum_N {π : α → ℝ} (hm : ∑ x, π x = 1) (g : ℝ) :
    ∑ u, ∑ v, ∑ w, ∑ z, N π g u v w z
      = 2 * ∑ i, ∑ j, (1 - d i j) * (T₂ π g i j
          + 2 * (1 - g) ^ 2 * (π i * π j * (1 - (π i + π j)))) := by
  sorry
theorem pair_le_one {π : α → ℝ} (hπ : ∀ x, 0 < π x) (hm : ∑ x, π x = 1) {i j : α} (h : i ≠ j) :
    π i + π j ≤ 1 := by
  sorry
/-- **The one line of algebra.** With `σ = π_i + π_j ≤ 1`, the slack is
`(1 - g)(1 - σ)(1 + g - (1 - g) σ) ≥ 0`. -/
theorem one_line {g σ : ℝ} (hg0 : 0 ≤ g) (hg1 : g ≤ 1) (hσ0 : 0 ≤ σ) (hσ1 : σ ≤ 1) :
    (g + (1 - g) * σ) ^ 2 + 2 * (1 - g) ^ 2 * (σ * (1 - σ)) ≤ 1 := by
  sorry
theorem sum_N_le {π : α → ℝ} (hπ : ∀ x, 0 < π x) (hm : ∑ x, π x = 1) {g : ℝ} (hg0 : 0 ≤ g)
    (hg1 : g ≤ 1) : ∑ u, ∑ v, ∑ w, ∑ z, N π g u v w z ≤ 2 * H π := by
  sorry
/-- **The ceiling before rates**, for every branch length. -/
theorem kl_le [Nonempty α] {π : α → ℝ} (hπ : ∀ x, 0 < π x) (hm : ∑ x, π x = 1) {θ φ : ℝ}
    (h0 : 0 < θ) (h1 : θ < 1) (hφ0 : 0 < φ) (hφ1 : φ ≤ 1) :
    kl π θ φ ≤ (1 - φ) ^ 2 / φ * (θ ^ 2 / (1 - θ) ^ 2) * H π := by
  sorry
/-! ## §4  In rates -/

theorem H_nonneg {π : α → ℝ} (hπ : ∀ x, 0 < π x) : 0 ≤ H π := by
  sorry
/-- Unequal letter frequencies only lower the ceiling. -/
theorem H_le {π : α → ℝ} (hπ : ∀ x, 0 < π x) (hm : ∑ x, π x = 1) :
    H π ≤ ((Fintype.card α : ℝ) - 1) / 2 := by
  sorry
/-- `y e^(-y/2) ≤ 1 - e^(-y)`. -/
theorem half_bound {y : ℝ} (hy : 0 ≤ y) : y * Real.exp (-(y / 2)) ≤ 1 - Real.exp (-y) := by
  sorry
theorem coef_le {ρ t τ : ℝ} (hρ : 0 < ρ) (ht : 0 < t) (hτ : 0 ≤ τ) (hτt : τ ≤ t) :
    (1 - Real.exp (-(ρ * τ))) ^ 2 / Real.exp (-(ρ * τ))
      * (Real.exp (-(ρ * t)) ^ 2 / (1 - Real.exp (-(ρ * t))) ^ 2) ≤ (τ / t) ^ 2 := by
  sorry
/-- **The harmonic-mean ceiling, equal-input model.** Any finite alphabet, any letter
frequencies, any rate: one site carries at most `(τ/t)² · Σ_{i<j} 2 π_i π_j / (π_i + π_j)`
about a branch `τ ≤ t`. -/
theorem harmonic_ceiling [Nonempty α] {π : α → ℝ} (hπ : ∀ x, 0 < π x) (hm : ∑ x, π x = 1)
    {ρ t τ : ℝ} (hρ : 0 < ρ) (ht : 0 < t) (hτ : 0 ≤ τ) (hτt : τ ≤ t) :
    kl π (Real.exp (-(ρ * t))) (Real.exp (-(ρ * τ))) ≤ (τ / t) ^ 2 * H π := by
  sorry
theorem alphabet_ceiling [Nonempty α] {π : α → ℝ} (hπ : ∀ x, 0 < π x) (hm : ∑ x, π x = 1)
    {ρ t τ : ℝ} (hρ : 0 < ρ) (ht : 0 < t) (hτ : 0 ≤ τ) (hτt : τ ≤ t) :
    kl π (Real.exp (-(ρ * t))) (Real.exp (-(ρ * τ)))
      ≤ ((Fintype.card α : ℝ) - 1) / 2 * (τ / t) ^ 2 := by
  sorry
/-! ## §5  Every reader of a whole alignment -/

theorem peel {π : α → ℝ} (hm : ∑ x, π x = 1) (θ : ℝ) (f : α → ℝ) :
    ∑ z, ∑ x, f x * ch π θ x z = ∑ x, f x := by
  sorry
theorem S_mass {π : α → ℝ} (hm : ∑ x, π x = 1) (θ : ℝ) :
    ∑ u, ∑ v, ∑ w, ∑ z, S π θ u v w z = 1 := by
  sorry
theorem A_mass {π : α → ℝ} (hm : ∑ x, π x = 1) (θ : ℝ) : ∑ u, ∑ v, A π θ u v = 1 := by
  sorry
theorem pat_mass {π : α → ℝ} (hm : ∑ x, π x = 1) (θ φ : ℝ) :
    ∑ u, ∑ v, ∑ w, ∑ z, pat π θ φ u v w z = 1 := by
  sorry
theorem pat_pos [Nonempty α] {π : α → ℝ} (hπ : ∀ x, 0 < π x) {θ φ : ℝ} (h0 : 0 ≤ θ) (h1 : θ < 1)
    (hφ0 : 0 < φ) (hφ1 : φ ≤ 1) (u v w z : α) : 0 < pat π θ φ u v w z := by
  sorry
noncomputable def siteP (π : α → ℝ) (θ φ : ℝ) (x : α × α × α × α) : ℝ :=
  pat π θ φ x.1 x.2.1 x.2.2.1 x.2.2.2
noncomputable def siteQ (π : α → ℝ) (θ φ : ℝ) (x : α × α × α × α) : ℝ :=
  pat π θ φ x.1 x.2.2.1 x.2.1 x.2.2.2

/-- **Every reader, any alphabet.** `L` independent sites, each with its own letter
frequencies and its own rate. Whatever a reader does with the whole alignment, its two error
probabilities add up to at least `(1 - L (q-1) (τ/t)² / 4)² / 2`. -/
theorem every_reader_any_alphabet [Nonempty α] {L : ℕ} (π : Fin L → α → ℝ) (ρ : Fin L → ℝ)
    (hπ : ∀ i x, 0 < π i x) (hm : ∀ i, ∑ x, π i x = 1) (hρ : ∀ i, 0 < ρ i) {t τ : ℝ}
    (ht : 0 < t) (hτ : 0 ≤ τ) (hτt : τ ≤ t)
    (hL : L * (((Fintype.card α : ℝ) - 1) / 2 * (τ / t) ^ 2) ≤ 2)
    (B : Finset (Fin L → α × α × α × α)) :
    (1 - L * (((Fintype.card α : ℝ) - 1) / 2 * (τ / t) ^ 2) / 2) ^ 2 / 2
      ≤ ∑ ω ∈ Bᶜ, ∏ i, siteP (π i) (Real.exp (-(ρ i * t))) (Real.exp (-(ρ i * τ))) (ω i)
        + ∑ ω ∈ B, ∏ i, siteQ (π i) (Real.exp (-(ρ i * t))) (Real.exp (-(ρ i * τ))) (ω i) := by
  sorry
end EqualInput

end Challenges.EqualInput
