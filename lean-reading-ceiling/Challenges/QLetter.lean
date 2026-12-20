/-
  QLetter.lean   (third file; imports ReadingCeiling)

  The symmetric `q`-letter site, derived from the Markov chain on the quartet.

  Part A  the pattern law in closed form:
            pattern = (φ / q) · M + ((1 - φ) / q²) · A(u,v) · A(w,z)
          where `A` and `M` are sums over one hidden letter. The two trees differ only
          in the second term.
  Part B  the divergence, summed over all `q⁴` patterns, equals the closed form
          `ReadingCeiling.qInfo`, so the ceiling `(q - 1)/2 · (τ/t)²` holds for the chain.

  Axioms: propext, Classical.choice, Quot.sound.
-/
import ReadingCeiling
import Mathlib.Analysis.SpecialFunctions.Log.Basic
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

namespace Challenges.QLetter

namespace QLetter

open BigOperators

variable {q : ℕ}

/-! ## Sums of piecewise-constant functions over the alphabet -/

theorem sum_pw1 (p : Fin q) (a c : ℝ) :
    ∑ z : Fin q, (if p = z then a else c) = a + ((q : ℝ) - 1) * c := by
  sorry
theorem sum_pw2 {p r : Fin q} (h : p ≠ r) (a b c : ℝ) :
    ∑ z : Fin q, (if p = z then a else if r = z then b else c)
      = a + b + ((q : ℝ) - 2) * c := by
  sorry
theorem sum_pw3 {p r s : Fin q} (hpr : p ≠ r) (hps : p ≠ s) (hrs : r ≠ s) (a b d c : ℝ) :
    ∑ z : Fin q, (if p = z then a else if r = z then b else if s = z then d else c)
      = a + b + d + ((q : ℝ) - 3) * c := by
  sorry
/-! ## Part A: the pattern law -/

/-- The symmetric `q`-letter channel: copy with probability `θ`, else draw a fresh
uniform letter. -/
noncomputable def chq (q : ℕ) (θ : ℝ) (x y : Fin q) : ℝ :=
  θ * (if x = y then 1 else 0) + (1 - θ) / q

/-- Probability of the leaf pattern `(u, v, w, z)` on the tree `uv | wz`. -/
noncomputable def patq (q : ℕ) (θ φ : ℝ) (u v w z : Fin q) : ℝ :=
  ∑ x : Fin q, ∑ y : Fin q,
    (1 / (q : ℝ)) * chq q φ x y * chq q θ x u * chq q θ x v * chq q θ y w * chq q θ y z

/-- Two leaves below one hidden letter. -/
noncomputable def Aq (q : ℕ) (θ : ℝ) (u v : Fin q) : ℝ :=
  ∑ x : Fin q, chq q θ x u * chq q θ x v

/-- Four leaves below one hidden letter. -/
noncomputable def Mq (q : ℕ) (θ : ℝ) (u v w z : Fin q) : ℝ :=
  ∑ x : Fin q, chq q θ x u * chq q θ x v * chq q θ x w * chq q θ x z

/-- **The pattern law splits in two.** Either the internal branch copied (the four leaves
hang from one letter), or it resampled (the two pairs are independent). -/
theorem patq_decomp (θ φ : ℝ) (u v w z : Fin q) :
    patq q θ φ u v w z
      = (φ / q) * Mq q θ u v w z + ((1 - φ) / (q : ℝ) ^ 2) * (Aq q θ u v * Aq q θ w z) := by
  sorry
theorem Aq_eq (hq : 0 < q) (θ : ℝ) (u v : Fin q) :
    Aq q θ u v = θ ^ 2 * (if u = v then 1 else 0) + (1 - θ ^ 2) / q := by
  sorry
theorem Mq_swap (θ : ℝ) (u v w z : Fin q) : Mq q θ u v w z = Mq q θ u w v z := by
  sorry
theorem Mq_rot (θ : ℝ) (u v w : Fin q) : Mq q θ u v w w = Mq q θ w w u v := by
  sorry
theorem Mq_rot' (θ : ℝ) (u v w : Fin q) : Mq q θ u w v w = Mq q θ w w u v := by
  sorry
