/-
  NoisyReader.lean   (fourth file; imports ReadingCeiling)

  "Ink times parchment", made exact: a Gaussian coordinate read through noise.

  `u = ρ t` is turnover, `F = exp (-u)` is retention, and `C = 1 + s`, where `s` is the
  readout noise relative to the coordinate's own variance. The per-site kernel is

      h (u) = u / (C · exp (2u) - 1).

    §1  if `C (1 - 2u*) = exp (-2u*)`, then `u*` is the optimum and the peak is `1/2 - u*`
    §2  for every `s > 0` such an optimum exists, with `0 < u* < 1/2`:
        the best retention lies strictly between `exp (-1/2)` and 1
    §3  more noise moves it toward `1/2`, and `1/2 - u* ≤ 1 / (2C)`
    §4  the exact information of the noisy coordinate is at most `(τ/t)² (1 - 2u*)² / 2`,
        for every rate and every branch length
    §5  the recurrent-capacity curve is the same generator times a bounded factor

  Only `1 + x ≤ eˣ` is used in §1 and §3.
  Axioms: propext, Classical.choice, Quot.sound.
-/
import ReadingCeiling
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

namespace NoisyReader

/-- Per-site kernel: turnover `u` read through noise, `C = 1 + s`. -/
noncomputable def kern (C u : ℝ) : ℝ := u / (C * Real.exp (2 * u) - 1)

/-- The balance point of ink and parchment. -/
def Balanced (C u : ℝ) : Prop := C * (1 - 2 * u) = Real.exp (-(2 * u))

theorem denom_pos {C u : ℝ} (hC : 1 < C) (hu : 0 ≤ u) : 0 < C * Real.exp (2 * u) - 1 := by
  have h : 1 ≤ Real.exp (2 * u) := Real.one_le_exp (by linarith)
  nlinarith

theorem balanced_mul {C u : ℝ} (h : Balanced C u) :
    C * Real.exp (2 * u) * (1 - 2 * u) = 1 := by
  have h2 : Real.exp (-(2 * u)) * Real.exp (2 * u) = 1 := by rw [← Real.exp_add]; simp
  unfold Balanced at h
  calc C * Real.exp (2 * u) * (1 - 2 * u) = (C * (1 - 2 * u)) * Real.exp (2 * u) := by ring
    _ = 1 := by rw [h, h2]

/-! ## §1  The optimum and its value -/

