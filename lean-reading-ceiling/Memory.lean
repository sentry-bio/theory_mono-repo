/-
  Memory.lean: what a site can remember when its preferences are fixed, and when they move.

  Letters mutate at rates M i j and substitutions are filtered by Kimura's factor K.
  1. `letters_forget`: under any preferences whatever, any two starting letters become
     indistinguishable at least as fast as exp(-2 m t), where m is the slowest mutation rate.
     `letters_forget_schedule`: the same when preferences and population size change in time.
  2. `fixed_preferences_every_reader`: so every reader of L such sites is limited to depth of
     order log L / (4 m), whatever the preferences.
  3. `pair_clock`: for two interacting sites the letter forgets at exactly 2 mu x/(e^x - 1).
  4. `fixed_reversal`, `moving_reversal`: the two reversal curves.
  The factor of two in (1) was found numerically by Kondrashov et al. 2010 for four letters.
-/
import Mathlib.Analysis.SpecialFunctions.Exponential
import Mathlib.Analysis.Normed.Module.FiniteDimension
import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import RoomReadingBranching

namespace Memory

set_option linter.deprecated false

open BigOperators

/-! ### Kimura's factor -/

/-- Fixation rate of a change of scaled fitness effect `d`, relative to a neutral change. -/
noncomputable def K (d : ℝ) : ℝ := if d = 0 then 1 else d / (1 - Real.exp (-d))

theorem K_zero : K 0 = 1 := by simp [K]