theorem Mq_two (θ : ℝ) {a b : Fin q} (h : a ≠ b) :
    Mq q θ a a b b
      = 2 * ((θ + (1 - θ) / q) ^ 2 * ((1 - θ) / q) ^ 2) + ((q : ℝ) - 2) * ((1 - θ) / q) ^ 4 := by
  sorry
theorem Mq_three (θ : ℝ) {a b c : Fin q} (hab : a ≠ b) (hac : a ≠ c) (hbc : b ≠ c) :
    Mq q θ a a b c
      = (θ + (1 - θ) / q) ^ 2 * ((1 - θ) / q) ^ 2 + 2 * ((θ + (1 - θ) / q) * ((1 - θ) / q) ^ 3)
        + ((q : ℝ) - 3) * ((1 - θ) / q) ^ 4 := by
  sorry
/-- **The two trees differ only where the internal branch resampled.** -/
theorem patq_diff (θ φ : ℝ) (u v w z : Fin q) :
    patq q θ φ u v w z - patq q θ φ u w v z
      = ((1 - φ) / (q : ℝ) ^ 2) * (Aq q θ u v * Aq q θ w z - Aq q θ u w * Aq q θ v z) := by
  sorry
/-! ## Part B: the divergence, summed over all patterns -/

theorem Aq_comm (θ : ℝ) (u v : Fin q) : Aq q θ u v = Aq q θ v u := by
  sorry
noncomputable def M2val (q : ℕ) (θ : ℝ) : ℝ :=
  2 * ((θ + (1 - θ) / q) ^ 2 * ((1 - θ) / q) ^ 2) + ((q : ℝ) - 2) * ((1 - θ) / q) ^ 4

noncomputable def M3val (q : ℕ) (θ : ℝ) : ℝ :=
  (θ + (1 - θ) / q) ^ 2 * ((1 - θ) / q) ^ 2 + 2 * ((θ + (1 - θ) / q) * ((1 - θ) / q) ^ 3)
    + ((q : ℝ) - 3) * ((1 - θ) / q) ^ 4

/-- A two-letter pattern that sides with the tree (`u = v ≠ w = z`). -/
noncomputable def αs (q : ℕ) (θ φ : ℝ) : ℝ :=
  (φ / q) * M2val q θ
    + ((1 - φ) / (q : ℝ) ^ 2) * ((θ ^ 2 + (1 - θ ^ 2) / q) * (θ ^ 2 + (1 - θ ^ 2) / q))

/-- The same pattern read on the rival tree. -/
noncomputable def αc (q : ℕ) (θ φ : ℝ) : ℝ :=
  (φ / q) * M2val q θ + ((1 - φ) / (q : ℝ) ^ 2) * (((1 - θ ^ 2) / q) * ((1 - θ ^ 2) / q))

/-- A three-letter pattern that sides with the tree (one sister pair equal). -/
noncomputable def βs (q : ℕ) (θ φ : ℝ) : ℝ :=
  (φ / q) * M3val q θ
    + ((1 - φ) / (q : ℝ) ^ 2) * ((θ ^ 2 + (1 - θ ^ 2) / q) * ((1 - θ ^ 2) / q))

/-- The same pattern read on the rival tree. -/
noncomputable def βc (q : ℕ) (θ φ : ℝ) : ℝ :=
  (φ / q) * M3val q θ + ((1 - φ) / (q : ℝ) ^ 2) * (((1 - θ ^ 2) / q) * ((1 - θ ^ 2) / q))

theorem val_ss (hq : 0 < q) (θ φ : ℝ) {u w : Fin q} (h : u ≠ w) :
    patq q θ φ u u w w = αs q θ φ := by
  sorry
theorem val_sc (hq : 0 < q) (θ φ : ℝ) {u w : Fin q} (h : u ≠ w) :
    patq q θ φ u w u w = αc q θ φ := by
  sorry
theorem val_3s (hq : 0 < q) (θ φ : ℝ) {u w z : Fin q} (huw : u ≠ w) (huz : u ≠ z)
    (hwz : w ≠ z) : patq q θ φ u u w z = βs q θ φ := by
  sorry
theorem val_3c (hq : 0 < q) (θ φ : ℝ) {u w z : Fin q} (huw : u ≠ w) (huz : u ≠ z)
    (hwz : w ≠ z) : patq q θ φ u w u z = βc q θ φ := by
  sorry
