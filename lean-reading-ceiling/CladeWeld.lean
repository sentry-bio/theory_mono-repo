/-
  CladeWeld.lean   (fifth file; imports ReadingCeiling and RoomReadingBranching)

  Reading and Branching joined.
    §1  averaging a clade is reading its root through noise  s = (1 - c²) / (n c²)
    §2  a branching clade keeps a residual noise however deep it is:
        1 + s = (b - 1) / (b - e^y),   y = 2 ρ h,   h the time between branchings
    §3  so a clade of unlimited age reads no better than ONE tip placed h/(b-1)
        below its root, and at least that residual survives at every age

  Axioms: propext, Classical.choice, Quot.sound.
-/
import ReadingCeiling
import RoomReadingBranching
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

namespace CladeWeld

/-- **The weld.** Change inside a clade is readout noise on the clade's root. -/
theorem tieClade_eq_noisy {a φ c n : ℝ} (hc : 0 < c) (hn : 0 < n) (ha1 : a < 1) (hc1 : c ≤ 1) :
    ReadingCeiling.tieClade a φ c n = RRB.tieNoisy a φ ((1 - c ^ 2) / (n * c ^ 2)) := by
  have hc2 : 0 < c ^ 2 := pow_pos hc 2
  have h1 : 0 ≤ 1 - c ^ 2 := by nlinarith
  have hd1 : 0 < c ^ 2 * (1 - a) + (1 - c ^ 2) / n :=
    add_pos_of_pos_of_nonneg (mul_pos hc2 (by linarith)) (div_nonneg h1 hn.le)
  have hd2 : 0 < 1 - a + (1 - c ^ 2) / (n * c ^ 2) :=
    add_pos_of_pos_of_nonneg (by linarith) (div_nonneg h1 (mul_pos hn hc2).le)
  unfold ReadingCeiling.tieClade RRB.tieNoisy
  rw [div_eq_div_iff hd1.ne' hd2.ne']
  field_simp