/-- The peak value is `1/2 - u*`: one number gives both the best site and the ceiling. -/
theorem kern_at {C u : ℝ} (hC : 1 < C) (hu : 0 < u) (h : Balanced C u) :
    kern C u = 1 / 2 - u := by
  have hd := denom_pos hC hu.le
  have hb := balanced_mul h
  unfold kern
  rw [div_eq_iff hd.ne']
  nlinarith

/-- **No turnover does better.** One use of `1 + x ≤ eˣ`. -/
theorem kern_le {C us u : ℝ} (hC : 1 < C) (h : Balanced C us) (hu : 0 ≤ u) :
    kern C u ≤ 1 / 2 - us := by
  have hd := denom_pos hC hu
  have hb := balanced_mul h
  have hE : 0 < Real.exp (2 * us) := Real.exp_pos _
  have hhalf : 0 < 1 - 2 * us := by
    by_contra hcon
    have : C * Real.exp (2 * us) * (1 - 2 * us) ≤ 0 :=
      mul_nonpos_of_nonneg_of_nonpos (by positivity) (by linarith)
    linarith
  have htan : Real.exp (2 * us) * (1 + 2 * (u - us)) ≤ Real.exp (2 * u) := by
    have h1 := Real.add_one_le_exp (2 * (u - us))
    have h2 : Real.exp (2 * u) = Real.exp (2 * us) * Real.exp (2 * (u - us)) := by
      rw [← Real.exp_add]; ring_nf
    rw [h2]
    exact mul_le_mul_of_nonneg_left (by linarith) hE.le
  have hlow : 2 * (C * Real.exp (2 * us)) * u ≤ C * Real.exp (2 * u) - 1 := by
    have h3 := mul_le_mul_of_nonneg_left htan (by linarith : (0 : ℝ) ≤ C)
    nlinarith
  unfold kern
  rw [div_le_iff₀ hd]
  have h4 := mul_le_mul_of_nonneg_left hlow hhalf.le
  have h5 : (1 - 2 * us) * (2 * (C * Real.exp (2 * us)) * u) = 2 * u := by
    calc (1 - 2 * us) * (2 * (C * Real.exp (2 * us)) * u)
        = 2 * u * (C * Real.exp (2 * us) * (1 - 2 * us)) := by ring
      _ = 2 * u := by rw [hb, mul_one]
  rw [h5] at h4
  linarith

/-! ## §2  An interior optimum always exists when the reader is noisy -/

theorem exists_balanced {C : ℝ} (hC : 1 < C) : ∃ u, 0 < u ∧ u < 1 / 2 ∧ Balanced C u := by
  have hcont : ContinuousOn (fun u : ℝ => Real.exp (-(2 * u)) - C * (1 - 2 * u))
      (Set.Icc 0 (1 / 2)) := by
    apply Continuous.continuousOn
    exact (Real.continuous_exp.comp (continuous_const.mul continuous_id).neg).sub
      (continuous_const.mul (continuous_const.sub (continuous_const.mul continuous_id)))
  have h0 : Real.exp (-(2 * (0 : ℝ))) - C * (1 - 2 * 0) < 0 := by simp; linarith
  have h1 : 0 < Real.exp (-(2 * (1 / 2 : ℝ))) - C * (1 - 2 * (1 / 2)) := by
    have := Real.exp_pos (-(2 * (1 / 2 : ℝ)))
    linarith
  obtain ⟨u, hu, hval⟩ := intermediate_value_Icc (by norm_num : (0 : ℝ) ≤ 1 / 2) hcont
    ⟨h0.le, h1.le⟩
  have hval' : Real.exp (-(2 * u)) - C * (1 - 2 * u) = 0 := hval
  refine ⟨u, lt_of_le_of_ne hu.1 ?_, lt_of_le_of_ne hu.2 ?_, ?_⟩
  · rintro rfl; linarith
  · rintro rfl; linarith
  · unfold Balanced; linarith

/-- **The best retention of a noisy reader lies strictly between `e^(-1/2)` and 1.** -/
theorem best_retention {C : ℝ} (hC : 1 < C) :
    ∃ u, Balanced C u ∧ Real.exp (-(1 / 2)) < Real.exp (-u) ∧ Real.exp (-u) < 1
      ∧ ∀ v, 0 ≤ v → kern C v ≤ kern C u := by
  obtain ⟨u, h0, h1, hb⟩ := exists_balanced hC
  refine ⟨u, hb, Real.exp_lt_exp.mpr (by linarith), ?_, fun v hv => ?_⟩
  · rw [Real.exp_lt_one_iff]; linarith
  · rw [kern_at hC h0 hb]; exact kern_le hC hb hv

/-! ## §3  Where noise pushes the optimum -/

/-- **More noise, more turnover.** -/
theorem balanced_mono {C D u v : ℝ} (hC : 1 < C) (hCD : C < D) (hv : 0 < v)
    (hb : Balanced C u) (hd : Balanced D v) : u < v := by
  by_contra hcon
  have hle : v ≤ u := not_lt.mp hcon
  have h1 := balanced_mul hb
  have h2 := balanced_mul hd
  have hEu : 0 < Real.exp (2 * u) := Real.exp_pos _
  have hEv : 0 < Real.exp (2 * v) := Real.exp_pos _
  have hv2 : 0 < 1 - 2 * v := by
    by_contra h
    have : D * Real.exp (2 * v) * (1 - 2 * v) ≤ 0 :=
      mul_nonpos_of_nonneg_of_nonpos (by nlinarith) (by linarith)
    linarith
  have htan : Real.exp (2 * u) * (1 - 2 * (u - v)) ≤ Real.exp (2 * v) := by
    have h3 := Real.add_one_le_exp (2 * (v - u))
    have h4 : Real.exp (2 * v) = Real.exp (2 * u) * Real.exp (2 * (v - u)) := by
      rw [← Real.exp_add]; ring_nf
    rw [h4]; exact mul_le_mul_of_nonneg_left (by linarith) hEu.le
  have hg : Real.exp (2 * u) * (1 - 2 * u) ≤ Real.exp (2 * v) * (1 - 2 * v) := by
    have h5 := mul_le_mul_of_nonneg_right htan hv2.le
    have h6 : 0 ≤ Real.exp (2 * u) * (4 * v * (u - v)) :=
      mul_nonneg hEu.le (mul_nonneg (by linarith) (by linarith))
    nlinarith
  have hpos : 0 < Real.exp (2 * v) * (1 - 2 * v) := mul_pos hEv hv2
  have h7 : C * (Real.exp (2 * u) * (1 - 2 * u)) ≤ C * (Real.exp (2 * v) * (1 - 2 * v)) :=
    mul_le_mul_of_nonneg_left hg (by linarith)
  have h8 : C * (Real.exp (2 * v) * (1 - 2 * v)) < D * (Real.exp (2 * v) * (1 - 2 * v)) :=
    mul_lt_mul_of_pos_right hCD hpos
  nlinarith

/-- **The noise-dominated limit is `u = 1/2`, that is `F = e^(-1/2)`,** with an explicit gap. -/
theorem gap_le {C u : ℝ} (hC : 1 < C) (hu : 0 < u) (hb : Balanced C u) :
    1 / 2 - u ≤ 1 / (2 * C) := by
  have h1 : Real.exp (-(2 * u)) ≤ 1 := by rw [Real.exp_le_one_iff]; linarith
  unfold Balanced at hb
  rw [le_div_iff₀ (by linarith)]
  nlinarith

/-! ## §4  The ceiling of a noisy Gaussian coordinate -/

/-- Exact information with readout noise `s` added to every contrast's variance. -/
noncomputable def noisyInfo (a φ s : ℝ) : ℝ :=
  ReadingCeiling.gaussKL (1 + a - 2 * (a * φ) + s) (1 - a + s)
    + ReadingCeiling.gaussKL (1 - a + s) (1 + a - 2 * (a * φ) + s)

/-- **The noise tax.** At every rate and every branch length, a Gaussian coordinate read
through noise `s` carries at most `(τ/t)² (1 - 2u*)² / 2`. The clean ceiling is `u* = 0`. -/
theorem noisy_ceiling {ρ t τ s us : ℝ} (hρ : 0 < ρ) (ht : 0 < t) (hτ : 0 ≤ τ) (hs : 0 < s)
    (hb : Balanced (1 + s) us) :
    noisyInfo (Real.exp (-(2 * ρ * t))) (Real.exp (-(ρ * τ))) s
      ≤ (τ / t) ^ 2 * (1 - 2 * us) ^ 2 / 2 := by
  obtain ⟨a, ha⟩ : ∃ a, a = Real.exp (-(2 * ρ * t)) := ⟨_, rfl⟩
  obtain ⟨φ, hφ⟩ : ∃ φ, φ = Real.exp (-(ρ * τ)) := ⟨_, rfl⟩
  have ha0 : 0 < a := by rw [ha]; exact Real.exp_pos _
  have ha1 : a < 1 := by rw [ha]; exact ReadingCeiling.sister_lt_one hρ ht
  have hφ1 : φ ≤ 1 := by rw [hφ]; exact ReadingCeiling.branch_le_one hρ hτ
  have hφτ : 1 - φ ≤ ρ * τ := by
    have := Real.add_one_le_exp (-(ρ * τ)); rw [hφ]; linarith
  have he : 0 ≤ a * (1 - φ) := mul_nonneg ha0.le (by linarith)
  have hw : 0 < 1 - a + s := by linarith
  have hvw : 1 - a + s ≤ 1 + a - 2 * (a * φ) + s := by nlinarith
  have hv : 0 < 1 + a - 2 * (a * φ) + s := by linarith
  rw [← ha, ← hφ]
  unfold noisyInfo
  rw [ReadingCeiling.gaussKL_pair hv hw]
  have hnum : (1 + a - 2 * (a * φ) + s - (1 - a + s)) ^ 2 = 4 * (a * (1 - φ)) ^ 2 := by ring
  rw [hnum]
  have hu0 : 0 ≤ ρ * t := (mul_pos hρ ht).le
  have hk := kern_le (C := 1 + s) (u := ρ * t) (by linarith) hb hu0
  have hkern : kern (1 + s) (ρ * t) = a * (ρ * t) / (1 - a + s) := by
    have hE : a * Real.exp (2 * (ρ * t)) = 1 := by
      rw [ha, ← Real.exp_add]; ring_nf; simp
    have hdpos := denom_pos (C := 1 + s) (u := ρ * t) (by linarith) hu0
    unfold kern
    rw [div_eq_div_iff hdpos.ne' hw.ne']
    linear_combination (-(ρ * t) * (1 + s)) * hE
  have hk0 : 0 ≤ kern (1 + s) (ρ * t) := by
    rw [hkern]; exact div_nonneg (mul_nonneg ha0.le hu0) hw.le
  have hsig : a * (1 - φ) / (1 - a + s) ≤ (τ / t) * kern (1 + s) (ρ * t) := by
    rw [hkern]
    have : (τ / t) * (a * (ρ * t) / (1 - a + s)) = a * (ρ * τ) / (1 - a + s) := by field_simp
    rw [this]
    exact div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_left hφτ ha0.le) hw.le
  have hτt : 0 ≤ τ / t := div_nonneg hτ ht.le
  have hsig2 : a * (1 - φ) / (1 - a + s) ≤ (τ / t) * (1 / 2 - us) :=
    hsig.trans (mul_le_mul_of_nonneg_left hk hτt)
  have hsig0 : 0 ≤ a * (1 - φ) / (1 - a + s) := div_nonneg he hw.le
  calc 4 * (a * (1 - φ)) ^ 2 / (2 * (1 + a - 2 * (a * φ) + s) * (1 - a + s))
      ≤ 4 * (a * (1 - φ)) ^ 2 / (2 * (1 - a + s) * (1 - a + s)) := by
        apply div_le_div_of_nonneg_left (by positivity) (by positivity)
        exact mul_le_mul_of_nonneg_right (by linarith) hw.le
    _ = 2 * (a * (1 - φ) / (1 - a + s)) ^ 2 := by field_simp; ring
    _ ≤ 2 * ((τ / t) * (1 / 2 - us)) ^ 2 := by
        have := mul_self_le_mul_self hsig0 hsig2
        nlinarith
    _ = (τ / t) ^ 2 * (1 - 2 * us) ^ 2 / 2 := by ring

