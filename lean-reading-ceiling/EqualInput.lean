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

set_option linter.unusedSectionVars false

namespace EqualInput

open BigOperators

variable {α : Type*} [Fintype α] [DecidableEq α]

noncomputable def d (a b : α) : ℝ := if a = b then 1 else 0

theorem d_self (a : α) : d a a = 1 := by simp [d]
theorem d_ne {a b : α} (h : a ≠ b) : d a b = 0 := by simp [d, h]

theorem sum_d_mul (a : α) (f : α → ℝ) : ∑ x, d a x * f x = f a := by
  simp [d]

theorem sum_d_mul' (a : α) (f : α → ℝ) : ∑ x, d x a * f x = f a := by
  simp [d]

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
  have inner : ∀ x, ∑ y, π x * ch π φ x y * ch π θ x u * ch π θ x v * ch π θ y w * ch π θ y z
      = φ * (π x * (ch π θ x u * ch π θ x v * ch π θ x w * ch π θ x z))
        + (1 - φ) * ((π x * (ch π θ x u * ch π θ x v)) * A π θ w z) := by
    intro x
    have h : ∀ y, π x * ch π φ x y * ch π θ x u * ch π θ x v * ch π θ y w * ch π θ y z
        = φ * (π x * (ch π θ x u * ch π θ x v)) * (d x y * (ch π θ y w * ch π θ y z))
          + (1 - φ) * (π x * (ch π θ x u * ch π θ x v)) * (π y * (ch π θ y w * ch π θ y z)) := by
      intro y
      have : ch π φ x y = φ * d x y + (1 - φ) * π y := rfl
      rw [this]; ring
    rw [Finset.sum_congr rfl (fun y _ => h y), Finset.sum_add_distrib, ← Finset.mul_sum,
      ← Finset.mul_sum, sum_d_mul]
    unfold A; ring
  unfold pat
  rw [Finset.sum_congr rfl (fun x _ => inner x), Finset.sum_add_distrib, ← Finset.mul_sum,
    ← Finset.mul_sum, ← Finset.sum_mul]
  rfl