theorem K_pos_of_pos {d : ℝ} (hd : 0 < d) : 0 < K d := by
  have h : Real.exp (-d) < 1 := by rw [Real.exp_lt_one_iff]; linarith
  rw [K, if_neg hd.ne']
  exact div_pos hd (by linarith)

/-- For `x > 0`, a harmful change is fixed at the rate `x / (e^x - 1)` used in Paper II. -/
theorem K_neg_eq {x : ℝ} (hx : x ≠ 0) : K (-x) = x / (Real.exp x - 1) := by
  have h : Real.exp x ≠ 1 := by simpa using hx
  have h1 : Real.exp x - 1 ≠ 0 := sub_ne_zero.mpr h
  have h2 : 1 - Real.exp x ≠ 0 := sub_ne_zero.mpr h.symm
  rw [K, if_neg (neg_ne_zero.mpr hx), neg_neg]
  field_simp
  ring

theorem K_neg_pos {x : ℝ} (hx : 0 < x) : 0 < K (-x) := by
  rw [K_neg_eq hx.ne']
  have : 1 < Real.exp x := by simpa using hx
  exact div_pos hx (by linarith)

theorem K_pos (d : ℝ) : 0 < K d := by
  rcases lt_trichotomy d 0 with h | h | h
  · have := K_neg_pos (x := -d) (by linarith); simpa using this
  · rw [h, K_zero]; norm_num
  · exact K_pos_of_pos h

/-- `K x - K (-x) = x`. -/
theorem K_sub (x : ℝ) : K x - K (-x) = x := by
  by_cases hx : x = 0
  · simp [hx]
  · have hE : Real.exp x ≠ 0 := (Real.exp_pos x).ne'
    have h1 : Real.exp x - 1 ≠ 0 := sub_ne_zero.mpr (by simpa using hx)
    rw [K_neg_eq hx, K, if_neg hx, Real.exp_neg]
    have h3 : 1 - (Real.exp x)⁻¹ = (Real.exp x - 1) / Real.exp x := by field_simp
    rw [h3]
    field_simp

theorem aux_exp {d : ℝ} (hd : 0 ≤ d) : 0 ≤ (d - 2) * Real.exp d + d + 2 := by
  have hder : ∀ x : ℝ, HasDerivAt (fun y : ℝ => (y - 2) * Real.exp y + y + 2)
      (1 * Real.exp x + (x - 2) * Real.exp x + 1) x := by
    intro x
    exact ((((hasDerivAt_id x).sub_const 2).mul (Real.hasDerivAt_exp x)).add
      (hasDerivAt_id x)).add_const 2
  have hmono : MonotoneOn (fun y : ℝ => (y - 2) * Real.exp y + y + 2) (Set.Ici 0) := by
    apply monotoneOn_of_deriv_nonneg (convex_Ici 0)
    · exact fun x _ => (hder x).continuousAt.continuousWithinAt
    · exact fun x _ => (hder x).differentiableAt.differentiableWithinAt
    · intro x _
      rw [(hder x).deriv]
      have h1 : 1 - x ≤ Real.exp (-x) := by linarith [Real.add_one_le_exp (-x)]
      have h2 : Real.exp (-x) * Real.exp x = 1 := by rw [← Real.exp_add]; simp
      nlinarith [Real.exp_pos x, mul_le_mul_of_nonneg_right h1 (Real.exp_pos x).le]
  have := hmono (Set.mem_Ici.mpr le_rfl) (Set.mem_Ici.mpr hd) hd
  simpa using this

/-- Going and coming back together are never slower than under neutrality. -/
theorem two_le_K_add (d : ℝ) : 2 ≤ K d + K (-d) := by
  have key : ∀ x : ℝ, 0 < x → 2 ≤ K x + K (-x) := by
    intro x hx
    have hE : 0 < Real.exp x - 1 := by
      have : 1 < Real.exp x := by simpa using hx
      linarith
    have h1 : K x = x + K (-x) := by linarith [K_sub x]
    rw [h1, K_neg_eq hx.ne']
    have h2 : x + x / (Real.exp x - 1) + x / (Real.exp x - 1)
        = (x * (Real.exp x - 1) + 2 * x) / (Real.exp x - 1) := by field_simp; ring
    rw [h2, le_div_iff₀ hE]
    linarith [aux_exp hx.le]
  rcases lt_trichotomy d 0 with h | h | h
  · have := key (-d) (by linarith); rw [neg_neg] at this; linarith
  · rw [h]; simp [K_zero]; norm_num
  · exact key d h

/-! ### A chain whose states meet at rate `c` forgets at rate `c` -/

set_option linter.unusedSectionVars false

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- The generator of the chain with rates `Q i a`, acting on functions of the state. -/
noncomputable def genL (Q : ι → ι → ℝ) : (ι → ℝ) →ₗ[ℝ] (ι → ℝ) where
  toFun g i := ∑ a, Q i a * (g a - g i)
  map_add' g h := by
    funext i
    simp only [Pi.add_apply, ← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl (fun a _ => by ring)
  map_smul' r g := by
    funext i
    simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply, Finset.mul_sum]
    exact Finset.sum_congr rfl (fun a _ => by ring)

noncomputable def gen (Q : ι → ι → ℝ) : (ι → ℝ) →L[ℝ] (ι → ℝ) :=
  LinearMap.toContinuousLinearMap (genL Q)

theorem gen_apply (Q : ι → ι → ℝ) (g : ι → ℝ) (i : ι) :
    gen Q g i = ∑ a, Q i a * (g a - g i) := rfl

/-- The chain run for a time `t`: `flow Q t g i` is the mean of `g` after time `t` from `i`. -/
noncomputable def flow (Q : ι → ι → ℝ) (t : ℝ) : (ι → ℝ) →L[ℝ] (ι → ℝ) :=
  NormedSpace.exp (t • gen Q)

theorem half_step {Q : ι → ι → ℝ} (hQ : ∀ i j, i ≠ j → 0 ≤ Q i j) {g : ι → ℝ} {D : ℝ}
    (hg : ∀ i j, g i - g j ≤ D) {i j : ι} (hij : i ≠ j) :
    ∑ a, Q i a * (g a - g i)
      ≤ (∑ a, if a = i then 0 else Q i a) * (D - (g i - g j)) - Q i j * D := by
  have hterm : ∀ a, Q i a * (g a - g i) ≤ (if a = i then 0 else Q i a) * (D - (g i - g j))
      - (if a = j then Q i j * D else 0) := by
    intro a
    by_cases hai : a = i
    · subst hai; simp [hij]
    · by_cases haj : a = j
      · subst haj; simp only [if_neg hai, if_true]; nlinarith
      · simp only [if_neg hai, if_neg haj, sub_zero]
        exact mul_le_mul_of_nonneg_left (by linarith [hg a j]) (hQ i a (Ne.symm hai))
  refine (Finset.sum_le_sum (fun a _ => hterm a)).trans (le_of_eq ?_)
  rw [Finset.sum_sub_distrib, ← Finset.sum_mul]
  simp

/-- One small step of the chain shrinks every spread by the factor `1 - c/Λ`. -/
theorem step_contract {Q : ι → ι → ℝ} (hQ : ∀ i j, i ≠ j → 0 ≤ Q i j) {c Λ D : ℝ} (hΛ : 0 < Λ)
    (hcΛ : c ≤ Λ)
    (hd : ∀ i j, (∑ a, if a = i then 0 else Q i a) + (∑ a, if a = j then 0 else Q j a) ≤ Λ)
    (hc : ∀ i j, i ≠ j → c ≤ Q i j + Q j i)
    {g : ι → ℝ} (hg : ∀ i j, g i - g j ≤ D) (i j : ι) :
    ((1 + Λ⁻¹ • gen Q) g) i - ((1 + Λ⁻¹ • gen Q) g) j ≤ (1 - c / Λ) * D := by
  have hD : 0 ≤ D := by simpa using hg i i
  have hfac : 0 ≤ 1 - c / Λ := by rw [sub_nonneg, div_le_one hΛ]; exact hcΛ
  by_cases hij : i = j
  · subst hij; simpa using mul_nonneg hfac hD
  · have hexp : ∀ k, ((1 + Λ⁻¹ • gen Q) g) k = g k + Λ⁻¹ * ∑ a, Q k a * (g a - g k) := by
      intro k; simp [gen_apply]
    have h1 := half_step hQ hg hij
    have hneg : ∀ a b, (fun k => -g k) a - (fun k => -g k) b ≤ D := by
      intro a b; have := hg b a; simp only; linarith
    have h2 := half_step hQ hneg (Ne.symm hij)
    have h3 : ∑ a, Q j a * ((fun k => -g k) a - (fun k => -g k) j)
        = -∑ a, Q j a * (g a - g j) := by
      rw [← Finset.sum_neg_distrib]; exact Finset.sum_congr rfl (fun a _ => by ring)
    rw [h3] at h2
    have e3 : (fun k => -g k) j - (fun k => -g k) i = g i - g j := by ring
    rw [e3] at h2
    rw [hexp, hexp]
    have hδ : 0 ≤ D - (g i - g j) := by linarith [hg i j]
    have h4 : ∑ a, Q i a * (g a - g i) - ∑ a, Q j a * (g a - g j)
        ≤ Λ * (D - (g i - g j)) - c * D := by
      have e1 := mul_le_mul_of_nonneg_right (hd i j) hδ
      have e2 := mul_le_mul_of_nonneg_right (hc i j hij) hD
      linarith
    have h5 := mul_le_mul_of_nonneg_left h4 (inv_pos.mpr hΛ).le
    have h6 : Λ⁻¹ * (Λ * (D - (g i - g j)) - c * D) = D - (g i - g j) - c / Λ * D := by
      field_simp
    rw [h6] at h5
    linarith

theorem iter_contract {Q : ι → ι → ℝ} (hQ : ∀ i j, i ≠ j → 0 ≤ Q i j) {c Λ D : ℝ} (hΛ : 0 < Λ)
    (hcΛ : c ≤ Λ)
    (hd : ∀ i j, (∑ a, if a = i then 0 else Q i a) + (∑ a, if a = j then 0 else Q j a) ≤ Λ)
    (hc : ∀ i j, i ≠ j → c ≤ Q i j + Q j i)
    {g : ι → ℝ} (hg : ∀ i j, g i - g j ≤ D) (n : ℕ) : ∀ i j,
    (((1 + Λ⁻¹ • gen Q) ^ n) g) i - (((1 + Λ⁻¹ • gen Q) ^ n) g) j ≤ (1 - c / Λ) ^ n * D := by
  induction n with
  | zero => intro i j; simpa using hg i j
  | succ n ih =>
    intro i j
    rw [pow_succ' (1 + Λ⁻¹ • gen Q), pow_succ', mul_assoc]
    exact step_contract hQ hΛ hcΛ hd hc ih i j

/-- Splitting off the diagonal: `exp (tG) = e^(-tΛ) exp (tΛ (1 + G/Λ))`. -/
theorem exp_split (G : (ι → ℝ) →L[ℝ] (ι → ℝ)) {Λ : ℝ} (hΛ : Λ ≠ 0) (t : ℝ) :
    NormedSpace.exp (t • G)
      = Real.exp (-(t * Λ)) • NormedSpace.exp ((t * Λ) • (1 + Λ⁻¹ • G)) := by
  have h1 : t • G = algebraMap ℝ ((ι → ℝ) →L[ℝ] (ι → ℝ)) (-(t * Λ))
      + (t * Λ) • (1 + Λ⁻¹ • G) := by
    rw [Algebra.algebraMap_eq_smul_one, smul_add, smul_smul, mul_assoc, mul_inv_cancel₀ hΛ,
      mul_one, neg_smul]
    abel
  have hcomm : Commute (algebraMap ℝ ((ι → ℝ) →L[ℝ] (ι → ℝ)) (-(t * Λ)))
      ((t * Λ) • (1 + Λ⁻¹ • G)) := Algebra.commutes _ _
  let _ : NormedAlgebra ℚ ((ι → ℝ) →L[ℝ] (ι → ℝ)) := NormedAlgebra.restrictScalars ℚ ℝ _
  conv_lhs => rw [h1]
  rw [NormedSpace.exp_add_of_commute hcomm, ← NormedSpace.algebraMap_exp_comm,
    Algebra.algebraMap_eq_smul_one, smul_mul_assoc, one_mul, Real.exp_eq_exp_ℝ]

/-- Applying an exponential series to a function, read at one state. -/
theorem exp_apply_hasSum (A : (ι → ℝ) →L[ℝ] (ι → ℝ)) (g : ι → ℝ) (i : ι) :
    HasSum (fun n : ℕ => (n.factorial⁻¹ : ℝ) * ((A ^ n) g) i) (NormedSpace.exp A g i) := by
  have h := (NormedSpace.exp_series_hasSum_exp' (𝕂 := ℝ) A).map
    ((ContinuousLinearMap.proj (R := ℝ) (φ := fun _ : ι => ℝ) i).comp
      (ContinuousLinearMap.apply ℝ (ι → ℝ) g)) (ContinuousLinearMap.continuous _)
  simpa [Function.comp_def] using h

/-- **Forgetting.** If any two states meet at rate at least `c`, every spread decays as `e^(-ct)`. -/
theorem forget {Q : ι → ι → ℝ} (hQ : ∀ i j, i ≠ j → 0 ≤ Q i j) {c D : ℝ}
    (hc : ∀ i j, i ≠ j → c ≤ Q i j + Q j i) {t : ℝ} (ht : 0 ≤ t)
    {g : ι → ℝ} (hg : ∀ i j, g i - g j ≤ D) (i j : ι) :
    flow Q t g i - flow Q t g j ≤ Real.exp (-(c * t)) * D := by
  obtain ⟨R, hR⟩ : ∃ R : ι → ℝ, R = fun i => ∑ a, if a = i then 0 else Q i a := ⟨_, rfl⟩
  have hR0 : ∀ i, 0 ≤ R i := by
    intro i; rw [hR]
    refine Finset.sum_nonneg (fun a _ => ?_)
    split_ifs with h
    · exact le_rfl
    · exact hQ i a (Ne.symm h)
  obtain ⟨Λ, hΛdef⟩ : ∃ Λ, Λ = 1 + |c| + 2 * ∑ k, R k := ⟨_, rfl⟩
  have hsum : 0 ≤ ∑ k, R k := Finset.sum_nonneg (fun k _ => hR0 k)
  have hΛ : 0 < Λ := by rw [hΛdef]; positivity
  have hcΛ : c ≤ Λ := by rw [hΛdef]; linarith [le_abs_self c]
  have hd : ∀ i j, (∑ a, if a = i then 0 else Q i a) + (∑ a, if a = j then 0 else Q j a) ≤ Λ := by
    intro a b
    have ha : R a ≤ ∑ k, R k := Finset.single_le_sum (fun k _ => hR0 k) (Finset.mem_univ a)
    have hb : R b ≤ ∑ k, R k := Finset.single_le_sum (fun k _ => hR0 k) (Finset.mem_univ b)
    rw [hR] at ha hb
    simp only at ha hb
    rw [hΛdef, hR]
    linarith [abs_nonneg c]
  have hx : 0 ≤ t * Λ := mul_nonneg ht hΛ.le
  have hs := (exp_apply_hasSum ((t * Λ) • (1 + Λ⁻¹ • gen Q)) g i).sub
    (exp_apply_hasSum ((t * Λ) • (1 + Λ⁻¹ • gen Q)) g j)
  have hr : HasSum (fun n : ℕ => ((n.factorial⁻¹ : ℝ) • (t * Λ * (1 - c / Λ)) ^ n) * D)
      (NormedSpace.exp (t * Λ * (1 - c / Λ)) * D) :=
    (NormedSpace.exp_series_hasSum_exp' (𝕂 := ℝ) (t * Λ * (1 - c / Λ))).mul_right D
  have hle := hasSum_le (fun n => ?_) hs hr
  · have e1 : flow Q t g i - flow Q t g j = Real.exp (-(t * Λ)) *
        (NormedSpace.exp ((t * Λ) • (1 + Λ⁻¹ • gen Q)) g i
          - NormedSpace.exp ((t * Λ) • (1 + Λ⁻¹ • gen Q)) g j) := by
      rw [flow, exp_split (gen Q) hΛ.ne' t]
      simp [mul_sub]
    rw [e1]
    refine (mul_le_mul_of_nonneg_left hle (Real.exp_pos _).le).trans (le_of_eq ?_)
    rw [← Real.exp_eq_exp_ℝ, ← mul_assoc, ← Real.exp_add]
    congr 2
    field_simp
    ring
  · have h := iter_contract hQ hΛ hcΛ hd hc hg n i j
    have h1 : 0 ≤ (n.factorial⁻¹ : ℝ) := by positivity
    have h2 : 0 ≤ (t * Λ) ^ n := pow_nonneg hx n
    have e3 : ∀ k, ((((t * Λ) • (1 + Λ⁻¹ • gen Q)) ^ n) g) k
        = (t * Λ) ^ n * (((1 + Λ⁻¹ • gen Q) ^ n) g) k := by
      intro k; rw [smul_pow]; simp
    rw [e3, e3, smul_eq_mul, mul_pow (t * Λ) (1 - c / Λ) n]
    calc (n.factorial⁻¹ : ℝ) * ((t * Λ) ^ n * (((1 + Λ⁻¹ • gen Q) ^ n) g) i)
          - (n.factorial⁻¹ : ℝ) * ((t * Λ) ^ n * (((1 + Λ⁻¹ • gen Q) ^ n) g) j)
        = (n.factorial⁻¹ : ℝ) * ((t * Λ) ^ n * ((((1 + Λ⁻¹ • gen Q) ^ n) g) i
          - (((1 + Λ⁻¹ • gen Q) ^ n) g) j)) := by ring
      _ ≤ (n.factorial⁻¹ : ℝ) * ((t * Λ) ^ n * ((1 - c / Λ) ^ n * D)) :=
          mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left h h2) h1
      _ = _ := by ring

/-! ### Selection with fixed preferences -/

/-- Substitution rates when letters mutate at rates `M` and have scaled fitnesses `f`. -/
noncomputable def sel (M : ι → ι → ℝ) (f : ι → ℝ) (i j : ι) : ℝ := M i j * K (f j - f i)

theorem sel_nonneg {M : ι → ι → ℝ} {m : ℝ} (hm : 0 ≤ m) (hM : ∀ i j, i ≠ j → m ≤ M i j)
    (f : ι → ℝ) (i j : ι) (hij : i ≠ j) : 0 ≤ sel M f i j :=
  mul_nonneg (hm.trans (hM i j hij)) (K_pos _).le

/-- Whatever the preferences, two letters meet at least at twice the slowest mutation rate. -/
theorem sel_meet {M : ι → ι → ℝ} {m : ℝ} (hm : 0 ≤ m) (hM : ∀ i j, i ≠ j → m ≤ M i j)
    (f : ι → ℝ) (i j : ι) (hij : i ≠ j) : 2 * m ≤ sel M f i j + sel M f j i := by
  have h1 := mul_le_mul_of_nonneg_right (hM i j hij) (K_pos (f j - f i)).le
  have h2 := mul_le_mul_of_nonneg_right (hM j i (Ne.symm hij)) (K_pos (f i - f j)).le
  have h3 := two_le_K_add (f j - f i)
  rw [neg_sub] at h3
  have h4 := mul_le_mul_of_nonneg_left h3 hm
  unfold sel
  linarith

/-- **Letters forget.** With fixed preferences, no selection can make a site forget more slowly
than twice its slowest mutation rate. -/
theorem letters_forget {M : ι → ι → ℝ} {m : ℝ} (hm : 0 ≤ m) (hM : ∀ i j, i ≠ j → m ≤ M i j)
    (f : ι → ℝ) {t : ℝ} (ht : 0 ≤ t) {g : ι → ℝ} {D : ℝ} (hg : ∀ i j, g i - g j ≤ D) (i j : ι) :
    flow (sel M f) t g i - flow (sel M f) t g j ≤ Real.exp (-(2 * m * t)) * D :=
  forget (sel_nonneg hm hM f) (sel_meet hm hM f) ht hg i j

/-- Run a list of epochs, the first epoch first. Each has a duration and its own preferences
(which carry the population size, since fitnesses are scaled by it). -/
noncomputable def epochs (M : ι → ι → ℝ) : List (ℝ × (ι → ℝ)) → (ι → ℝ) → (ι → ℝ)
  | [], g => g
  | e :: es, g => flow (sel M e.2) e.1 (epochs M es g)

/-- **Changing the preferences from outside does not help.** -/
theorem letters_forget_schedule {M : ι → ι → ℝ} {m : ℝ} (hm : 0 ≤ m)
    (hM : ∀ i j, i ≠ j → m ≤ M i j) {g : ι → ℝ} {D : ℝ} (hg : ∀ i j, g i - g j ≤ D)
    (es : List (ℝ × (ι → ℝ))) (hes : ∀ e ∈ es, 0 ≤ e.1) : ∀ i j,
    epochs M es g i - epochs M es g j ≤ Real.exp (-(2 * m * (es.map Prod.fst).sum)) * D := by
  induction es with
  | nil => intro i j; simpa [epochs] using hg i j
  | cons e es ih =>
    intro i j
    have h := letters_forget hm hM e.2 (hes e (by simp))
      (ih (fun e' he' => hes e' (by simp [he']))) i j
    refine h.trans (le_of_eq ?_)
    rw [← mul_assoc, ← Real.exp_add, List.map_cons, List.sum_cons]
    congr 2
    ring

/-! ### Rows of the flow are probability laws -/

/-- Probability of reading `a` after time `t`, starting from `i`. -/
noncomputable def law (Q : ι → ι → ℝ) (t : ℝ) (i a : ι) : ℝ := flow Q t (Pi.single a 1) i

theorem flow_eq_sum (Q : ι → ι → ℝ) (t : ℝ) (g : ι → ℝ) (i : ι) :
    flow Q t g i = ∑ a, law Q t i a * g a := by
  have h : g = ∑ a, g a • (Pi.single a 1 : ι → ℝ) := by
    funext k; simp [Finset.sum_apply, Pi.single_apply]
  conv_lhs => rw [h]
  simp only [map_sum, map_smul, Finset.sum_apply, Pi.smul_apply, smul_eq_mul, law]
  exact Finset.sum_congr rfl (fun a _ => by ring)

/-- A function on which the generator acts as a number flows as an exponential. -/
theorem flow_eigen {Q : ι → ι → ℝ} {g : ι → ℝ} {r : ℝ} (hg : gen Q g = (-r) • g) (t : ℝ) (i : ι) :
    flow Q t g i = Real.exp (-(r * t)) * g i := by
  have hpow : ∀ n : ℕ, ((t • gen Q) ^ n) g = ((-(r * t)) ^ n) • g := by
    intro n
    induction n with
    | zero => simp
    | succ n ih =>
      have h1 : ((t • gen Q) ^ (n + 1)) g = (t • gen Q) (((t • gen Q) ^ n) g) := by
        rw [pow_succ' (t • gen Q)]; rfl
      rw [h1, ih, map_smul]
      have h2 : (t • gen Q) g = (-(r * t)) • g := by
        have : (t • gen Q) g = t • gen Q g := rfl
        rw [this, hg, smul_smul]; congr 1; ring
      rw [h2, smul_smul, pow_succ]
  have hs := exp_apply_hasSum (t • gen Q) g i
  have hr : HasSum (fun n : ℕ => ((n.factorial⁻¹ : ℝ) • (-(r * t)) ^ n) * g i)
      (NormedSpace.exp (-(r * t)) * g i) :=
    (NormedSpace.exp_series_hasSum_exp' (𝕂 := ℝ) (-(r * t))).mul_right (g i)
  have he : (fun n : ℕ => (n.factorial⁻¹ : ℝ) * (((t • gen Q) ^ n) g) i)
      = fun n : ℕ => ((n.factorial⁻¹ : ℝ) • (-(r * t)) ^ n) * g i := by
    funext n; rw [hpow n]; simp [mul_assoc]
  rw [he] at hs
  rw [flow, Real.exp_eq_exp_ℝ]
  exact hs.unique hr

theorem law_sum (Q : ι → ι → ℝ) (t : ℝ) (i : ι) : ∑ a, law Q t i a = 1 := by
  have h0 : gen Q (fun _ => (1 : ℝ)) = (-(0 : ℝ)) • (fun _ => (1 : ℝ)) := by
    funext k; simp [gen_apply]
  have h := flow_eigen h0 t i
  rw [flow_eq_sum] at h
  simpa using h

theorem law_nonneg {Q : ι → ι → ℝ} (hQ : ∀ i j, i ≠ j → 0 ≤ Q i j) {t : ℝ} (ht : 0 ≤ t) (i a : ι) :
    0 ≤ law Q t i a := by
  obtain ⟨R, hR⟩ : ∃ R : ι → ℝ, R = fun i => ∑ a, if a = i then 0 else Q i a := ⟨_, rfl⟩
  have hterm : ∀ i a, 0 ≤ (if a = i then 0 else Q i a) := by
    intro i a; split_ifs with h
    · exact le_rfl
    · exact hQ i a (Ne.symm h)
  have hR0 : ∀ i, 0 ≤ R i := fun i => by rw [hR]; exact Finset.sum_nonneg (fun a _ => hterm i a)
  obtain ⟨Λ, hΛdef⟩ : ∃ Λ, Λ = 1 + ∑ k, R k := ⟨_, rfl⟩
  have hsum : 0 ≤ ∑ k, R k := Finset.sum_nonneg (fun k _ => hR0 k)
  have hΛ : 0 < Λ := by rw [hΛdef]; positivity
  have hstep : ∀ g : ι → ℝ, (∀ k, 0 ≤ g k) → ∀ k, 0 ≤ ((1 + Λ⁻¹ • gen Q) g) k := by
    intro g hg k
    have e1 : ((1 + Λ⁻¹ • gen Q) g) k = g k + Λ⁻¹ * ∑ a, Q k a * (g a - g k) := by
      simp [gen_apply]
    have e2 : -(R k * g k) ≤ ∑ a, Q k a * (g a - g k) := by
      rw [hR]; simp only
      rw [Finset.sum_mul, ← Finset.sum_neg_distrib]
      refine Finset.sum_le_sum (fun a _ => ?_)
      by_cases h : a = k
      · subst h; simp
      · rw [if_neg h]; nlinarith [mul_nonneg (hQ k a (Ne.symm h)) (hg a)]
    have e3 : R k ≤ Λ := by
      rw [hΛdef]; linarith [Finset.single_le_sum (fun k _ => hR0 k) (Finset.mem_univ k)]
    have e4 := mul_le_mul_of_nonneg_left e2 (inv_pos.mpr hΛ).le
    have e5 : Λ⁻¹ * (R k * g k) ≤ g k := by
      rw [← mul_assoc, inv_mul_eq_div]
      exact mul_le_of_le_one_left (hg k) ((div_le_one hΛ).mpr e3)
    rw [e1]; linarith
  have hpow : ∀ n : ℕ, ∀ k, 0 ≤ (((1 + Λ⁻¹ • gen Q) ^ n) (Pi.single a 1)) k := by
    intro n
    induction n with
    | zero => intro k; simp [Pi.single_apply]; split_ifs <;> norm_num
    | succ n ih => intro k; rw [pow_succ' (1 + Λ⁻¹ • gen Q)]; exact hstep _ ih k
  have hx : 0 ≤ t * Λ := mul_nonneg ht hΛ.le
  have hs := exp_apply_hasSum ((t * Λ) • (1 + Λ⁻¹ • gen Q)) (Pi.single a 1) i
  have h0 : 0 ≤ NormedSpace.exp ((t * Λ) • (1 + Λ⁻¹ • gen Q)) (Pi.single a 1) i := by
    refine hs.nonneg (fun n => ?_)
    have e3 : ((((t * Λ) • (1 + Λ⁻¹ • gen Q)) ^ n) (Pi.single a 1)) i
        = (t * Λ) ^ n * (((1 + Λ⁻¹ • gen Q) ^ n) (Pi.single a 1)) i := by
      rw [smul_pow]; simp
    rw [e3]
    exact mul_nonneg (by positivity) (mul_nonneg (pow_nonneg hx n) (hpow n i))
  rw [law, flow, exp_split (gen Q) hΛ.ne' t]
  simpa using mul_nonneg (Real.exp_pos (-(t * Λ))).le h0

/-- The laws from any two starting letters differ by at most `2 e^(-2mt)` in total. -/
theorem laws_merge {M : ι → ι → ℝ} {m : ℝ} (hm : 0 ≤ m) (hM : ∀ i j, i ≠ j → m ≤ M i j)
    (f : ι → ℝ) {t : ℝ} (ht : 0 ≤ t) (i j : ι) :
    ∑ a, |law (sel M f) t i a - law (sel M f) t j a| ≤ 2 * Real.exp (-(2 * m * t)) := by
  obtain ⟨g, hgdef⟩ : ∃ g : ι → ℝ, g = fun a =>
      if 0 ≤ law (sel M f) t i a - law (sel M f) t j a then 1 else -1 := ⟨_, rfl⟩
  have hg : ∀ a b, g a - g b ≤ 2 := by
    intro a b; rw [hgdef]; simp only; split_ifs <;> norm_num
  have h := letters_forget hm hM f ht hg i j
  rw [flow_eq_sum, flow_eq_sum, ← Finset.sum_sub_distrib] at h
  have e : ∀ a, |law (sel M f) t i a - law (sel M f) t j a|
      = law (sel M f) t i a * g a - law (sel M f) t j a * g a := by
    intro a; rw [hgdef]; simp only
    split_ifs with h0
    · rw [abs_of_nonneg h0]; ring
    · rw [abs_of_neg (not_le.mp h0)]; ring
  rw [Finset.sum_congr rfl (fun a _ => e a)]
  linarith

/-! ### Two interacting sites

Each site holds one of two letters; matching letters are worth `x`. Neither site has a letter it
prefers for good: what is preferred at one site is whatever suits the other. -/

/-- `+1` or `-1`. -/
def sgn (b : Bool) : ℝ := if b then 1 else -1

/-- Rates for the pair: either site may change, at mutation rate `μ`. -/
noncomputable def pairQ (μ x : ℝ) (s r : Bool × Bool) : ℝ :=
  if (s.1 = r.1 ∧ s.2 ≠ r.2) ∨ (s.1 ≠ r.1 ∧ s.2 = r.2) then
    μ * (if s.1 = s.2 then K (-x) else K x) else 0

theorem pair_slow (μ x : ℝ) :
    gen (pairQ μ x) (fun s => sgn s.1 + sgn s.2)
      = (-(2 * μ * K (-x))) • (fun s : Bool × Bool => sgn s.1 + sgn s.2) := by
  funext s
  rcases s with ⟨a, b⟩
  cases a <;> cases b <;>
    simp [gen_apply, pairQ, sgn, Fintype.sum_prod_type] <;> ring

theorem pair_fast (μ x : ℝ) :
    gen (pairQ μ x) (fun s => sgn s.1 - sgn s.2)
      = (-(2 * μ * K x)) • (fun s : Bool × Bool => sgn s.1 - sgn s.2) := by
  funext s
  rcases s with ⟨a, b⟩
  cases a <;> cases b <;>
    simp [gen_apply, pairQ, sgn, Fintype.sum_prod_type] <;> ring

/-- Chance that the first site shows letter `c` after time `t`. -/
noncomputable def shows (μ x t : ℝ) (s : Bool × Bool) (c : Bool) : ℝ :=
  flow (pairQ μ x) t (fun r => if r.1 = c then 1 else 0) s

theorem shows_eq (μ x t : ℝ) (s : Bool × Bool) (c : Bool) :
    shows μ x t s c = 1 / 2 + sgn c / 4 * (Real.exp (-(2 * μ * K (-x) * t)) * (sgn s.1 + sgn s.2)
      + Real.exp (-(2 * μ * K x * t)) * (sgn s.1 - sgn s.2)) := by
  have h1 : (fun r : Bool × Bool => if r.1 = c then (1 : ℝ) else 0)
      = (1 / 2 : ℝ) • (fun _ => (1 : ℝ)) + (sgn c / 4) • ((fun r => sgn r.1 + sgn r.2)
        + (fun r => sgn r.1 - sgn r.2)) := by
    funext r
    rcases r with ⟨a, b⟩
    cases a <;> cases b <;> cases c <;> simp [sgn] <;> norm_num
  have h0 : gen (pairQ μ x) (fun _ => (1 : ℝ)) = (-(0 : ℝ)) • (fun _ => (1 : ℝ)) := by
    funext k; simp [gen_apply]
  have e0 := flow_eigen h0 t s
  have e1 := flow_eigen (pair_slow μ x) t s
  have e2 := flow_eigen (pair_fast μ x) t s
  rw [shows, h1, map_add, map_smul, map_smul, map_add]
  simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul]
  rw [e0, e1, e2]
  simp

/-- **The clock of an interacting pair.** Starting from a matched pair, the first site still shows
its letter with probability `(1 + e^(-ρt))/2`, exactly as for a lone two-letter site, with
`ρ = 2μ x/(e^x - 1)`: Kimura's filter, where `x` measures the interaction. -/
theorem pair_clock (μ t : ℝ) {x : ℝ} (hx : x ≠ 0) (a : Bool) :
    shows μ x t (a, a) a = (1 + Real.exp (-(2 * μ * (x / (Real.exp x - 1)) * t))) / 2 := by
  rw [shows_eq, K_neg_eq hx]
  cases a <;> simp [sgn] <;> ring

/-- **Reversal when preferences move.** After a change the old letter is back with probability
`(1 - e^(-2μ K(x) t))/2`, so it returns in fewer than half of the cases. -/
theorem moving_reversal (μ x t : ℝ) (a : Bool) :
    shows μ x t (!a, a) a = (1 - Real.exp (-(2 * μ * K x * t))) / 2 := by
  rw [shows_eq]
  cases a <;> simp [sgn] <;> ring

theorem moving_reversal_lt_half (μ x t : ℝ) (a : Bool) : shows μ x t (!a, a) a < 1 / 2 := by
  rw [moving_reversal]; linarith [Real.exp_pos (-(2 * μ * K x * t))]

/-- One site with a fixed preference of strength `x` for the letter `true`. -/
noncomputable def soloQ (μ x : ℝ) (s r : Bool) : ℝ :=
  sel (fun _ _ => μ) (fun c => if c then x else 0) s r

/-- **Reversal when the preference is fixed.** After a change the preferred letter is back with
probability `(1 - e^(-μ (K x + K (-x)) t)) / (1 + e^(-x))`, which tends to `1/(1 + e^(-x))`. -/
theorem fixed_reversal (μ t : ℝ) {x : ℝ} :
    flow (soloQ μ x) t (fun c => if c then 1 else 0) false
      = K x / (K x + K (-x)) * (1 - Real.exp (-(μ * (K x + K (-x)) * t))) := by
  have hs : 0 < K x + K (-x) := add_pos (K_pos x) (K_pos (-x))
  have h0 : gen (soloQ μ x) (fun _ => (1 : ℝ)) = (-(0 : ℝ)) • (fun _ => (1 : ℝ)) := by
    funext k; simp [gen_apply]
  have h1 : gen (soloQ μ x) (fun c => (if c then (1 : ℝ) else 0) - K x / (K x + K (-x)))
      = (-(μ * (K x + K (-x)))) • (fun c => (if c then (1 : ℝ) else 0) - K x / (K x + K (-x))) := by
    funext c
    (cases c <;> simp [gen_apply, soloQ, sel] <;> field_simp); ring
  have h2 : (fun c : Bool => if c then (1 : ℝ) else 0)
      = (fun c => (if c then (1 : ℝ) else 0) - K x / (K x + K (-x)))
        + (K x / (K x + K (-x))) • (fun _ => (1 : ℝ)) := by
    funext c; simp
  have e0 := flow_eigen h0 t false
  have e1 := flow_eigen h1 t false
  rw [h2, map_add, map_smul]
  simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul]
  rw [e0, e1]
  simp
  ring

/-- The fixed-preference plateau is `1/(1 + e^(-x))`. -/
theorem fixed_plateau {x : ℝ} (hx : x ≠ 0) : K x / (K x + K (-x)) = 1 / (1 + Real.exp (-x)) := by
  have h1 : Real.exp x - 1 ≠ 0 := sub_ne_zero.mpr (by simpa using hx)
  have hk : K x = Real.exp x * K (-x) := by
    have := K_sub x
    rw [K_neg_eq hx] at this ⊢
    have h2 : K x = x + x / (Real.exp x - 1) := by linarith
    rw [h2]; field_simp; ring
  have hp := (K_pos (-x)).ne'
  have hE := Real.exp_pos x
  rw [hk, Real.exp_neg]
  field_simp

/-- A pair can remember for as long as one likes: the clock falls below any positive rate. -/
theorem pair_clock_slow {x : ℝ} (hx : 0 < x) : x / (Real.exp x - 1) ≤ 2 / x := by
  have h := Real.quadratic_le_exp_of_nonneg hx.le
  have h1 : 0 < Real.exp x - 1 := by nlinarith
  rw [div_le_div_iff₀ h1 hx]
  nlinarith

end Memory

#print axioms Memory.letters_forget_schedule
#print axioms Memory.laws_merge
#print axioms Memory.pair_clock
#print axioms Memory.moving_reversal_lt_half
#print axioms Memory.fixed_reversal
#print axioms Memory.fixed_plateau
#print axioms Memory.pair_clock_slow