/-- Residual noise of a branching clade of unlimited age, in exponential form. -/
theorem one_add_residual {b y : ℝ} (hby : Real.exp y < b) :
    1 + (1 - Real.exp (-y)) / (b * Real.exp (-y) - 1) = (b - 1) / (b - Real.exp y) := by
  have hE : Real.exp (-y) * Real.exp y = 1 := by rw [← Real.exp_add]; simp
  have hy : 0 < Real.exp y := Real.exp_pos _
  have hd : 0 < b - Real.exp y := by linarith
  have hd' : b * Real.exp (-y) - 1 = (b - Real.exp y) * Real.exp (-y) := by linear_combination hE
  have hpos : 0 < (b - Real.exp y) * Real.exp (-y) := mul_pos hd (Real.exp_pos _)
  rw [hd', eq_div_iff hd.ne']
  have h2 : (1 - Real.exp (-y)) / ((b - Real.exp y) * Real.exp (-y)) * (b - Real.exp y)
      = Real.exp y - 1 := by
    have hne := hd.ne'
    have hne2 := (Real.exp_pos (-y)).ne'
    rw [div_mul_eq_mul_div, div_eq_iff hpos.ne']
    linear_combination (-(b - Real.exp y)) * hE
  linear_combination h2

/-- The residual is at least what one extra stretch of `y / (b - 1)` would add. -/
theorem residual_ge {b y : ℝ} (hb : 1 < b) (hby : Real.exp y < b) :
    Real.exp (y / (b - 1)) ≤ (b - 1) / (b - Real.exp y) := by
  have hb1 : 0 < b - 1 := by linarith
  have hd : 0 < b - Real.exp y := by linarith
  have h1 : y / (b - 1) ≤ (Real.exp y - 1) / (b - 1) :=
    div_le_div_of_nonneg_right (by linarith [Real.add_one_le_exp y]) hb1.le
  have h2 := Real.exp_le_exp.mpr h1
  have h3 := Real.add_one_le_exp (-((Real.exp y - 1) / (b - 1)))
  have h4 : -((Real.exp y - 1) / (b - 1)) + 1 = (b - Real.exp y) / (b - 1) := by
    field_simp; ring
  rw [h4] at h3
  have hE : Real.exp (-((Real.exp y - 1) / (b - 1))) * Real.exp ((Real.exp y - 1) / (b - 1)) = 1 := by
    rw [← Real.exp_add]; simp
  refine h2.trans ?_
  rw [le_div_iff₀ hd]
  have h5 := mul_le_mul_of_nonneg_right h3 (Real.exp_pos ((Real.exp y - 1) / (b - 1))).le
  rw [hE, div_mul_eq_mul_div, div_le_iff₀ hb1] at h5
  linarith

/-- **A clade of unlimited age is one tip, `h/(b-1)` below its root.** Its ratio never
exceeds that of a single lineage sampled there, and the clade's own age does not appear. -/
theorem clade_reads_as_one_tip {ρ t τ h b : ℝ} (hρ : 0 < ρ) (ht : 0 < t) (hτ : 0 ≤ τ)
    (hh : 0 < h) (hb : 1 < b) (hks : Real.exp (2 * ρ * h) < b) :
    RRB.tieNoisy (Real.exp (-(2 * ρ * t))) (Real.exp (-(ρ * τ)))
        ((1 - Real.exp (-(2 * ρ * h))) / (b * Real.exp (-(2 * ρ * h)) - 1))
      ≤ τ / (2 * (t + h / (b - 1))) := by
  have hb1 : 0 < b - 1 := by linarith
  have ht' : 0 < t + h / (b - 1) := add_pos ht (div_pos hh hb1)
  refine le_trans ?_ (ReadingCeiling.tie_le hρ ht' hτ)
  obtain ⟨S, hS⟩ : ∃ S, S = (1 - Real.exp (-(2 * ρ * h))) / (b * Real.exp (-(2 * ρ * h)) - 1) :=
    ⟨_, rfl⟩
  have h1S : Real.exp (2 * ρ * h / (b - 1)) ≤ 1 + S := by
    rw [hS, one_add_residual hks]; exact residual_ge hb hks
  rw [← hS]
  obtain ⟨a, ha⟩ : ∃ a, a = Real.exp (-(2 * ρ * t)) := ⟨_, rfl⟩
  obtain ⟨x, hx⟩ : ∃ x, x = Real.exp (2 * ρ * h / (b - 1)) := ⟨_, rfl⟩
  have ha0 : 0 < a := by rw [ha]; exact Real.exp_pos _
  have ha1 : a < 1 := by rw [ha]; exact ReadingCeiling.sister_lt_one hρ ht
  have hx1 : 1 ≤ x := by rw [hx]; exact Real.one_le_exp (by positivity)
  have hφ : 0 ≤ 1 - Real.exp (-(ρ * τ)) := by linarith [ReadingCeiling.branch_le_one hρ hτ]
  have hdeep : Real.exp (-(2 * ρ * (t + h / (b - 1)))) = a / x := by
    rw [ha, hx, ← Real.exp_sub]; congr 1; field_simp; ring
  rw [← hx] at h1S
  rw [hdeep, ← ha]
  have hx0 : 0 < x := by linarith
  have hax : 0 < x - a := by linarith
  unfold RRB.tieNoisy ReadingCeiling.tie
  have e : a / x * (1 - Real.exp (-(ρ * τ))) / (1 - a / x)
      = a * (1 - Real.exp (-(ρ * τ))) / (x - a) := by
    have : (1 : ℝ) - a / x ≠ 0 := by
      have : 1 - a / x = (x - a) / x := by field_simp
      rw [this]; exact (div_pos hax hx0).ne'
    have hxa := hax.ne'
    rw [div_eq_div_iff this hxa]; field_simp
  rw [e]
  exact div_le_div_of_nonneg_left (mul_nonneg ha0.le hφ) hax (by linarith)

/-- For a binary clade the extra depth is exactly one branching interval. -/
theorem binary_clade_reads_as_one_tip {ρ t τ h : ℝ} (hρ : 0 < ρ) (ht : 0 < t) (hτ : 0 ≤ τ)
    (hh : 0 < h) (hks : Real.exp (2 * ρ * h) < 2) :
    RRB.tieNoisy (Real.exp (-(2 * ρ * t))) (Real.exp (-(ρ * τ)))
        ((1 - Real.exp (-(2 * ρ * h))) / (2 * Real.exp (-(2 * ρ * h)) - 1))
      ≤ τ / (2 * (t + h)) := by
  have := clade_reads_as_one_tip (b := 2) hρ ht hτ hh (by norm_num) hks
  have e : h / ((2 : ℝ) - 1) = h := by norm_num
  rwa [e] at this

end CladeWeld

#print axioms CladeWeld.tieClade_eq_noisy
#print axioms CladeWeld.clade_reads_as_one_tip
#print axioms CladeWeld.binary_clade_reads_as_one_tip