theorem A_eq {π : α → ℝ} (h1 : ∑ x, π x = 1) (θ : ℝ) (u v : α) :
    A π θ u v = θ ^ 2 * (d u v * π u) + (1 - θ ^ 2) * (π u * π v) := by
  have h : ∀ x, π x * (ch π θ x u * ch π θ x v)
      = θ ^ 2 * (d x u * (d x v * π x)) + θ * (1 - θ) * π v * (d x u * π x)
        + θ * (1 - θ) * π u * (d x v * π x) + (1 - θ) ^ 2 * (π u * π v) * π x := by
    intro x; unfold ch; ring
  unfold A
  rw [Finset.sum_congr rfl (fun x _ => h x)]
  simp only [Finset.sum_add_distrib, ← Finset.mul_sum]
  rw [sum_d_mul' u (fun x => d x v * π x), sum_d_mul' u π, sum_d_mul' v π, h1]
  ring

theorem A_comm (π : α → ℝ) (θ : ℝ) (u v : α) : A π θ u v = A π θ v u := by
  unfold A; exact Finset.sum_congr rfl (fun x _ => by ring)

theorem S_swap (π : α → ℝ) (θ : ℝ) (u v w z : α) : S π θ u v w z = S π θ u w v z := by
  unfold S; exact Finset.sum_congr rfl (fun x _ => by ring)

/-- What distinguishes the two trees. -/
noncomputable def Δ (π : α → ℝ) (θ : ℝ) (u v w z : α) : ℝ :=
  A π θ u v * A π θ w z - A π θ u w * A π θ v z

theorem pat_diff (π : α → ℝ) (θ φ : ℝ) (u v w z : α) :
    pat π θ φ u v w z - pat π θ φ u w v z = (1 - φ) * Δ π θ u v w z := by
  rw [pat_decomp, pat_decomp, S_swap π θ u v w z]; unfold Δ; ring

/-! ## Positivity and mass -/

theorem ch_pos {π : α → ℝ} (hπ : ∀ x, 0 < π x) {θ : ℝ} (h0 : 0 ≤ θ) (h1 : θ < 1) (x y : α) :
    0 < ch π θ x y := by
  have h2 : 0 ≤ d x y := by unfold d; split_ifs <;> norm_num
  have := mul_pos (by linarith : 0 < 1 - θ) (hπ y)
  have := mul_nonneg h0 h2
  unfold ch; linarith

theorem ch_mass {π : α → ℝ} (h1 : ∑ x, π x = 1) (θ : ℝ) (x : α) : ∑ y, ch π θ x y = 1 := by
  unfold ch
  rw [Finset.sum_add_distrib, ← Finset.mul_sum, ← Finset.mul_sum, h1]
  have : ∑ y, d x y = 1 := by simpa using sum_d_mul x (fun _ => (1 : ℝ))
  rw [this]; ring

theorem S_pos [Nonempty α] {π : α → ℝ} (hπ : ∀ x, 0 < π x) {θ : ℝ} (h0 : 0 ≤ θ) (h1 : θ < 1)
    (u v w z : α) : 0 < S π θ u v w z := by
  unfold S
  exact Finset.sum_pos (fun x _ => mul_pos (hπ x) (mul_pos (mul_pos (mul_pos (ch_pos hπ h0 h1 x u)
    (ch_pos hπ h0 h1 x v)) (ch_pos hπ h0 h1 x w)) (ch_pos hπ h0 h1 x z))) Finset.univ_nonempty

theorem A_nonneg {π : α → ℝ} (hπ : ∀ x, 0 < π x) {θ : ℝ} (h0 : 0 ≤ θ) (h1 : θ < 1) (u v : α) :
    0 ≤ A π θ u v := by
  unfold A
  exact Finset.sum_nonneg (fun x _ => (mul_pos (hπ x) (mul_pos (ch_pos hπ h0 h1 x u)
    (ch_pos hπ h0 h1 x v))).le)

theorem pat_ge_star {π : α → ℝ} (hπ : ∀ x, 0 < π x) {θ φ : ℝ} (h0 : 0 ≤ θ) (h1 : θ < 1)
    (hφ1 : φ ≤ 1) (u v w z : α) : φ * S π θ u v w z ≤ pat π θ φ u v w z := by
  rw [pat_decomp]
  have := mul_nonneg (by linarith : 0 ≤ 1 - φ)
    (mul_nonneg (A_nonneg hπ h0 h1 u v) (A_nonneg hπ h0 h1 w z))
  linarith

/-! ## §2  Information is at most half a chi-square against the star -/

/-- Divergence between the tree `uv | wz` and the tree `uw | vz`. -/
noncomputable def kl (π : α → ℝ) (θ φ : ℝ) : ℝ :=
  ∑ u, ∑ v, ∑ w, ∑ z, pat π θ φ u v w z * Real.log (pat π θ φ u v w z / pat π θ φ u w v z)

/-- `(p - r) log (p / r) ≤ (p - r)² / m` whenever `m` is below both. -/
theorem log_pair {p r m : ℝ} (hm : 0 < m) (hp : m ≤ p) (hr : m ≤ r) :
    p * Real.log (p / r) + r * Real.log (r / p) ≤ (p - r) ^ 2 / m := by
  have hp0 : 0 < p := hm.trans_le hp
  have hr0 : 0 < r := hm.trans_le hr
  have e : Real.log (r / p) = -Real.log (p / r) := by rw [← Real.log_inv, inv_div]
  rw [e]
  have key : p * Real.log (p / r) + r * -Real.log (p / r) = (p - r) * Real.log (p / r) := by ring
  rw [key]
  rcases le_total r p with h | h
  · have h1 : Real.log (p / r) ≤ p / r - 1 := Real.log_le_sub_one_of_pos (div_pos hp0 hr0)
    have h2 : p / r - 1 = (p - r) / r := by field_simp
    have h3 : (p - r) / r ≤ (p - r) / m := div_le_div_of_nonneg_left (by linarith) hm hr
    calc (p - r) * Real.log (p / r) ≤ (p - r) * ((p - r) / m) :=
          mul_le_mul_of_nonneg_left (by linarith) (by linarith)
      _ = (p - r) ^ 2 / m := by ring
  · have h1 : Real.log (r / p) ≤ r / p - 1 := Real.log_le_sub_one_of_pos (div_pos hr0 hp0)
    have h2 : r / p - 1 = (r - p) / p := by field_simp
    have h3 : (r - p) / p ≤ (r - p) / m := div_le_div_of_nonneg_left (by linarith) hm hp
    rw [e] at h1
    calc (p - r) * Real.log (p / r) = (r - p) * -Real.log (p / r) := by ring
      _ ≤ (r - p) * ((r - p) / m) := mul_le_mul_of_nonneg_left (by linarith) (by linarith)
      _ = (p - r) ^ 2 / m := by ring

theorem kl_le_chi [Nonempty α] {π : α → ℝ} (hπ : ∀ x, 0 < π x) {θ φ : ℝ} (h0 : 0 ≤ θ)
    (h1 : θ < 1) (hφ0 : 0 < φ) (hφ1 : φ ≤ 1) :
    2 * kl π θ φ ≤ (1 - φ) ^ 2 / φ * ∑ u, ∑ v, ∑ w, ∑ z, Δ π θ u v w z ^ 2 / S π θ u v w z := by
  have hswap : kl π θ φ = ∑ u, ∑ v, ∑ w, ∑ z,
      pat π θ φ u w v z * Real.log (pat π θ φ u w v z / pat π θ φ u v w z) := by
    unfold kl
    exact Finset.sum_congr rfl (fun u _ => Finset.sum_comm)
  have hsum : 2 * kl π θ φ = ∑ u, ∑ v, ∑ w, ∑ z,
      (pat π θ φ u v w z * Real.log (pat π θ φ u v w z / pat π θ φ u w v z)
        + pat π θ φ u w v z * Real.log (pat π θ φ u w v z / pat π θ φ u v w z)) := by
    simp only [Finset.sum_add_distrib]
    rw [two_mul]; congr 1
  rw [hsum]
  simp only [Finset.mul_sum]
  refine Finset.sum_le_sum (fun u _ => Finset.sum_le_sum (fun v _ =>
    Finset.sum_le_sum (fun w _ => Finset.sum_le_sum (fun z _ => ?_))))
  have hS := S_pos hπ h0 h1 u v w z
  have hm : 0 < φ * S π θ u v w z := mul_pos hφ0 hS
  have hb : φ * S π θ u v w z ≤ pat π θ φ u w v z := by
    rw [S_swap]; exact pat_ge_star hπ h0 h1 hφ1 u w v z
  refine (log_pair hm (pat_ge_star hπ h0 h1 hφ1 u v w z) hb).trans (le_of_eq ?_)
  rw [pat_diff]
  have := hS.ne'
  have := hφ0.ne'
  field_simp

/-! ## §3  Pattern by pattern -/

/-- Bound for a two-letter pattern, up to the factor `θ² / (1-θ)²`. -/
noncomputable def T₂ (π : α → ℝ) (g : ℝ) (i j : α) : ℝ :=
  π i * π j * (g + (1 - g) * (π i + π j)) ^ 2 / (π i + π j)

theorem star_ge_one {π : α → ℝ} (hπ : ∀ x, 0 < π x) {θ : ℝ} (h0 : 0 ≤ θ) (h1 : θ < 1)
    {i w z : α} : π i * (θ ^ 2 * (1 - θ) ^ 2 * (π w * π z)) ≤ S π θ i i w z := by
  have hk : 0 < 1 - θ := by linarith
  have hnn : ∀ x ∈ (Finset.univ : Finset α),
      0 ≤ π x * (ch π θ x i * ch π θ x i * ch π θ x w * ch π θ x z) := fun x _ =>
    (mul_pos (hπ x) (mul_pos (mul_pos (mul_pos (ch_pos hπ h0 h1 x i) (ch_pos hπ h0 h1 x i))
      (ch_pos hπ h0 h1 x w)) (ch_pos hπ h0 h1 x z))).le
  refine le_trans ?_ (Finset.single_le_sum hnn (Finset.mem_univ i))
  have hii : θ ≤ ch π θ i i := by
    unfold ch; rw [d_self]; have := mul_pos hk (hπ i); linarith
  have hlow : ∀ y, (1 - θ) * π y ≤ ch π θ i y := by
    intro y; unfold ch
    have h2 : 0 ≤ d i y := by unfold d; split_ifs <;> norm_num
    have := mul_nonneg h0 h2; linarith
  have e : π i * (θ ^ 2 * (1 - θ) ^ 2 * (π w * π z))
      = π i * (θ * θ * ((1 - θ) * π w) * ((1 - θ) * π z)) := by ring
  rw [e]
  refine mul_le_mul_of_nonneg_left ?_ (hπ i).le
  have hw := (mul_pos hk (hπ w)).le
  have hz := (mul_pos hk (hπ z)).le
  have ci := (ch_pos hπ h0 h1 i i).le
  exact mul_le_mul (mul_le_mul (mul_le_mul hii hii h0 ci) (hlow w) hw (mul_nonneg ci ci))
    (hlow z) hz (mul_nonneg (mul_nonneg ci ci) (ch_pos hπ h0 h1 i w).le)

theorem star_ge_two {π : α → ℝ} (hπ : ∀ x, 0 < π x) {θ : ℝ} (h0 : 0 ≤ θ) (h1 : θ < 1)
    {i j : α} (hij : i ≠ j) :
    θ ^ 2 * (1 - θ) ^ 2 * (π i * π j * (π i + π j)) ≤ S π θ i i j j := by
  have hk : 0 < 1 - θ := by linarith
  have hnn : ∀ x ∈ (Finset.univ : Finset α), x ∉ ({i, j} : Finset α) →
      0 ≤ π x * (ch π θ x i * ch π θ x i * ch π θ x j * ch π θ x j) := fun x _ _ =>
    (mul_pos (hπ x) (mul_pos (mul_pos (mul_pos (ch_pos hπ h0 h1 x i) (ch_pos hπ h0 h1 x i))
      (ch_pos hπ h0 h1 x j)) (ch_pos hπ h0 h1 x j))).le
  have hsub := Finset.sum_le_sum_of_subset_of_nonneg (Finset.subset_univ ({i, j} : Finset α)) hnn
  rw [Finset.sum_pair hij] at hsub
  refine le_trans ?_ hsub
  have hii : ∀ a, θ ≤ ch π θ a a := by
    intro a; unfold ch; rw [d_self]; have := mul_pos hk (hπ a); linarith
  have hij' : ch π θ i j = (1 - θ) * π j := by unfold ch; rw [d_ne hij]; ring
  have hji' : ch π θ j i = (1 - θ) * π i := by unfold ch; rw [d_ne hij.symm]; ring
  rw [hij', hji']
  have q1 : θ ^ 2 ≤ ch π θ i i * ch π θ i i := by nlinarith [hii i]
  have q2 : θ ^ 2 ≤ ch π θ j j * ch π θ j j := by nlinarith [hii j]
  have p1 : 0 ≤ π i * ((1 - θ) * π j) ^ 2 := mul_nonneg (hπ i).le (sq_nonneg _)
  have p2 : 0 ≤ π j * ((1 - θ) * π i) ^ 2 := mul_nonneg (hπ j).le (sq_nonneg _)
  nlinarith [mul_le_mul_of_nonneg_left q1 p1, mul_le_mul_of_nonneg_left q2 p2]

theorem two_bound {π : α → ℝ} (hπ : ∀ x, 0 < π x) (hm : ∑ x, π x = 1) {θ : ℝ} (h0 : 0 < θ)
    (h1 : θ < 1) {i j : α} (hij : i ≠ j) :
    Δ π θ i i j j ^ 2 / S π θ i i j j ≤ θ ^ 2 / (1 - θ) ^ 2 * T₂ π (θ ^ 2) i j := by
  have hk : 0 < 1 - θ := by linarith
  have hi := hπ i
  have hj := hπ j
  have hΔ : Δ π θ i i j j
      = π i * π j * (θ ^ 2 * (θ ^ 2 + (1 - θ ^ 2) * (π i + π j))) := by
    unfold Δ; rw [A_eq hm, A_eq hm, A_eq hm, d_self, d_self, d_ne hij]; ring
  have hden : 0 < θ ^ 2 * (1 - θ) ^ 2 * (π i * π j * (π i + π j)) := by positivity
  refine (div_le_div_of_nonneg_left (sq_nonneg _) hden (star_ge_two hπ h0.le h1 hij)).trans
    (le_of_eq ?_)
  rw [hΔ]; unfold T₂
  field_simp

theorem three_bound {π : α → ℝ} (hπ : ∀ x, 0 < π x) (hm : ∑ x, π x = 1) {θ : ℝ} (h0 : 0 < θ)
    (h1 : θ < 1) {i w z : α} (hiw : i ≠ w) (hiz : i ≠ z) (hwz : w ≠ z) :
    Δ π θ i i w z ^ 2 / S π θ i i w z
      ≤ θ ^ 2 / (1 - θ) ^ 2 * ((1 - θ ^ 2) ^ 2 * (π i * π w * π z)) := by
  have hk : 0 < 1 - θ := by linarith
  have hi := hπ i
  have hw := hπ w
  have hz := hπ z
  have hΔ : Δ π θ i i w z = θ ^ 2 * (1 - θ ^ 2) * (π i * π w * π z) := by
    unfold Δ; rw [A_eq hm, A_eq hm, A_eq hm, A_eq hm, d_self, d_ne hiw, d_ne hiz, d_ne hwz]; ring
  have hden : 0 < π i * (θ ^ 2 * (1 - θ) ^ 2 * (π w * π z)) := by positivity
  refine (div_le_div_of_nonneg_left (sq_nonneg _) hden (star_ge_one hπ h0.le h1)).trans
    (le_of_eq ?_)
  rw [hΔ]
  field_simp

/-- Symmetries of the per-pattern quantity. -/
noncomputable def Y (π : α → ℝ) (θ : ℝ) (u v w z : α) : ℝ := Δ π θ u v w z ^ 2 / S π θ u v w z

theorem Y_swap (π : α → ℝ) (θ : ℝ) (u v w z : α) : Y π θ u v w z = Y π θ u w v z := by
  unfold Y
  have : Δ π θ u v w z = -Δ π θ u w v z := by unfold Δ; ring
  rw [this, S_swap, neg_sq]

theorem Y_flip (π : α → ℝ) (θ : ℝ) (u v w z : α) : Y π θ u v w z = Y π θ w z u v := by
  unfold Y
  have h1 : Δ π θ u v w z = Δ π θ w z u v := by
    unfold Δ; rw [A_comm π θ w u, A_comm π θ z v]; ring
  have h2 : S π θ u v w z = S π θ w z u v := by
    unfold S; exact Finset.sum_congr rfl (fun x _ => by ring)
  rw [h1, h2]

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
  have zero : ∀ a b c e : α, Δ π θ a b c e = 0 → Y π θ a b c e = 0 := by
    intro a b c e h; unfold Y; rw [h]; simp
  by_cases huv : u = v
  · subst huv
    by_cases huw : u = w
    · subst huw
      have : Y π θ u u u z = 0 := zero _ _ _ _ (by unfold Δ; ring)
      rw [this]
      by_cases huz : u = z
      · subst huz; simp [N, three, n₃, d_self]
      · simp [N, three, n₃, d_self, d_ne huz]
    · by_cases hwz : w = z
      · subst hwz
        have := two_bound hπ hm h0 h1 huw
        unfold Y
        refine this.trans (le_of_eq ?_)
        simp [N, three, n₃, d_self, d_ne huw]
      · by_cases huz : u = z
        · subst huz
          have : Y π θ u u w u = 0 :=
            zero _ _ _ _ (by unfold Δ; rw [A_comm π θ w u]; ring)
          rw [this]; simp [N, three, n₃, d_self, d_ne huw, d_ne hwz]
        · have := three_bound hπ hm h0 h1 huw huz hwz
          unfold Y
          refine this.trans (le_of_eq ?_)
          simp [N, three, n₃, d_self, d_ne huw, d_ne huz, d_ne hwz]
  · by_cases huw : u = w
    · subst huw
      by_cases hvz : v = z
      · subst hvz
        rw [Y_swap]
        have := two_bound hπ hm h0 h1 huv
        unfold Y
        refine this.trans (le_of_eq ?_)
        simp [N, three, n₃, d_self, d_ne huv]
      · by_cases huz : u = z
        · subst huz
          have : Y π θ u v u u = 0 :=
            zero _ _ _ _ (by unfold Δ; rw [A_comm π θ v u]; ring)
          rw [this]; simp [N, three, n₃, d_self, d_ne huv, d_ne hvz]
        · rw [Y_swap]
          have := three_bound hπ hm h0 h1 huv huz hvz
          unfold Y
          refine this.trans (le_of_eq ?_)
          simp [N, three, n₃, d_self, d_ne huv, d_ne huz, d_ne hvz]
    · by_cases hwz : w = z
      · subst hwz
        by_cases hvw : v = w
        · subst hvw
          have : Y π θ u v v v = 0 := zero _ _ _ _ (by unfold Δ; ring)
          rw [this]; simp [N, three, n₃, d_self, d_ne huv]
        · rw [Y_flip]
          have := three_bound hπ hm h0 h1 (Ne.symm huw) (Ne.symm hvw) huv
          unfold Y
          refine this.trans (le_of_eq ?_)
          simp [N, three, n₃, d_self, d_ne huv, d_ne huw, d_ne hvw, d_ne (Ne.symm huw),
            d_ne (Ne.symm hvw)]
      · by_cases hvz : v = z
        · subst hvz
          rw [Y_swap, Y_flip]
          have := three_bound hπ hm h0 h1 (Ne.symm huv) (Ne.symm (Ne.symm hwz).symm) huw
          unfold Y
          refine this.trans (le_of_eq ?_)
          simp [N, three, n₃, d_self, d_ne huv, d_ne huw, d_ne hwz, d_ne (Ne.symm huv),
            d_ne (Ne.symm hwz)]
        · have : Y π θ u v w z = 0 := zero _ _ _ _ (by
            unfold Δ
            rw [A_eq hm, A_eq hm, A_eq hm, A_eq hm, d_ne huv, d_ne hwz, d_ne huw, d_ne hvz]; ring)
          rw [this]; simp [N, d_ne huv, d_ne hwz, d_ne huw, d_ne hvz]

/-! ## The sum over patterns -/

/-- The harmonic-mean sum over ordered pairs; as unordered pairs, `Σ 2 π_i π_j / (π_i + π_j)`. -/
noncomputable def H (π : α → ℝ) : ℝ := ∑ i, ∑ j, (1 - d i j) * (π i * π j / (π i + π j))

theorem sum_two (F : α → α → ℝ) : ∑ u, ∑ v, ∑ w, ∑ z, d u v * d w z * F u w = ∑ u, ∑ w, F u w := by
  refine Finset.sum_congr rfl (fun u _ => ?_)
  have h : ∀ v, ∑ w, ∑ z, d u v * d w z * F u w = d u v * ∑ w, F u w := by
    intro v
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl (fun w _ => ?_)
    have := sum_d_mul w (fun _ => d u v * F u w)
    rw [← this]; exact Finset.sum_congr rfl (fun z _ => by ring)
  rw [Finset.sum_congr rfl (fun v _ => h v), sum_d_mul u (fun _ => ∑ w, F u w)]

theorem sum_two' (F : α → α → ℝ) : ∑ u, ∑ v, ∑ w, ∑ z, d u w * d v z * F u v = ∑ u, ∑ v, F u v := by
  refine Finset.sum_congr rfl (fun u _ => Finset.sum_congr rfl (fun v _ => ?_))
  have h : ∀ w, ∑ z, d u w * d v z * F u v = d u w * F u v := by
    intro w
    have := sum_d_mul v (fun _ => d u w * F u v)
    rw [← this]; exact Finset.sum_congr rfl (fun z _ => by ring)
  rw [Finset.sum_congr rfl (fun w _ => h w), sum_d_mul u (fun _ => F u v)]

theorem sum_th₁ (G : α → α → α → ℝ) :
    ∑ u, ∑ v, ∑ w, ∑ z, d u v * G u w z = ∑ a, ∑ b, ∑ c, G a b c := by
  refine Finset.sum_congr rfl (fun u _ => ?_)
  rw [← sum_d_mul u (fun _ => ∑ b, ∑ c, G u b c)]
  exact Finset.sum_congr rfl (fun v _ => by simp only [Finset.mul_sum])

theorem sum_th₂ (G : α → α → α → ℝ) :
    ∑ u, ∑ v, ∑ w, ∑ z, d w z * G w u v = ∑ a, ∑ b, ∑ c, G a b c := by
  have h : ∀ u v, ∑ w, ∑ z, d w z * G w u v = ∑ w, G w u v := fun u v =>
    Finset.sum_congr rfl (fun w _ => sum_d_mul w (fun _ => G w u v))
  simp only [h]
  rw [Finset.sum_congr rfl (fun u _ => Finset.sum_comm), Finset.sum_comm]

theorem sum_th₃ (G : α → α → α → ℝ) :
    ∑ u, ∑ v, ∑ w, ∑ z, d u w * G u v z = ∑ a, ∑ b, ∑ c, G a b c := by
  refine Finset.sum_congr rfl (fun u _ => Finset.sum_congr rfl (fun v _ => ?_))
  rw [← sum_d_mul u (fun _ => ∑ c, G u v c)]
  exact Finset.sum_congr rfl (fun w _ => by simp only [Finset.mul_sum])

theorem sum_th₄ (G : α → α → α → ℝ) :
    ∑ u, ∑ v, ∑ w, ∑ z, d v z * G v u w = ∑ a, ∑ b, ∑ c, G a b c := by
  have h : ∀ u v, ∑ w, ∑ z, d v z * G v u w = ∑ w, G v u w := fun u v =>
    Finset.sum_congr rfl (fun w _ => sum_d_mul v (fun _ => G v u w))
  simp only [h]
  exact Finset.sum_comm

theorem sum_three {π : α → ℝ} (hm : ∑ x, π x = 1) :
    ∑ a, ∑ b, ∑ c, three π a b c
      = ∑ a, ∑ b, (1 - d a b) * (π a * π b * (1 - (π a + π b))) := by
  refine Finset.sum_congr rfl (fun a _ => Finset.sum_congr rfl (fun b _ => ?_))
  by_cases hab : a = b
  · subst hab; simp [three, n₃, d_self]
  · have h : ∀ c, three π a b c
        = π a * π b * (π c - d a c * π c - d b c * π c + d a c * (d b c * π c)) := by
      intro c; unfold three n₃; rw [d_ne hab]; ring
    rw [Finset.sum_congr rfl (fun c _ => h c), ← Finset.mul_sum, Finset.sum_add_distrib,
      Finset.sum_sub_distrib, Finset.sum_sub_distrib, sum_d_mul a π, sum_d_mul b π,
      sum_d_mul a (fun c => d b c * π c), hm, d_ne hab, d_ne (Ne.symm hab)]
    ring

/-- The whole pattern sum, reduced to pairs of letters. -/
theorem sum_N {π : α → ℝ} (hm : ∑ x, π x = 1) (g : ℝ) :
    ∑ u, ∑ v, ∑ w, ∑ z, N π g u v w z
      = 2 * ∑ i, ∑ j, (1 - d i j) * (T₂ π g i j
          + 2 * (1 - g) ^ 2 * (π i * π j * (1 - (π i + π j)))) := by
  have e : ∀ u v w z, N π g u v w z
      = d u v * d w z * ((1 - d u w) * T₂ π g u w) + d u w * d v z * ((1 - d u v) * T₂ π g u v)
        + d u v * ((1 - g) ^ 2 * three π u w z) + d w z * ((1 - g) ^ 2 * three π w u v)
        + d u w * ((1 - g) ^ 2 * three π u v z) + d v z * ((1 - g) ^ 2 * three π v u w) := by
    intro u v w z; unfold N; ring
  simp only [e, Finset.sum_add_distrib]
  rw [sum_two (fun i j => (1 - d i j) * T₂ π g i j), sum_two' (fun i j => (1 - d i j) * T₂ π g i j),
    sum_th₁ (fun a b c => (1 - g) ^ 2 * three π a b c),
    sum_th₂ (fun a b c => (1 - g) ^ 2 * three π a b c),
    sum_th₃ (fun a b c => (1 - g) ^ 2 * three π a b c),
    sum_th₄ (fun a b c => (1 - g) ^ 2 * three π a b c)]
  simp only [← Finset.mul_sum]
  rw [sum_three hm]
  have e2 : ∀ i j, (1 - d i j) * (T₂ π g i j + 2 * (1 - g) ^ 2 * (π i * π j * (1 - (π i + π j))))
      = (1 - d i j) * T₂ π g i j
        + 2 * (1 - g) ^ 2 * ((1 - d i j) * (π i * π j * (1 - (π i + π j)))) := by
    intro i j; ring
  simp only [e2, Finset.sum_add_distrib, ← Finset.mul_sum]
  ring

theorem pair_le_one {π : α → ℝ} (hπ : ∀ x, 0 < π x) (hm : ∑ x, π x = 1) {i j : α} (h : i ≠ j) :
    π i + π j ≤ 1 := by
  have := Finset.sum_le_sum_of_subset_of_nonneg (Finset.subset_univ ({i, j} : Finset α))
    (fun x _ _ => (hπ x).le)
  rwa [Finset.sum_pair h, hm] at this

/-- **The one line of algebra.** With `σ = π_i + π_j ≤ 1`, the slack is
`(1 - g)(1 - σ)(1 + g - (1 - g) σ) ≥ 0`. -/
theorem one_line {g σ : ℝ} (hg0 : 0 ≤ g) (hg1 : g ≤ 1) (hσ0 : 0 ≤ σ) (hσ1 : σ ≤ 1) :
    (g + (1 - g) * σ) ^ 2 + 2 * (1 - g) ^ 2 * (σ * (1 - σ)) ≤ 1 := by
  have h1 : 0 ≤ 1 + g - (1 - g) * σ := by nlinarith
  have h2 := mul_nonneg (mul_nonneg (sub_nonneg.2 hg1) (sub_nonneg.2 hσ1)) h1
  nlinarith

theorem sum_N_le {π : α → ℝ} (hπ : ∀ x, 0 < π x) (hm : ∑ x, π x = 1) {g : ℝ} (hg0 : 0 ≤ g)
    (hg1 : g ≤ 1) : ∑ u, ∑ v, ∑ w, ∑ z, N π g u v w z ≤ 2 * H π := by
  rw [sum_N hm]
  refine mul_le_mul_of_nonneg_left ?_ (by norm_num)
  unfold H
  refine Finset.sum_le_sum (fun i _ => Finset.sum_le_sum (fun j _ => ?_))
  by_cases h : i = j
  · subst h; simp [d_self]
  · rw [d_ne h, sub_zero, one_mul, one_mul]
    have hi := hπ i
    have hj := hπ j
    have hσ : 0 < π i + π j := by linarith
    have key := one_line hg0 hg1 hσ.le (pair_le_one hπ hm h)
    have e : T₂ π g i j + 2 * (1 - g) ^ 2 * (π i * π j * (1 - (π i + π j)))
        = π i * π j / (π i + π j) * ((g + (1 - g) * (π i + π j)) ^ 2
            + 2 * (1 - g) ^ 2 * ((π i + π j) * (1 - (π i + π j)))) := by
      unfold T₂; field_simp
    rw [e]
    have := mul_le_mul_of_nonneg_left key (div_pos (mul_pos hi hj) hσ).le
    linarith

/-- **The ceiling before rates**, for every branch length. -/
theorem kl_le [Nonempty α] {π : α → ℝ} (hπ : ∀ x, 0 < π x) (hm : ∑ x, π x = 1) {θ φ : ℝ}
    (h0 : 0 < θ) (h1 : θ < 1) (hφ0 : 0 < φ) (hφ1 : φ ≤ 1) :
    kl π θ φ ≤ (1 - φ) ^ 2 / φ * (θ ^ 2 / (1 - θ) ^ 2) * H π := by
  have hc := kl_le_chi hπ h0.le h1 hφ0 hφ1
  have hY : ∑ u, ∑ v, ∑ w, ∑ z, Δ π θ u v w z ^ 2 / S π θ u v w z
      ≤ θ ^ 2 / (1 - θ) ^ 2 * ∑ u, ∑ v, ∑ w, ∑ z, N π (θ ^ 2) u v w z := by
    simp only [Finset.mul_sum]
    exact Finset.sum_le_sum (fun u _ => Finset.sum_le_sum (fun v _ =>
      Finset.sum_le_sum (fun w _ => Finset.sum_le_sum (fun z _ => Y_le hπ hm h0 h1 u v w z))))
  have hN := sum_N_le hπ hm (sq_nonneg θ) (by nlinarith : θ ^ 2 ≤ 1)
  have c1 : 0 ≤ (1 - φ) ^ 2 / φ := div_nonneg (sq_nonneg _) hφ0.le
  have c2 : 0 ≤ θ ^ 2 / (1 - θ) ^ 2 := div_nonneg (sq_nonneg _) (sq_nonneg _)
  have h2 := mul_le_mul_of_nonneg_left (hY.trans (mul_le_mul_of_nonneg_left hN c2)) c1
  have e : (1 - φ) ^ 2 / φ * (θ ^ 2 / (1 - θ) ^ 2 * (2 * H π))
      = 2 * ((1 - φ) ^ 2 / φ * (θ ^ 2 / (1 - θ) ^ 2) * H π) := by ring
  rw [e] at h2
  linarith

/-! ## §4  In rates -/

theorem H_nonneg {π : α → ℝ} (hπ : ∀ x, 0 < π x) : 0 ≤ H π := by
  unfold H
  refine Finset.sum_nonneg (fun i _ => Finset.sum_nonneg (fun j _ => mul_nonneg ?_ ?_))
  · unfold d; split_ifs <;> norm_num
  · exact (div_pos (mul_pos (hπ i) (hπ j)) (add_pos (hπ i) (hπ j))).le

/-- Unequal letter frequencies only lower the ceiling. -/
theorem H_le {π : α → ℝ} (hπ : ∀ x, 0 < π x) (hm : ∑ x, π x = 1) :
    H π ≤ ((Fintype.card α : ℝ) - 1) / 2 := by
  have h : H π ≤ ∑ i, ∑ j, (1 - d i j) * ((π i + π j) / 4) := by
    unfold H
    refine Finset.sum_le_sum (fun i _ => Finset.sum_le_sum (fun j _ => ?_))
    refine mul_le_mul_of_nonneg_left ?_ (by unfold d; split_ifs <;> norm_num)
    rw [div_le_iff₀ (add_pos (hπ i) (hπ j))]
    nlinarith [sq_nonneg (π i - π j)]
  refine h.trans (le_of_eq ?_)
  have inner : ∀ i, ∑ j, (1 - d i j) * ((π i + π j) / 4)
      = (Fintype.card α : ℝ) / 4 * π i + 1 / 4 - 1 / 2 * π i := by
    intro i
    have e : ∀ j, (1 - d i j) * ((π i + π j) / 4)
        = π i / 4 + 1 / 4 * π j - d i j * ((π i + π j) / 4) := by intro j; ring
    rw [Finset.sum_congr rfl (fun j _ => e j), Finset.sum_sub_distrib, Finset.sum_add_distrib,
      ← Finset.mul_sum, hm, sum_d_mul i (fun j => (π i + π j) / 4), Finset.sum_const,
      Finset.card_univ, nsmul_eq_mul]
    ring
  rw [Finset.sum_congr rfl (fun i _ => inner i), Finset.sum_sub_distrib, Finset.sum_add_distrib,
    ← Finset.mul_sum, ← Finset.mul_sum, hm, Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
  ring

/-- `y e^(-y/2) ≤ 1 - e^(-y)`. -/
theorem half_bound {y : ℝ} (hy : 0 ≤ y) : y * Real.exp (-(y / 2)) ≤ 1 - Real.exp (-y) := by
  have hz : 0 ≤ y / 2 := by linarith
  have h1 := Real.quadratic_le_exp_of_nonneg hz
  have hE : Real.exp (y / 2) * Real.exp (-(y / 2)) = 1 := by rw [← Real.exp_add]; simp
  have hE2 : Real.exp (-y) = Real.exp (-(y / 2)) * Real.exp (-(y / 2)) := by
    rw [← Real.exp_add]; ring_nf
  have hp : 0 < Real.exp (-(y / 2)) := Real.exp_pos _
  have hq : 0 < 1 + y / 2 + (y / 2) ^ 2 / 2 := by positivity
  have h2 : Real.exp (-(y / 2)) * (1 + y / 2 + (y / 2) ^ 2 / 2) ≤ 1 := by
    have := mul_le_mul_of_nonneg_left h1 hp.le
    nlinarith
  have h3 : Real.exp (-(y / 2)) ≤ 1 - y / 2 + (y / 2) ^ 2 / 2 := by
    by_contra hcon
    have hlt := not_le.mp hcon
    have h4 := mul_lt_mul_of_pos_right hlt hq
    nlinarith [sq_nonneg ((y / 2) ^ 2)]
  have h5 : y ≤ Real.exp (y / 2) - Real.exp (-(y / 2)) := by linarith
  have h6 := mul_le_mul_of_nonneg_right h5 hp.le
  rw [hE2]; nlinarith

theorem coef_le {ρ t τ : ℝ} (hρ : 0 < ρ) (ht : 0 < t) (hτ : 0 ≤ τ) (hτt : τ ≤ t) :
    (1 - Real.exp (-(ρ * τ))) ^ 2 / Real.exp (-(ρ * τ))
      * (Real.exp (-(ρ * t)) ^ 2 / (1 - Real.exp (-(ρ * t))) ^ 2) ≤ (τ / t) ^ 2 := by
  obtain ⟨θ, hθ⟩ : ∃ θ, θ = Real.exp (-(ρ * t)) := ⟨_, rfl⟩
  obtain ⟨φ, hφ⟩ : ∃ φ, φ = Real.exp (-(ρ * τ)) := ⟨_, rfl⟩
  have hy : 0 < ρ * t := mul_pos hρ ht
  have hx : 0 ≤ ρ * τ := mul_nonneg hρ.le hτ
  have hθ0 : 0 < θ := by rw [hθ]; exact Real.exp_pos _
  have hφ0 : 0 < φ := by rw [hφ]; exact Real.exp_pos _
  have hθ1 : 0 < 1 - θ := by
    have : θ < 1 := by rw [hθ, Real.exp_lt_one_iff]; linarith
    linarith
  have hφ1 : 0 ≤ 1 - φ := by
    have : φ ≤ 1 := by rw [hφ, Real.exp_le_one_iff]; linarith
    linarith
  have hθφ : θ ≤ φ := by
    rw [hθ, hφ]; apply Real.exp_le_exp.mpr
    have := mul_le_mul_of_nonneg_left hτt hρ.le; linarith
  have hw : 1 - φ ≤ ρ * τ := by
    have := Real.add_one_le_exp (-(ρ * τ)); rw [hφ]; linarith
  have hb : (ρ * t) ^ 2 * θ ≤ (1 - θ) ^ 2 := by
    have h := half_bound hy.le
    have hE : Real.exp (-(ρ * t / 2)) * Real.exp (-(ρ * t / 2)) = θ := by
      rw [hθ, ← Real.exp_add]; ring_nf
    have h2 := mul_self_le_mul_self (mul_nonneg hy.le (Real.exp_pos _).le) h
    rw [← hθ] at h2
    calc (ρ * t) ^ 2 * θ = ρ * t * Real.exp (-(ρ * t / 2)) * (ρ * t * Real.exp (-(ρ * t / 2))) := by
          rw [← hE]; ring
      _ ≤ (1 - θ) ^ 2 := by rw [sq]; exact h2
  rw [← hθ, ← hφ, div_mul_div_comm, div_pow, div_le_div_iff₀ (by positivity) (by positivity)]
  have s1 : (1 - φ) ^ 2 ≤ (ρ * τ) ^ 2 := by nlinarith
  have s2 : (1 - φ) ^ 2 * θ ^ 2 * t ^ 2 ≤ (ρ * τ) ^ 2 * θ ^ 2 * t ^ 2 :=
    mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right s1 (sq_nonneg θ)) (sq_nonneg t)
  have s3 : (ρ * τ) ^ 2 * θ ^ 2 * t ^ 2 = τ ^ 2 * θ * ((ρ * t) ^ 2 * θ) := by ring
  have s4 : τ ^ 2 * θ * ((ρ * t) ^ 2 * θ) ≤ τ ^ 2 * φ * (1 - θ) ^ 2 :=
    mul_le_mul (mul_le_mul_of_nonneg_left hθφ (sq_nonneg τ)) hb (by positivity) (by positivity)
  calc (1 - φ) ^ 2 * θ ^ 2 * t ^ 2 ≤ τ ^ 2 * φ * (1 - θ) ^ 2 := by rw [s3] at s2; exact s2.trans s4
    _ = τ ^ 2 * (φ * (1 - θ) ^ 2) := by ring

/-- **The harmonic-mean ceiling, equal-input model.** Any finite alphabet, any letter
frequencies, any rate: one site carries at most `(τ/t)² · Σ_{i<j} 2 π_i π_j / (π_i + π_j)`
about a branch `τ ≤ t`. -/
theorem harmonic_ceiling [Nonempty α] {π : α → ℝ} (hπ : ∀ x, 0 < π x) (hm : ∑ x, π x = 1)
    {ρ t τ : ℝ} (hρ : 0 < ρ) (ht : 0 < t) (hτ : 0 ≤ τ) (hτt : τ ≤ t) :
    kl π (Real.exp (-(ρ * t))) (Real.exp (-(ρ * τ))) ≤ (τ / t) ^ 2 * H π := by
  have h1 : Real.exp (-(ρ * t)) < 1 := by
    rw [Real.exp_lt_one_iff]; have := mul_pos hρ ht; linarith
  exact (kl_le hπ hm (Real.exp_pos _) h1 (Real.exp_pos _)
    (ReadingCeiling.branch_le_one hρ hτ)).trans
    (mul_le_mul_of_nonneg_right (coef_le hρ ht hτ hτt) (H_nonneg hπ))

theorem alphabet_ceiling [Nonempty α] {π : α → ℝ} (hπ : ∀ x, 0 < π x) (hm : ∑ x, π x = 1)
    {ρ t τ : ℝ} (hρ : 0 < ρ) (ht : 0 < t) (hτ : 0 ≤ τ) (hτt : τ ≤ t) :
    kl π (Real.exp (-(ρ * t))) (Real.exp (-(ρ * τ)))
      ≤ ((Fintype.card α : ℝ) - 1) / 2 * (τ / t) ^ 2 := by
  refine (harmonic_ceiling hπ hm hρ ht hτ hτt).trans ?_
  rw [mul_comm]
  exact mul_le_mul_of_nonneg_right (H_le hπ hm) (sq_nonneg _)

/-! ## §5  Every reader of a whole alignment -/

theorem peel {π : α → ℝ} (hm : ∑ x, π x = 1) (θ : ℝ) (f : α → ℝ) :
    ∑ z, ∑ x, f x * ch π θ x z = ∑ x, f x := by
  rw [Finset.sum_comm]
  exact Finset.sum_congr rfl (fun x _ => by rw [← Finset.mul_sum, ch_mass hm, mul_one])

theorem S_mass {π : α → ℝ} (hm : ∑ x, π x = 1) (θ : ℝ) :
    ∑ u, ∑ v, ∑ w, ∑ z, S π θ u v w z = 1 := by
  have h1 : ∀ u v w, ∑ z, S π θ u v w z = ∑ x, (π x * ch π θ x u * ch π θ x v) * ch π θ x w := by
    intro u v w
    rw [← peel hm θ (fun x => (π x * ch π θ x u * ch π θ x v) * ch π θ x w)]; unfold S
    exact Finset.sum_congr rfl (fun z _ => Finset.sum_congr rfl (fun x _ => by ring))
  simp only [h1, peel hm θ]
  exact hm

theorem A_mass {π : α → ℝ} (hm : ∑ x, π x = 1) (θ : ℝ) : ∑ u, ∑ v, A π θ u v = 1 := by
  have h1 : ∀ u, ∑ v, A π θ u v = ∑ x, π x * ch π θ x u := by
    intro u
    rw [← peel hm θ (fun x => π x * ch π θ x u)]; unfold A
    exact Finset.sum_congr rfl (fun z _ => Finset.sum_congr rfl (fun x _ => by ring))
  simp only [h1, peel hm θ]
  exact hm

theorem pat_mass {π : α → ℝ} (hm : ∑ x, π x = 1) (θ φ : ℝ) :
    ∑ u, ∑ v, ∑ w, ∑ z, pat π θ φ u v w z = 1 := by
  simp only [pat_decomp, Finset.sum_add_distrib, ← Finset.mul_sum]
  rw [S_mass hm]
  simp only [← Finset.sum_mul, A_mass hm]
  ring

theorem pat_pos [Nonempty α] {π : α → ℝ} (hπ : ∀ x, 0 < π x) {θ φ : ℝ} (h0 : 0 ≤ θ) (h1 : θ < 1)
    (hφ0 : 0 < φ) (hφ1 : φ ≤ 1) (u v w z : α) : 0 < pat π θ φ u v w z :=
  (mul_pos hφ0 (S_pos hπ h0 h1 u v w z)).trans_le (pat_ge_star hπ h0 h1 hφ1 u v w z)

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
  have h1 : ∀ i, Real.exp (-(ρ i * t)) < 1 := by
    intro i; rw [Real.exp_lt_one_iff]; have := mul_pos (hρ i) ht; linarith
  have hφ1 : ∀ i, Real.exp (-(ρ i * τ)) ≤ 1 := fun i => ReadingCeiling.branch_le_one (hρ i) hτ
  refine RRB.every_reader_independent
    (fun i => siteP (π i) (Real.exp (-(ρ i * t))) (Real.exp (-(ρ i * τ))))
    (fun i => siteQ (π i) (Real.exp (-(ρ i * t))) (Real.exp (-(ρ i * τ))))
    (fun i x => pat_pos (hπ i) (Real.exp_pos _).le (h1 i) (Real.exp_pos _) (hφ1 i) _ _ _ _)
    (fun i x => pat_pos (hπ i) (Real.exp_pos _).le (h1 i) (Real.exp_pos _) (hφ1 i) _ _ _ _)
    (fun i => ?_) (fun i => ?_) (fun i => ?_) hL B
  · simp only [siteP, Fintype.sum_prod_type]; exact pat_mass (hm i) _ _
  · simp only [siteQ, Fintype.sum_prod_type]
    rw [Finset.sum_congr rfl (fun u _ => Finset.sum_comm)]
    exact pat_mass (hm i) _ _
  · have e : ∑ x, siteP (π i) (Real.exp (-(ρ i * t))) (Real.exp (-(ρ i * τ))) x
        * Real.log (siteP (π i) (Real.exp (-(ρ i * t))) (Real.exp (-(ρ i * τ))) x
          / siteQ (π i) (Real.exp (-(ρ i * t))) (Real.exp (-(ρ i * τ))) x)
        = kl (π i) (Real.exp (-(ρ i * t))) (Real.exp (-(ρ i * τ))) := by
      simp only [siteP, siteQ, Fintype.sum_prod_type, kl]
    exact e.le.trans (alphabet_ceiling (hπ i) (hm i) (hρ i) ht hτ hτt)

end EqualInput

#print axioms EqualInput.harmonic_ceiling
#print axioms EqualInput.alphabet_ceiling
#print axioms EqualInput.every_reader_any_alphabet