theorem val_3s' (hq : 0 < q) (θ φ : ℝ) {u v w : Fin q} (huv : u ≠ v) (huw : u ≠ w)
    (hvw : v ≠ w) : patq q θ φ u v w w = βs q θ φ := by
  sorry
theorem val_3c' (hq : 0 < q) (θ φ : ℝ) {u v w : Fin q} (huv : u ≠ v) (huw : u ≠ w)
    (hvw : v ≠ w) : patq q θ φ u w v w = βc q θ φ := by
  sorry
theorem patq_swap_eq (θ φ : ℝ) (u v w z : Fin q)
    (h : Aq q θ u v * Aq q θ w z = Aq q θ u w * Aq q θ v z) :
    patq q θ φ u v w z = patq q θ φ u w v z := by
  sorry
/-- One pattern's contribution to the divergence. -/
noncomputable def X (q : ℕ) (θ φ : ℝ) (u v w z : Fin q) : ℝ :=
  patq q θ φ u v w z * Real.log (patq q θ φ u v w z / patq q θ φ u w v z)

theorem X_same (θ φ : ℝ) (u v z : Fin q) : X q θ φ u v v z = 0 := by
  sorry
theorem X_zero (θ φ : ℝ) (u v w z : Fin q)
    (h : Aq q θ u v * Aq q θ w z = Aq q θ u w * Aq q θ v z) : X q θ φ u v w z = 0 := by
  sorry
noncomputable def X1 (q : ℕ) (θ φ : ℝ) : ℝ := αs q θ φ * Real.log (αs q θ φ / αc q θ φ)
noncomputable def X2 (q : ℕ) (θ φ : ℝ) : ℝ := αc q θ φ * Real.log (αc q θ φ / αs q θ φ)
noncomputable def X3 (q : ℕ) (θ φ : ℝ) : ℝ := βs q θ φ * Real.log (βs q θ φ / βc q θ φ)
noncomputable def X4 (q : ℕ) (θ φ : ℝ) : ℝ := βc q θ φ * Real.log (βc q θ φ / βs q θ φ)

theorem X_pair_first (hq : 0 < q) (θ φ : ℝ) {u w : Fin q} (h : u ≠ w) (z : Fin q) :
    X q θ φ u u w z = if w = z then X1 q θ φ else if u = z then 0 else X3 q θ φ := by
  sorry
theorem X_pair_cross (hq : 0 < q) (θ φ : ℝ) {u v : Fin q} (h : u ≠ v) (z : Fin q) :
    X q θ φ u v u z = if v = z then X2 q θ φ else if u = z then 0 else X4 q θ φ := by
  sorry
theorem X_triple (hq : 0 < q) (θ φ : ℝ) {u v w : Fin q} (huv : u ≠ v) (huw : u ≠ w)
    (hvw : v ≠ w) (z : Fin q) :
    X q θ φ u v w z = if w = z then X3 q θ φ else if v = z then X4 q θ φ else 0 := by
  sorry
theorem sum_z_first (hq : 0 < q) (θ φ : ℝ) (u w : Fin q) :
    ∑ z : Fin q, X q θ φ u u w z
      = if u = w then 0 else X1 q θ φ + ((q : ℝ) - 2) * X3 q θ φ := by
  sorry
theorem sum_wz_first (hq : 0 < q) (θ φ : ℝ) (u : Fin q) :
    ∑ w : Fin q, ∑ z : Fin q, X q θ φ u u w z
      = ((q : ℝ) - 1) * (X1 q θ φ + ((q : ℝ) - 2) * X3 q θ φ) := by
  sorry
theorem sum_z_second (hq : 0 < q) (θ φ : ℝ) {u v : Fin q} (h : u ≠ v) (w : Fin q) :
    ∑ z : Fin q, X q θ φ u v w z
      = if v = w then 0
        else if u = w then X2 q θ φ + ((q : ℝ) - 2) * X4 q θ φ else X3 q θ φ + X4 q θ φ := by
  sorry
theorem sum_wz_second (hq : 0 < q) (θ φ : ℝ) {u v : Fin q} (h : u ≠ v) :
    ∑ w : Fin q, ∑ z : Fin q, X q θ φ u v w z
      = (X2 q θ φ + ((q : ℝ) - 2) * X4 q θ φ) + ((q : ℝ) - 2) * (X3 q θ φ + X4 q θ φ) := by
  sorry
