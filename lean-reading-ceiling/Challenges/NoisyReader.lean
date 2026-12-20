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

namespace Challenges.NoisyReader

namespace NoisyReader

/-- Per-site kernel: turnover `u` read through noise, `C = 1 + s`. -/
noncomputable def kern (C u : ℝ) : ℝ := u / (C * Real.exp (2 * u) - 1)

/-- The balance point of ink and parchment. -/
def Balanced (C u : ℝ) : Prop := C * (1 - 2 * u) = Real.exp (-(2 * u))

theorem denom_pos {C u : ℝ} (hC : 1 < C) (hu : 0 ≤ u) : 0 < C * Real.exp (2 * u) - 1 := by
  sorry
theorem balanced_mul {C u : ℝ} (h : Balanced C u) :
    C * Real.exp (2 * u) * (1 - 2 * u) = 1 := by
  sorry
/-! ## §1  The optimum and its value -/

/-- The peak value is `1/2 - u*`: one number gives both the best site and the ceiling. -/
theorem kern_at {C u : ℝ} (hC : 1 < C) (hu : 0 < u) (h : Balanced C u) :
    kern C u = 1 / 2 - u := by
  sorry
/-- **No turnover does better.** One use of `1 + x ≤ eˣ`. -/
theorem kern_le {C us u : ℝ} (hC : 1 < C) (h : Balanced C us) (hu : 0 ≤ u) :
    kern C u ≤ 1 / 2 - us := by
  sorry
/-! ## §2  An interior optimum always exists when the reader is noisy -/

theorem exists_balanced {C : ℝ} (hC : 1 < C) : ∃ u, 0 < u ∧ u < 1 / 2 ∧ Balanced C u := by
  sorry
/-- **The best retention of a noisy reader lies strictly between `e^(-1/2)` and 1.** -/
theorem best_retention {C : ℝ} (hC : 1 < C) :
    ∃ u, Balanced C u ∧ Real.exp (-(1 / 2)) < Real.exp (-u) ∧ Real.exp (-u) < 1
      ∧ ∀ v, 0 ≤ v → kern C v ≤ kern C u := by
  sorry
/-! ## §3  Where noise pushes the optimum -/

/-- **More noise, more turnover.** -/
theorem balanced_mono {C D u v : ℝ} (hC : 1 < C) (hCD : C < D) (hv : 0 < v)
    (hb : Balanced C u) (hd : Balanced D v) : u < v := by
  sorry
/-- **The noise-dominated limit is `u = 1/2`, that is `F = e^(-1/2)`,** with an explicit gap. -/
theorem gap_le {C u : ℝ} (hC : 1 < C) (hu : 0 < u) (hb : Balanced C u) :
    1 / 2 - u ≤ 1 / (2 * C) := by
  sorry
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
  sorry
/-! ## §5  The recurrent-capacity curve -/

/-- With `v = -log (1 - J²)`, the capacity `(1 - J)^p · v` is exactly `v e^(-p v)` divided by
`(1 + J)^p`, a factor between 1 and `2^p`. -/
theorem recurrent_is_generator {J : ℝ} (hJ0 : 0 < J) (hJ1 : J < 1) (p : ℕ) :
    (1 - J) ^ p * (-Real.log (1 - J ^ 2))
      = (-Real.log (1 - J ^ 2)) * Real.exp (-(p * (-Real.log (1 - J ^ 2)))) / (1 + J) ^ p := by
  sorry
end NoisyReader

end Challenges.NoisyReader
