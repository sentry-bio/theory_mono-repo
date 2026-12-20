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

namespace Challenges.CladeWeld

namespace CladeWeld

/-- **The weld.** Change inside a clade is readout noise on the clade's root. -/
theorem tieClade_eq_noisy {a φ c n : ℝ} (hc : 0 < c) (hn : 0 < n) (ha1 : a < 1) (hc1 : c ≤ 1) :
    ReadingCeiling.tieClade a φ c n = RRB.tieNoisy a φ ((1 - c ^ 2) / (n * c ^ 2)) := by
  sorry
/-- Residual noise of a branching clade of unlimited age, in exponential form. -/
theorem one_add_residual {b y : ℝ} (hby : Real.exp y < b) :
    1 + (1 - Real.exp (-y)) / (b * Real.exp (-y) - 1) = (b - 1) / (b - Real.exp y) := by
  sorry
/-- The residual is at least what one extra stretch of `y / (b - 1)` would add. -/
theorem residual_ge {b y : ℝ} (hb : 1 < b) (hby : Real.exp y < b) :
    Real.exp (y / (b - 1)) ≤ (b - 1) / (b - Real.exp y) := by
  sorry
/-- **A clade of unlimited age is one tip, `h/(b-1)` below its root.** Its ratio never
exceeds that of a single lineage sampled there, and the clade's own age does not appear. -/
theorem clade_reads_as_one_tip {ρ t τ h b : ℝ} (hρ : 0 < ρ) (ht : 0 < t) (hτ : 0 ≤ τ)
    (hh : 0 < h) (hb : 1 < b) (hks : Real.exp (2 * ρ * h) < b) :
    RRB.tieNoisy (Real.exp (-(2 * ρ * t))) (Real.exp (-(ρ * τ)))
        ((1 - Real.exp (-(2 * ρ * h))) / (b * Real.exp (-(2 * ρ * h)) - 1))
      ≤ τ / (2 * (t + h / (b - 1))) := by
  sorry
/-- For a binary clade the extra depth is exactly one branching interval. -/
theorem binary_clade_reads_as_one_tip {ρ t τ h : ℝ} (hρ : 0 < ρ) (ht : 0 < t) (hτ : 0 ≤ τ)
    (hh : 0 < h) (hks : Real.exp (2 * ρ * h) < 2) :
    RRB.tieNoisy (Real.exp (-(2 * ρ * t))) (Real.exp (-(ρ * τ)))
        ((1 - Real.exp (-(2 * ρ * h))) / (2 * Real.exp (-(2 * ρ * h)) - 1))
      ≤ τ / (2 * (t + h)) := by
  sorry
end CladeWeld

end Challenges.CladeWeld