/-- Divergence between the tree `uv | wz` and the tree `uw | vz` for one `q`-letter site:
a sum over all `q⁴` leaf patterns. -/
noncomputable def klq (q : ℕ) (θ φ : ℝ) : ℝ :=
  ∑ u : Fin q, ∑ v : Fin q, ∑ w : Fin q, ∑ z : Fin q, X q θ φ u v w z

/-- **The `q`-letter divergence, summed from the chain.** Only two kinds of pattern
contribute: `q (q - 1)` two-letter pairs and `2 q (q - 1)(q - 2)` three-letter pairs. -/
theorem klq_sum (hq : 0 < q) (θ φ : ℝ) :
    klq q θ φ = (q : ℝ) * ((q : ℝ) - 1) * (X1 q θ φ + X2 q θ φ)
      + 2 * (q : ℝ) * ((q : ℝ) - 1) * ((q : ℝ) - 2) * (X3 q θ φ + X4 q θ φ) := by
  sorry
theorem X12 (q : ℕ) (θ φ : ℝ) :
    X1 q θ φ + X2 q θ φ = (αs q θ φ - αc q θ φ) * Real.log (αs q θ φ / αc q θ φ) := by
  sorry
theorem X34 (q : ℕ) (θ φ : ℝ) :
    X3 q θ φ + X4 q θ φ = (βs q θ φ - βc q θ φ) * Real.log (βs q θ φ / βc q θ φ) := by
  sorry
/-- **Closed form of the `q`-letter divergence, derived from the Markov chain.** -/
theorem klq_closed (hq : 0 < q) (θ φ : ℝ) :
    klq q θ φ
      = (q : ℝ) * ((q : ℝ) - 1) * ((αs q θ φ - αc q θ φ) * Real.log (αs q θ φ / αc q θ φ))
        + 2 * (q : ℝ) * ((q : ℝ) - 1) * ((q : ℝ) - 2)
            * ((βs q θ φ - βc q θ φ) * Real.log (βs q θ φ / βc q θ φ)) := by
  sorry
/-! ## The closed form from the chain is the one already bounded -/

theorem M2val_pos {q : ℕ} (hq : 2 ≤ q) {θ : ℝ} (hθ0 : 0 < θ) (hθ1 : θ < 1) : 0 < M2val q θ := by
  sorry
theorem M3val_pos {q : ℕ} (hq : 3 ≤ q) {θ : ℝ} (hθ0 : 0 < θ) (hθ1 : θ < 1) : 0 < M3val q θ := by
  sorry
theorem αc_pos {q : ℕ} (hq : 2 ≤ q) {θ φ : ℝ} (hθ0 : 0 < θ) (hθ1 : θ < 1) (hφ0 : 0 < φ)
    (hφ1 : φ ≤ 1) : 0 < αc q θ φ := by
  sorry
theorem βc_pos {q : ℕ} (hq : 3 ≤ q) {θ φ : ℝ} (hθ0 : 0 < θ) (hθ1 : θ < 1) (hφ0 : 0 < φ)
    (hφ1 : φ ≤ 1) : 0 < βc q θ φ := by
  sorry
/-- **The divergence summed from the chain equals the closed form bounded in
`ReadingCeiling`.** -/
theorem klq_eq_qInfo {q : ℕ} (hq : 2 ≤ q) {θ φ : ℝ} (hθ0 : 0 < θ) (hθ1 : θ < 1) (hφ0 : 0 < φ)
    (hφ1 : φ ≤ 1) : klq q θ φ = ReadingCeiling.qInfo (q : ℝ) θ φ := by
  sorry
/-- **The `q`-letter reading ceiling, from the Markov chain to the bound.** For every
alphabet size `q ≥ 2` and every rate, one site of the symmetric `q`-letter chain carries at
most `(q - 1) / 2 · (τ / t)²` about an internal branch `τ ≤ t`. -/
theorem q_letter_chain_ceiling {q : ℕ} (hq : 2 ≤ q) {ρ t τ : ℝ} (hρ : 0 < ρ) (ht : 0 < t)
    (hτ : 0 ≤ τ) (hτt : τ ≤ t) :
    klq q (Real.exp (-(ρ * t))) (Real.exp (-(ρ * τ))) ≤ ((q : ℝ) - 1) / 2 * (τ / t) ^ 2 := by
  sorry
end QLetter

end Challenges.QLetter
