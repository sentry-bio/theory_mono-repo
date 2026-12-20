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

namespace QLetter

open BigOperators

variable {q : ℕ}

/-! ## Sums of piecewise-constant functions over the alphabet -/

theorem sum_pw1 (p : Fin q) (a c : ℝ) :
    ∑ z : Fin q, (if p = z then a else c) = a + ((q : ℝ) - 1) * c := by
  have h : ∀ z : Fin q, (if p = z then a else c) = c + (if p = z then a - c else 0) := by
    intro z
    by_cases h1 : p = z
    · simp only [ite_eq_left h1]; ring
    · simp only [ite_eq_right h1]; ring
  rw [Finset.sum_congr rfl (fun z _ => h z), Finset.sum_add_distrib]
  simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul,
    Finset.sum_ite_eq, Finset.mem_univ, ite_true]
  ring

theorem sum_pw2 {p r : Fin q} (h : p ≠ r) (a b c : ℝ) :
    ∑ z : Fin q, (if p = z then a else if r = z then b else c)
      = a + b + ((q : ℝ) - 2) * c := by
  have hpt : ∀ z : Fin q, (if p = z then a else if r = z then b else c)
      = c + (if p = z then a - c else 0) + (if r = z then b - c else 0) := by
    intro z
    by_cases h1 : p = z
    · have h2 : ¬ r = z := fun h2 => h (h1.trans h2.symm)
      simp only [ite_eq_left h1, ite_eq_right h2]; ring
    · by_cases h2 : r = z
      · simp only [ite_eq_right h1, ite_eq_left h2]; ring
      · simp only [ite_eq_right h1, ite_eq_right h2]; ring
  rw [Finset.sum_congr rfl (fun z _ => hpt z), Finset.sum_add_distrib, Finset.sum_add_distrib]
  simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul,
    Finset.sum_ite_eq, Finset.mem_univ, ite_true]
  ring

theorem sum_pw3 {p r s : Fin q} (hpr : p ≠ r) (hps : p ≠ s) (hrs : r ≠ s) (a b d c : ℝ) :
    ∑ z : Fin q, (if p = z then a else if r = z then b else if s = z then d else c)
      = a + b + d + ((q : ℝ) - 3) * c := by
  have hpt : ∀ z : Fin q, (if p = z then a else if r = z then b else if s = z then d else c)
      = c + (if p = z then a - c else 0) + (if r = z then b - c else 0)
          + (if s = z then d - c else 0) := by
    intro z
    by_cases h1 : p = z
    · have h2 : ¬ r = z := fun h2 => hpr (h1.trans h2.symm)
      have h3 : ¬ s = z := fun h3 => hps (h1.trans h3.symm)
      simp only [ite_eq_left h1, ite_eq_right h2, ite_eq_right h3]; ring
    · by_cases h2 : r = z
      · have h3 : ¬ s = z := fun h3 => hrs (h2.trans h3.symm)
        simp only [ite_eq_right h1, ite_eq_left h2, ite_eq_right h3]; ring
      · by_cases h3 : s = z
        · simp only [ite_eq_right h1, ite_eq_right h2, ite_eq_left h3]; ring
        · simp only [ite_eq_right h1, ite_eq_right h2, ite_eq_right h3]; ring
  rw [Finset.sum_congr rfl (fun z _ => hpt z), Finset.sum_add_distrib, Finset.sum_add_distrib,
    Finset.sum_add_distrib]
  simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul,
    Finset.sum_ite_eq, Finset.mem_univ, ite_true]
  ring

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
  unfold patq Mq Aq
  have inner : ∀ x : Fin q,
      ∑ y : Fin q, (1 / (q : ℝ)) * chq q φ x y * chq q θ x u * chq q θ x v
          * chq q θ y w * chq q θ y z
        = (φ / q) * (chq q θ x u * chq q θ x v * chq q θ x w * chq q θ x z)
          + ((1 - φ) / (q : ℝ) ^ 2) * (chq q θ x u * chq q θ x v)
              * ∑ y : Fin q, chq q θ y w * chq q θ y z := by
    intro x
    have hpt : ∀ y : Fin q, (1 / (q : ℝ)) * chq q φ x y * chq q θ x u * chq q θ x v
          * chq q θ y w * chq q θ y z
        = (φ / q) * (chq q θ x u * chq q θ x v)
            * ((if x = y then (1 : ℝ) else 0) * (chq q θ y w * chq q θ y z))
          + ((1 - φ) / (q : ℝ) ^ 2) * (chq q θ x u * chq q θ x v)
              * (chq q θ y w * chq q θ y z) := by
      intro y
      have hφ : chq q φ x y = φ * (if x = y then 1 else 0) + (1 - φ) / q := rfl
      rw [hφ]; ring
    rw [Finset.sum_congr rfl (fun y _ => hpt y), Finset.sum_add_distrib, ← Finset.mul_sum,
      ← Finset.mul_sum]
    have hδ : ∑ y : Fin q, (if x = y then (1 : ℝ) else 0) * (chq q θ y w * chq q θ y z)
        = chq q θ x w * chq q θ x z := by simp
    rw [hδ]; ring
  rw [Finset.sum_congr rfl (fun x _ => inner x), Finset.sum_add_distrib, ← Finset.mul_sum,
    ← Finset.sum_mul, ← Finset.mul_sum]
  ring