/-! ## §5  The recurrent-capacity curve -/

/-- With `v = -log (1 - J²)`, the capacity `(1 - J)^p · v` is exactly `v e^(-p v)` divided by
`(1 + J)^p`, a factor between 1 and `2^p`. -/
theorem recurrent_is_generator {J : ℝ} (hJ0 : 0 < J) (hJ1 : J < 1) (p : ℕ) :
    (1 - J) ^ p * (-Real.log (1 - J ^ 2))
      = (-Real.log (1 - J ^ 2)) * Real.exp (-(p * (-Real.log (1 - J ^ 2)))) / (1 + J) ^ p := by
  have h1 : 0 < 1 - J ^ 2 := by nlinarith
  have h2 : 0 < 1 + J := by linarith
  have h3 : Real.exp (-(p * (-Real.log (1 - J ^ 2)))) = (1 - J ^ 2) ^ p := by
    rw [show -((p : ℝ) * (-Real.log (1 - J ^ 2))) = p * Real.log (1 - J ^ 2) by ring,
      Real.exp_nat_mul, Real.exp_log h1]
  have h4 : (1 - J ^ 2) ^ p = (1 - J) ^ p * (1 + J) ^ p := by rw [← mul_pow]; ring
  rw [h3, h4]
  have h5 : (1 + J) ^ p ≠ 0 := (pow_pos h2 p).ne'
  field_simp

end NoisyReader

#print axioms NoisyReader.best_retention
#print axioms NoisyReader.balanced_mono
#print axioms NoisyReader.gap_le
#print axioms NoisyReader.noisy_ceiling
#print axioms NoisyReader.recurrent_is_generator