theorem Aq_eq (hq : 0 < q) (θ : ℝ) (u v : Fin q) :
    Aq q θ u v = θ ^ 2 * (if u = v then 1 else 0) + (1 - θ ^ 2) / q := by
  unfold Aq
  have hpt : ∀ x : Fin q, chq q θ x u * chq q θ x v
      = θ ^ 2 * ((if x = u then (1 : ℝ) else 0) * (if x = v then 1 else 0))
        + θ * ((1 - θ) / q) * (if x = u then 1 else 0)
        + θ * ((1 - θ) / q) * (if x = v then 1 else 0) + ((1 - θ) / q) ^ 2 := by
    intro x; unfold chq; ring
  rw [Finset.sum_congr rfl (fun x _ => hpt x)]
  simp only [Finset.sum_add_distrib, ← Finset.mul_sum]
  have h2 : ∑ x : Fin q, (if x = u then (1 : ℝ) else 0) * (if x = v then 1 else 0)
      = if u = v then 1 else 0 := by
    simp
    by_cases h : u = v
    · simp [h]
    · have h' : ¬ v = u := fun e => h e.symm
      simp [h, h']
  have h1 : ∀ a : Fin q, ∑ x : Fin q, (if x = a then (1 : ℝ) else 0) = 1 := by intro a; simp
  rw [h2, h1 u, h1 v]
  simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  have hq' : (q : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr hq.ne'
  field_simp
  ring

theorem Mq_swap (θ : ℝ) (u v w z : Fin q) : Mq q θ u v w z = Mq q θ u w v z := by
  unfold Mq; exact Finset.sum_congr rfl (fun x _ => by ring)

theorem Mq_rot (θ : ℝ) (u v w : Fin q) : Mq q θ u v w w = Mq q θ w w u v := by
  unfold Mq; exact Finset.sum_congr rfl (fun x _ => by ring)

theorem Mq_rot' (θ : ℝ) (u v w : Fin q) : Mq q θ u w v w = Mq q θ w w u v := by
  unfold Mq; exact Finset.sum_congr rfl (fun x _ => by ring)

theorem Mq_two (θ : ℝ) {a b : Fin q} (h : a ≠ b) :
    Mq q θ a a b b
      = 2 * ((θ + (1 - θ) / q) ^ 2 * ((1 - θ) / q) ^ 2) + ((q : ℝ) - 2) * ((1 - θ) / q) ^ 4 := by
  unfold Mq
  have hpt : ∀ x : Fin q, chq q θ x a * chq q θ x a * chq q θ x b * chq q θ x b
      = if a = x then (θ + (1 - θ) / q) ^ 2 * ((1 - θ) / q) ^ 2
        else if b = x then (θ + (1 - θ) / q) ^ 2 * ((1 - θ) / q) ^ 2 else ((1 - θ) / q) ^ 4 := by
    intro x
    unfold chq
    by_cases h1 : a = x
    · have h1' : x = a := h1.symm
      have h2' : ¬ x = b := fun e => h (h1.trans e)
      simp only [ite_eq_left h1, ite_eq_left h1', ite_eq_right h2']; ring
    · have h1' : ¬ x = a := fun e => h1 e.symm
      by_cases h2 : b = x
      · have h2' : x = b := h2.symm
        simp only [ite_eq_right h1, ite_eq_left h2, ite_eq_right h1', ite_eq_left h2']; ring
      · have h2' : ¬ x = b := fun e => h2 e.symm
        simp only [ite_eq_right h1, ite_eq_right h2, ite_eq_right h1', ite_eq_right h2']; ring
  rw [Finset.sum_congr rfl (fun x _ => hpt x), sum_pw2 h]
  ring

theorem Mq_three (θ : ℝ) {a b c : Fin q} (hab : a ≠ b) (hac : a ≠ c) (hbc : b ≠ c) :
    Mq q θ a a b c
      = (θ + (1 - θ) / q) ^ 2 * ((1 - θ) / q) ^ 2 + 2 * ((θ + (1 - θ) / q) * ((1 - θ) / q) ^ 3)
        + ((q : ℝ) - 3) * ((1 - θ) / q) ^ 4 := by
  unfold Mq
  have hpt : ∀ x : Fin q, chq q θ x a * chq q θ x a * chq q θ x b * chq q θ x c
      = if a = x then (θ + (1 - θ) / q) ^ 2 * ((1 - θ) / q) ^ 2
        else if b = x then (θ + (1 - θ) / q) * ((1 - θ) / q) ^ 3
        else if c = x then (θ + (1 - θ) / q) * ((1 - θ) / q) ^ 3 else ((1 - θ) / q) ^ 4 := by
    intro x
    unfold chq
    by_cases h1 : a = x
    · have h1' : x = a := h1.symm
      have h2' : ¬ x = b := fun e => hab (h1.trans e)
      have h3' : ¬ x = c := fun e => hac (h1.trans e)
      simp only [ite_eq_left h1, ite_eq_left h1', ite_eq_right h2', ite_eq_right h3']; ring
    · have h1' : ¬ x = a := fun e => h1 e.symm
      by_cases h2 : b = x
      · have h2' : x = b := h2.symm
        have h3' : ¬ x = c := fun e => hbc (h2.trans e)
        simp only [ite_eq_right h1, ite_eq_left h2, ite_eq_right h1', ite_eq_left h2', ite_eq_right h3']; ring
      · have h2' : ¬ x = b := fun e => h2 e.symm
        by_cases h3 : c = x
        · have h3' : x = c := h3.symm
          simp only [ite_eq_right h1, ite_eq_right h2, ite_eq_left h3, ite_eq_right h1', ite_eq_right h2', ite_eq_left h3']; ring
        · have h3' : ¬ x = c := fun e => h3 e.symm
          simp only [ite_eq_right h1, ite_eq_right h2, ite_eq_right h3, ite_eq_right h1', ite_eq_right h2', ite_eq_right h3']; ring
  rw [Finset.sum_congr rfl (fun x _ => hpt x), sum_pw3 hab hac hbc]
  ring

/-- **The two trees differ only where the internal branch resampled.** -/
theorem patq_diff (θ φ : ℝ) (u v w z : Fin q) :
    patq q θ φ u v w z - patq q θ φ u w v z
      = ((1 - φ) / (q : ℝ) ^ 2) * (Aq q θ u v * Aq q θ w z - Aq q θ u w * Aq q θ v z) := by
  rw [patq_decomp, patq_decomp, Mq_swap θ u v w z]; ring

/-! ## Part B: the divergence, summed over all patterns -/

theorem Aq_comm (θ : ℝ) (u v : Fin q) : Aq q θ u v = Aq q θ v u := by
  unfold Aq; exact Finset.sum_congr rfl (fun x _ => by ring)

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
  rw [patq_decomp, Mq_two θ h, Aq_eq hq, Aq_eq hq, ite_eq_left rfl, ite_eq_left rfl]
  unfold αs M2val; ring

theorem val_sc (hq : 0 < q) (θ φ : ℝ) {u w : Fin q} (h : u ≠ w) :
    patq q θ φ u w u w = αc q θ φ := by
  rw [patq_decomp, Mq_swap θ u w u w, Mq_two θ h, Aq_eq hq, ite_eq_right h]
  unfold αc M2val; ring

theorem val_3s (hq : 0 < q) (θ φ : ℝ) {u w z : Fin q} (huw : u ≠ w) (huz : u ≠ z)
    (hwz : w ≠ z) : patq q θ φ u u w z = βs q θ φ := by
  rw [patq_decomp, Mq_three θ huw huz hwz, Aq_eq hq, Aq_eq hq, ite_eq_left rfl, ite_eq_right hwz]
  unfold βs M3val; ring

theorem val_3c (hq : 0 < q) (θ φ : ℝ) {u w z : Fin q} (huw : u ≠ w) (huz : u ≠ z)
    (hwz : w ≠ z) : patq q θ φ u w u z = βc q θ φ := by
  rw [patq_decomp, Mq_swap θ u w u z, Mq_three θ huw huz hwz, Aq_eq hq, Aq_eq hq, ite_eq_right huw,
    ite_eq_right huz]
  unfold βc M3val; ring

theorem val_3s' (hq : 0 < q) (θ φ : ℝ) {u v w : Fin q} (huv : u ≠ v) (huw : u ≠ w)
    (hvw : v ≠ w) : patq q θ φ u v w w = βs q θ φ := by
  rw [patq_decomp, Mq_rot θ u v w, Mq_three θ (Ne.symm huw) (Ne.symm hvw) huv, Aq_eq hq,
    Aq_eq hq, ite_eq_right huv, ite_eq_left rfl]
  unfold βs M3val; ring

theorem val_3c' (hq : 0 < q) (θ φ : ℝ) {u v w : Fin q} (huv : u ≠ v) (huw : u ≠ w)
    (hvw : v ≠ w) : patq q θ φ u w v w = βc q θ φ := by
  rw [patq_decomp, Mq_rot' θ u v w, Mq_three θ (Ne.symm huw) (Ne.symm hvw) huv, Aq_eq hq,
    Aq_eq hq, ite_eq_right huw, ite_eq_right hvw]
  unfold βc M3val; ring

theorem patq_swap_eq (θ φ : ℝ) (u v w z : Fin q)
    (h : Aq q θ u v * Aq q θ w z = Aq q θ u w * Aq q θ v z) :
    patq q θ φ u v w z = patq q θ φ u w v z := by
  have hd := patq_diff θ φ u v w z
  rw [h, sub_self, mul_zero] at hd
  linarith

/-- One pattern's contribution to the divergence. -/
noncomputable def X (q : ℕ) (θ φ : ℝ) (u v w z : Fin q) : ℝ :=
  patq q θ φ u v w z * Real.log (patq q θ φ u v w z / patq q θ φ u w v z)

theorem X_same (θ φ : ℝ) (u v z : Fin q) : X q θ φ u v v z = 0 := by
  unfold X; exact ReadingCeiling.mul_log_div_self _

theorem X_zero (θ φ : ℝ) (u v w z : Fin q)
    (h : Aq q θ u v * Aq q θ w z = Aq q θ u w * Aq q θ v z) : X q θ φ u v w z = 0 := by
  unfold X; rw [patq_swap_eq θ φ u v w z h]; exact ReadingCeiling.mul_log_div_self _

noncomputable def X1 (q : ℕ) (θ φ : ℝ) : ℝ := αs q θ φ * Real.log (αs q θ φ / αc q θ φ)
noncomputable def X2 (q : ℕ) (θ φ : ℝ) : ℝ := αc q θ φ * Real.log (αc q θ φ / αs q θ φ)
noncomputable def X3 (q : ℕ) (θ φ : ℝ) : ℝ := βs q θ φ * Real.log (βs q θ φ / βc q θ φ)
noncomputable def X4 (q : ℕ) (θ φ : ℝ) : ℝ := βc q θ φ * Real.log (βc q θ φ / βs q θ φ)

theorem X_pair_first (hq : 0 < q) (θ φ : ℝ) {u w : Fin q} (h : u ≠ w) (z : Fin q) :
    X q θ φ u u w z = if w = z then X1 q θ φ else if u = z then 0 else X3 q θ φ := by
  by_cases h1 : w = z
  · subst h1
    rw [ite_eq_left rfl]; unfold X X1; rw [val_ss hq θ φ h, val_sc hq θ φ h]
  · rw [ite_eq_right h1]
    by_cases h2 : u = z
    · subst h2
      rw [ite_eq_left rfl]
      apply X_zero
      rw [Aq_comm θ w u]; ring
    · rw [ite_eq_right h2]; unfold X X3
      rw [val_3s hq θ φ h h2 h1, val_3c hq θ φ h h2 h1]

theorem X_pair_cross (hq : 0 < q) (θ φ : ℝ) {u v : Fin q} (h : u ≠ v) (z : Fin q) :
    X q θ φ u v u z = if v = z then X2 q θ φ else if u = z then 0 else X4 q θ φ := by
  by_cases h1 : v = z
  · subst h1
    rw [ite_eq_left rfl]; unfold X X2; rw [val_sc hq θ φ h, val_ss hq θ φ h]
  · rw [ite_eq_right h1]
    by_cases h2 : u = z
    · subst h2
      rw [ite_eq_left rfl]
      apply X_zero
      rw [Aq_comm θ v u]; ring
    · rw [ite_eq_right h2]; unfold X X4
      rw [val_3c hq θ φ h h2 h1, val_3s hq θ φ h h2 h1]

theorem X_triple (hq : 0 < q) (θ φ : ℝ) {u v w : Fin q} (huv : u ≠ v) (huw : u ≠ w)
    (hvw : v ≠ w) (z : Fin q) :
    X q θ φ u v w z = if w = z then X3 q θ φ else if v = z then X4 q θ φ else 0 := by
  by_cases h1 : w = z
  · subst h1
    rw [ite_eq_left rfl]; unfold X X3
    rw [val_3s' hq θ φ huv huw hvw, val_3c' hq θ φ huv huw hvw]
  · rw [ite_eq_right h1]
    by_cases h2 : v = z
    · subst h2
      rw [ite_eq_left rfl]; unfold X X4
      rw [val_3c' hq θ φ huw huv (Ne.symm hvw), val_3s' hq θ φ huw huv (Ne.symm hvw)]
    · rw [ite_eq_right h2]
      apply X_zero
      rw [Aq_eq hq, Aq_eq hq, Aq_eq hq, Aq_eq hq, ite_eq_right huv, ite_eq_right h1, ite_eq_right huw, ite_eq_right h2]

theorem sum_z_first (hq : 0 < q) (θ φ : ℝ) (u w : Fin q) :
    ∑ z : Fin q, X q θ φ u u w z
      = if u = w then 0 else X1 q θ φ + ((q : ℝ) - 2) * X3 q θ φ := by
  by_cases h : u = w
  · subst h
    rw [ite_eq_left rfl]
    exact Finset.sum_eq_zero (fun z _ => X_same θ φ u u z)
  · rw [ite_eq_right h, Finset.sum_congr rfl (fun z _ => X_pair_first hq θ φ h z),
      sum_pw2 (Ne.symm h)]
    ring

theorem sum_wz_first (hq : 0 < q) (θ φ : ℝ) (u : Fin q) :
    ∑ w : Fin q, ∑ z : Fin q, X q θ φ u u w z
      = ((q : ℝ) - 1) * (X1 q θ φ + ((q : ℝ) - 2) * X3 q θ φ) := by
  rw [Finset.sum_congr rfl (fun w _ => sum_z_first hq θ φ u w), sum_pw1]
  ring

theorem sum_z_second (hq : 0 < q) (θ φ : ℝ) {u v : Fin q} (h : u ≠ v) (w : Fin q) :
    ∑ z : Fin q, X q θ φ u v w z
      = if v = w then 0
        else if u = w then X2 q θ φ + ((q : ℝ) - 2) * X4 q θ φ else X3 q θ φ + X4 q θ φ := by
  by_cases h1 : v = w
  · subst h1
    rw [ite_eq_left rfl]
    exact Finset.sum_eq_zero (fun z _ => X_same θ φ u v z)
  · rw [ite_eq_right h1]
    by_cases h2 : u = w
    · subst h2
      rw [ite_eq_left rfl, Finset.sum_congr rfl (fun z _ => X_pair_cross hq θ φ h z),
        sum_pw2 (Ne.symm h)]
      ring
    · rw [ite_eq_right h2, Finset.sum_congr rfl (fun z _ => X_triple hq θ φ h h2 h1 z),
        sum_pw2 (Ne.symm h1)]
      ring

theorem sum_wz_second (hq : 0 < q) (θ φ : ℝ) {u v : Fin q} (h : u ≠ v) :
    ∑ w : Fin q, ∑ z : Fin q, X q θ φ u v w z
      = (X2 q θ φ + ((q : ℝ) - 2) * X4 q θ φ) + ((q : ℝ) - 2) * (X3 q θ φ + X4 q θ φ) := by
  rw [Finset.sum_congr rfl (fun w _ => sum_z_second hq θ φ h w), sum_pw2 (Ne.symm h)]
  ring

/-- Divergence between the tree `uv | wz` and the tree `uw | vz` for one `q`-letter site:
a sum over all `q⁴` leaf patterns. -/
noncomputable def klq (q : ℕ) (θ φ : ℝ) : ℝ :=
  ∑ u : Fin q, ∑ v : Fin q, ∑ w : Fin q, ∑ z : Fin q, X q θ φ u v w z

/-- **The `q`-letter divergence, summed from the chain.** Only two kinds of pattern
contribute: `q (q - 1)` two-letter pairs and `2 q (q - 1)(q - 2)` three-letter pairs. -/
theorem klq_sum (hq : 0 < q) (θ φ : ℝ) :
    klq q θ φ = (q : ℝ) * ((q : ℝ) - 1) * (X1 q θ φ + X2 q θ φ)
      + 2 * (q : ℝ) * ((q : ℝ) - 1) * ((q : ℝ) - 2) * (X3 q θ φ + X4 q θ φ) := by
  have hpt : ∀ u v : Fin q, ∑ w : Fin q, ∑ z : Fin q, X q θ φ u v w z
      = if u = v then ((q : ℝ) - 1) * (X1 q θ φ + ((q : ℝ) - 2) * X3 q θ φ)
        else (X2 q θ φ + ((q : ℝ) - 2) * X4 q θ φ) + ((q : ℝ) - 2) * (X3 q θ φ + X4 q θ φ) := by
    intro u v
    by_cases h : u = v
    · subst h
      rw [ite_eq_left rfl]; exact sum_wz_first hq θ φ u
    · rw [ite_eq_right h]; exact sum_wz_second hq θ φ h
  unfold klq
  rw [Finset.sum_congr rfl (fun u _ => Finset.sum_congr rfl (fun v _ => hpt u v))]
  simp only [sum_pw1, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  ring

theorem X12 (q : ℕ) (θ φ : ℝ) :
    X1 q θ φ + X2 q θ φ = (αs q θ φ - αc q θ φ) * Real.log (αs q θ φ / αc q θ φ) := by
  unfold X1 X2
  have h : αc q θ φ / αs q θ φ = (αs q θ φ / αc q θ φ)⁻¹ := (inv_div _ _).symm
  rw [h, Real.log_inv]; ring

theorem X34 (q : ℕ) (θ φ : ℝ) :
    X3 q θ φ + X4 q θ φ = (βs q θ φ - βc q θ φ) * Real.log (βs q θ φ / βc q θ φ) := by
  unfold X3 X4
  have h : βc q θ φ / βs q θ φ = (βs q θ φ / βc q θ φ)⁻¹ := (inv_div _ _).symm
  rw [h, Real.log_inv]; ring

/-- **Closed form of the `q`-letter divergence, derived from the Markov chain.** -/
theorem klq_closed (hq : 0 < q) (θ φ : ℝ) :
    klq q θ φ
      = (q : ℝ) * ((q : ℝ) - 1) * ((αs q θ φ - αc q θ φ) * Real.log (αs q θ φ / αc q θ φ))
        + 2 * (q : ℝ) * ((q : ℝ) - 1) * ((q : ℝ) - 2)
            * ((βs q θ φ - βc q θ φ) * Real.log (βs q θ φ / βc q θ φ)) := by
  rw [klq_sum hq, X12, X34]

/-! ## The closed form from the chain is the one already bounded -/

theorem M2val_pos {q : ℕ} (hq : 2 ≤ q) {θ : ℝ} (hθ0 : 0 < θ) (hθ1 : θ < 1) : 0 < M2val q θ := by
  have hq0 : (0 : ℝ) < q := by exact_mod_cast (by omega : 0 < q)
  have hq2 : (0 : ℝ) ≤ (q : ℝ) - 2 := by
    have : (2 : ℝ) ≤ q := by exact_mod_cast hq
    linarith
  have hκ : 0 < (1 - θ) / (q : ℝ) := div_pos (by linarith) hq0
  have ha : 0 < θ + (1 - θ) / (q : ℝ) := by linarith
  have h1 : 0 < 2 * ((θ + (1 - θ) / q) ^ 2 * ((1 - θ) / q) ^ 2) :=
    mul_pos (by norm_num) (mul_pos (pow_pos ha 2) (pow_pos hκ 2))
  have h2 : 0 ≤ ((q : ℝ) - 2) * ((1 - θ) / q) ^ 4 := mul_nonneg hq2 (pow_pos hκ 4).le
  unfold M2val; linarith

theorem M3val_pos {q : ℕ} (hq : 3 ≤ q) {θ : ℝ} (hθ0 : 0 < θ) (hθ1 : θ < 1) : 0 < M3val q θ := by
  have hq0 : (0 : ℝ) < q := by exact_mod_cast (by omega : 0 < q)
  have hq3 : (0 : ℝ) ≤ (q : ℝ) - 3 := by
    have : (3 : ℝ) ≤ q := by exact_mod_cast hq
    linarith
  have hκ : 0 < (1 - θ) / (q : ℝ) := div_pos (by linarith) hq0
  have ha : 0 < θ + (1 - θ) / (q : ℝ) := by linarith
  have h1 : 0 < (θ + (1 - θ) / q) ^ 2 * ((1 - θ) / q) ^ 2 := mul_pos (pow_pos ha 2) (pow_pos hκ 2)
  have h2 : 0 < 2 * ((θ + (1 - θ) / q) * ((1 - θ) / q) ^ 3) :=
    mul_pos (by norm_num) (mul_pos ha (pow_pos hκ 3))
  have h3 : 0 ≤ ((q : ℝ) - 3) * ((1 - θ) / q) ^ 4 := mul_nonneg hq3 (pow_pos hκ 4).le
  unfold M3val; linarith

theorem αc_pos {q : ℕ} (hq : 2 ≤ q) {θ φ : ℝ} (hθ0 : 0 < θ) (hθ1 : θ < 1) (hφ0 : 0 < φ)
    (hφ1 : φ ≤ 1) : 0 < αc q θ φ := by
  have hq0 : (0 : ℝ) < q := by exact_mod_cast (by omega : 0 < q)
  have h1 : 0 < (φ / q) * M2val q θ := mul_pos (div_pos hφ0 hq0) (M2val_pos hq hθ0 hθ1)
  have h2 : 0 ≤ ((1 - φ) / (q : ℝ) ^ 2) * (((1 - θ ^ 2) / q) * ((1 - θ ^ 2) / q)) :=
    mul_nonneg (div_nonneg (by linarith) (by positivity)) (mul_self_nonneg _)
  unfold αc; linarith

theorem βc_pos {q : ℕ} (hq : 3 ≤ q) {θ φ : ℝ} (hθ0 : 0 < θ) (hθ1 : θ < 1) (hφ0 : 0 < φ)
    (hφ1 : φ ≤ 1) : 0 < βc q θ φ := by
  have hq0 : (0 : ℝ) < q := by exact_mod_cast (by omega : 0 < q)
  have h1 : 0 < (φ / q) * M3val q θ := mul_pos (div_pos hφ0 hq0) (M3val_pos hq hθ0 hθ1)
  have h2 : 0 ≤ ((1 - φ) / (q : ℝ) ^ 2) * (((1 - θ ^ 2) / q) * ((1 - θ ^ 2) / q)) :=
    mul_nonneg (div_nonneg (by linarith) (by positivity)) (mul_self_nonneg _)
  unfold βc; linarith

/-- **The divergence summed from the chain equals the closed form bounded in
`ReadingCeiling`.** -/
theorem klq_eq_qInfo {q : ℕ} (hq : 2 ≤ q) {θ φ : ℝ} (hθ0 : 0 < θ) (hθ1 : θ < 1) (hφ0 : 0 < φ)
    (hφ1 : φ ≤ 1) : klq q θ φ = ReadingCeiling.qInfo (q : ℝ) θ φ := by
  have hqpos : 0 < q := by omega
  have hq0 : (0 : ℝ) < q := by exact_mod_cast hqpos
  have hq2 : (2 : ℝ) ≤ q := by exact_mod_cast hq
  have hq0' : (q : ℝ) ≠ 0 := hq0.ne'
  have hq1' : (q : ℝ) - 1 ≠ 0 := by
    have : (0 : ℝ) < (q : ℝ) - 1 := by linarith
    exact this.ne'
  have hαc' : αc q θ φ ≠ 0 := (αc_pos hq hθ0 hθ1 hφ0 hφ1).ne'
  have hS1 : ReadingCeiling.qSig₁ (q : ℝ) θ φ = q * ((q : ℝ) - 1) * (αs q θ φ - αc q θ φ) := by
    unfold ReadingCeiling.qSig₁ αs αc; field_simp; ring
  have hH1 : ReadingCeiling.qCoin₁ (q : ℝ) θ φ = q * ((q : ℝ) - 1) * αc q θ φ := by
    unfold ReadingCeiling.qCoin₁ αc M2val; field_simp; ring
  have hS2 : ReadingCeiling.qSig₂ (q : ℝ) θ φ
      = 2 * q * ((q : ℝ) - 1) * ((q : ℝ) - 2) * (βs q θ φ - βc q θ φ) := by
    unfold ReadingCeiling.qSig₂ βs βc; field_simp; ring
  have hH2 : ReadingCeiling.qCoin₂ (q : ℝ) θ φ
      = 2 * q * ((q : ℝ) - 1) * ((q : ℝ) - 2) * βc q θ φ := by
    unfold ReadingCeiling.qCoin₂ βc M3val; field_simp; ring
  have harg1 : 1 + ReadingCeiling.qSig₁ (q : ℝ) θ φ / ReadingCeiling.qCoin₁ (q : ℝ) θ φ
      = αs q θ φ / αc q θ φ := by
    rw [hS1, hH1]; field_simp; ring
  rw [klq_closed hqpos]
  unfold ReadingCeiling.qInfo
  rw [harg1]
  rcases eq_or_lt_of_le hq with h2 | h2
  · have hq2' : (q : ℝ) - 2 = 0 := by
      have : (q : ℝ) = 2 := by exact_mod_cast h2.symm
      linarith
    have hS2z : ReadingCeiling.qSig₂ (q : ℝ) θ φ = 0 := by rw [hS2, hq2']; ring
    rw [hS2z, hS1, hq2']; ring
  · have hq3 : 3 ≤ q := h2
    have hq2' : (q : ℝ) - 2 ≠ 0 := by
      have : (3 : ℝ) ≤ q := by exact_mod_cast hq3
      have : (0 : ℝ) < (q : ℝ) - 2 := by linarith
      exact this.ne'
    have hβc' : βc q θ φ ≠ 0 := (βc_pos hq3 hθ0 hθ1 hφ0 hφ1).ne'
    have harg2 : 1 + ReadingCeiling.qSig₂ (q : ℝ) θ φ / ReadingCeiling.qCoin₂ (q : ℝ) θ φ
        = βs q θ φ / βc q θ φ := by
      rw [hS2, hH2]; field_simp; ring
    rw [harg2, hS1, hS2]; ring

/-- **The `q`-letter reading ceiling, from the Markov chain to the bound.** For every
alphabet size `q ≥ 2` and every rate, one site of the symmetric `q`-letter chain carries at
most `(q - 1) / 2 · (τ / t)²` about an internal branch `τ ≤ t`. -/
theorem q_letter_chain_ceiling {q : ℕ} (hq : 2 ≤ q) {ρ t τ : ℝ} (hρ : 0 < ρ) (ht : 0 < t)
    (hτ : 0 ≤ τ) (hτt : τ ≤ t) :
    klq q (Real.exp (-(ρ * t))) (Real.exp (-(ρ * τ))) ≤ ((q : ℝ) - 1) / 2 * (τ / t) ^ 2 := by
  have hθ1 : Real.exp (-(ρ * t)) < 1 := by
    rw [Real.exp_lt_one_iff]
    have : 0 < ρ * t := mul_pos hρ ht
    linarith
  have hφ1 : Real.exp (-(ρ * τ)) ≤ 1 := ReadingCeiling.branch_le_one hρ hτ
  rw [klq_eq_qInfo hq (Real.exp_pos _) hθ1 (Real.exp_pos _) hφ1]
  exact ReadingCeiling.q_reading_ceiling (by exact_mod_cast hq) hρ ht hτ hτt

end QLetter

#print axioms QLetter.patq_decomp
#print axioms QLetter.Mq_two
#print axioms QLetter.Mq_three
#print axioms QLetter.patq_diff
#print axioms QLetter.klq_closed
#print axioms QLetter.klq_eq_qInfo
#print axioms QLetter.q_letter_chain_ceiling
