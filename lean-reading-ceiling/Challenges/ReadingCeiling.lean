/-
  ReadingCeiling.lean

  The simplest shape of the reading limit, machine-checked.

  Setting. A quartet with two sister pairs. Each leaf sits at depth `t` below its
  internal node; the two internal nodes are joined by a branch of duration `τ`.
  A site forgets at rate `ρ`. Write

      a = exp (-2 ρ t)   sister correlation,
      φ = exp (-ρ τ)     what survives the internal branch,
      r = a (1 - φ) / (1 - a) = (1 - exp (-ρ τ)) / (exp (2 ρ t) - 1).

  `r` is the probability that the branch was written, times the odds that a
  sister pair is still tied. Everything below is one sentence about `r`:

      information ≤ 2 r²      and      r ≤ τ / (2 t).

  Contents.
    §0  the shape           s · log (1 + s / h) ≤ s² / h
    §1  the odds            r ≤ τ / (2 t), for every rate
    §2  Gaussian coordinate exact information 2 r² / (1 + 2 r) ≤ τ² / (2 t (t + τ))
    §3  two-letter site     derived from the Markov chain on the quartet:
                            KL = (a - b)/2 · log (1 + 4 (a - b) / (1 - a)²) ≤ 2 r² ≤ (τ/t)² / 2
    §4  many sites          any rates on L sites: κ t² ≤ L τ² / 2
    §5  state space         a two-letter site with preference p has ceiling 2 p (1 - p)
    §6  q letters           symmetric alphabet: information ≤ 2 (q - 1) r² ≤ (q - 1)/2 · (τ/t)²
    §7  three readings      r = genealogy / names; r ≤ τ/(2t) is saturation; a site is a bundle of clocks
    §8  clades              averaging n descendants divides only the noise made inside the clade

  What is and is not formal. §3 starts from the transition probabilities and sums
  over the two hidden states, so the two-letter ceiling is checked end to end.
  §2 takes the Gaussian divergence formula as its definition.

  Axioms: propext, Classical.choice, Quot.sound. No `sorry`.
-/
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.GCongr

namespace Challenges.ReadingCeiling

namespace ReadingCeiling

open BigOperators

/-! ## §0  The shape -/

/-- **The shape of the limit.** A pattern that the true tree produces with extra
probability `s` (signal) and that coincidence produces with probability `h`
carries information `s · log (1 + s / h)`, which never exceeds `s² / h`. -/
theorem shape {s h : ℝ} (hs : 0 ≤ s) (hh : 0 < h) :
    s * Real.log (1 + s / h) ≤ s ^ 2 / h := by
  sorry
/-! ## §1  The odds -/

/-- `r = a (1 - φ) / (1 - a)`: the branch was written (`1 - φ`) and the sister
pair is still tied, as odds (`a / (1 - a)`). -/
noncomputable def tie (a φ : ℝ) : ℝ := a * (1 - φ) / (1 - a)

theorem tie_nonneg {a φ : ℝ} (ha0 : 0 ≤ a) (ha1 : a < 1) (hφ1 : φ ≤ 1) : 0 ≤ tie a φ := by
  sorry
/-- Sister correlation is strictly between 0 and 1 at any positive rate and depth. -/
theorem sister_lt_one {ρ t : ℝ} (hρ : 0 < ρ) (ht : 0 < t) :
    Real.exp (-(2 * ρ * t)) < 1 := by
  sorry
theorem branch_le_one {ρ τ : ℝ} (hρ : 0 < ρ) (hτ : 0 ≤ τ) :
    Real.exp (-(ρ * τ)) ≤ 1 := by
  sorry
/-- **The odds never exceed `τ / (2 t)`, whatever the rate.** This is the whole
reason no choice of rate escapes the ceiling. -/
theorem tie_le {ρ t τ : ℝ} (hρ : 0 < ρ) (ht : 0 < t) (hτ : 0 ≤ τ) :
    tie (Real.exp (-(2 * ρ * t))) (Real.exp (-(ρ * τ))) ≤ τ / (2 * t) := by
  sorry
/-! ## §2  A Gaussian coordinate -/

/-- Divergence between centred normal laws of variance `v` and `w`. -/
noncomputable def gaussKL (v w : ℝ) : ℝ := (v / w - 1 - Real.log (v / w)) / 2

/-- Exchanging two variances costs `(v - w)² / (2 v w)`; the logarithms cancel. -/
theorem gaussKL_pair {v w : ℝ} (hv : 0 < v) (hw : 0 < w) :
    gaussKL v w + gaussKL w v = (v - w) ^ 2 / (2 * v * w) := by
  sorry
/-- Information about the split in one stationary coordinate. The four leaves
give three orthogonal contrasts. The contrast that the topology selects has
variance `1 + a - 2 a φ`; the other two have variance `1 - a`. Swapping the
topology swaps two of the variances. -/
noncomputable def ouInfo (a φ : ℝ) : ℝ :=
  gaussKL (1 + a - 2 * (a * φ)) (1 - a) + gaussKL (1 - a) (1 + a - 2 * (a * φ))

/-- **Exact information of a Gaussian coordinate:** `2 r² / (1 + 2 r)`. -/
theorem ouInfo_eq {a φ : ℝ} (ha0 : 0 < a) (ha1 : a < 1) (hφ1 : φ ≤ 1) :
    ouInfo a φ = 2 * tie a φ ^ 2 / (1 + 2 * tie a φ) := by
  sorry
theorem two_sq_div_mono {r s : ℝ} (hr : 0 ≤ r) (hrs : r ≤ s) :
    2 * r ^ 2 / (1 + 2 * r) ≤ 2 * s ^ 2 / (1 + 2 * s) := by
  sorry
/-- **Gaussian ceiling, every rate:** information ≤ `τ² / (2 t (t + τ))`. -/
theorem ou_reading_ceiling {ρ t τ : ℝ} (hρ : 0 < ρ) (ht : 0 < t) (hτ : 0 ≤ τ) :
    ouInfo (Real.exp (-(2 * ρ * t))) (Real.exp (-(ρ * τ))) ≤ τ ^ 2 / (2 * t * (t + τ)) := by
  sorry
/-! ## §3  A two-letter site, from the Markov chain -/

/-- The symmetric two-letter channel: a letter is kept with probability `(1 + θ) / 2`. -/
noncomputable def ch (θ : ℝ) (x y : Bool) : ℝ := if x = y then (1 + θ) / 2 else (1 - θ) / 2

/-- Probability of the leaf pattern `(u, v, w, z)` on the tree `uv | wz`:
sum over the two hidden internal letters. `θ` is the retention along a pendant
edge and `φ` along the internal branch. -/
noncomputable def pat (θ φ : ℝ) (u v w z : Bool) : ℝ :=
  ∑ x : Bool, ∑ y : Bool, (1 / 2) * ch φ x y * ch θ x u * ch θ x v * ch θ y w * ch θ y z

/-- Agreement sign. -/
noncomputable def sg (x y : Bool) : ℝ := if x = y then 1 else -1

/-- Pattern probabilities in closed form: only pair correlations and one
four-point term appear. -/
theorem pat_eq (θ φ : ℝ) (u v w z : Bool) :
    pat θ φ u v w z =
      (1 + (sg u v + sg w z) * θ ^ 2
         + (sg u w + sg u z + sg v w + sg v z) * (θ ^ 2 * φ)
         + sg u v * sg w z * θ ^ 4) / 16 := by
  sorry
/-- Divergence between the tree `uv | wz` and the tree `uw | vz` for one site. -/
noncomputable def klBin (θ φ : ℝ) : ℝ :=
  ∑ u : Bool, ∑ v : Bool, ∑ w : Bool, ∑ z : Bool,
    pat θ φ u v w z * Real.log (pat θ φ u v w z / pat θ φ u w v z)

theorem mul_log_div_self (x : ℝ) : x * Real.log (x / x) = 0 := by
  sorry
/-- **Exact information of a two-letter site.** With `a = θ²`:
`KL = a (1 - φ) / 2 · log (1 + 4 a (1 - φ) / (1 - a)²)`. -/
theorem klBin_eq {θ φ : ℝ} (hθ0 : 0 < θ) (hθ1 : θ < 1) (hφ1 : φ ≤ 1) :
    klBin θ φ =
      θ ^ 2 * (1 - φ) / 2 * Real.log (1 + 4 * (θ ^ 2 * (1 - φ)) / (1 - θ ^ 2) ^ 2) := by
  sorry
/-- **Two-letter ceiling in the shape of §0:** information ≤ `2 r²`. -/
theorem klBin_le_tie {θ φ : ℝ} (hθ0 : 0 < θ) (hθ1 : θ < 1) (hφ1 : φ ≤ 1) :
    klBin θ φ ≤ 2 * tie (θ ^ 2) φ ^ 2 := by
  sorry
/-- **The two-letter reading ceiling, from the Markov chain to the bound.**
For every rate `ρ`, a site at depth `t` carries at most `(τ / t)² / 2` about an
internal branch of duration `τ`. -/
theorem binary_reading_ceiling {ρ t τ : ℝ} (hρ : 0 < ρ) (ht : 0 < t) (hτ : 0 ≤ τ) :
    klBin (Real.exp (-(ρ * t))) (Real.exp (-(ρ * τ))) ≤ (τ / t) ^ 2 / 2 := by
  sorry
/-! ## §4  Many sites, any rates -/

/-- **The ceiling over all rate allocations.** Give each of `L` independent
two-letter sites its own rate. If their total information reaches `κ`, then
`κ t² ≤ L τ² / 2`, that is, `t ≤ τ √(L / (2 κ))`. -/
theorem ceiling_over_rates {L : ℕ} (ρ : Fin L → ℝ) (hρ : ∀ i, 0 < ρ i)
    {t τ κ : ℝ} (ht : 0 < t) (hτ : 0 ≤ τ)
    (hκ : κ ≤ ∑ i, klBin (Real.exp (-(ρ i * t))) (Real.exp (-(ρ i * τ)))) :
    κ * t ^ 2 ≤ L * τ ^ 2 / 2 := by
  sorry
/-! ## §5  The trade-off lives in state space -/

/-- Harmonic mean. -/
noncomputable def hm (x y : ℝ) : ℝ := 2 * x * y / (x + y)

/-- Slow-rate ceiling of a two-letter site that sits on its preferred letter
with probability `p`: the harmonic mean of `p` and `1 - p`. -/
theorem hm_two_letter (p : ℝ) : hm p (1 - p) = 2 * p * (1 - p) := by
  sorry
/-- A site that is indifferent between its two letters is the best recorder. -/
theorem two_letter_le_half (p : ℝ) : 2 * p * (1 - p) ≤ 1 / 2 := by
  sorry
theorem two_letter_eq_half_iff (p : ℝ) : 2 * p * (1 - p) = 1 / 2 ↔ p = 1 / 2 := by
  sorry
/-- A site committed to one letter records nothing. -/
theorem two_letter_committed : 2 * (1 : ℝ) * (1 - 1) = 0 := by
  sorry
/-- **The trade-off, for every reader:** past indifference, every gain in
commitment to one letter lowers the ceiling. -/
theorem two_letter_strictAnti {p p' : ℝ} (hp : 1 / 2 ≤ p) (hpp : p < p') :
    2 * p' * (1 - p') < 2 * p * (1 - p) := by
  sorry
/-- A free alphabet of `q` equally likely letters: `q (q - 1) / 2` allowed
substitutions, each worth `hm (1/q) (1/q) = 1/q`, total `(q - 1) / 2`. -/
theorem uniform_ceiling {q : ℝ} (hq : 0 < q) :
    q * (q - 1) / 2 * hm (1 / q) (1 / q) = (q - 1) / 2 := by
  sorry
/-! ## §6  A symmetric alphabet of `q` letters -/

/-- First certificate. With `x` the pendant retention and `x ≤ φ ≤ 1` (that is, `τ ≤ t`),
the expression is a sum of products of non-negative factors. -/
theorem cert₁ {x φ : ℝ} (hx0 : 0 < x) (hx1 : x < 1) (hφx : x ≤ φ) (hφ1 : φ ≤ 1) :
    0 ≤ 4 * (x^2*φ*(1-x)^2) * (1-x^2)^2 - 16 * (x^2*φ*(1-x)^2)^2
        + 8 * x^2 * (x^2*φ*(1-x)^2) * (1-x^2)^2 - 2 * (x^2)^2 * (1-x^2)^4 := by
  sorry
theorem cert₂ {x φ : ℝ} (hx0 : 0 < x) (hx1 : x < 1) (hφx : x ≤ φ) :
    0 ≤ 2 * (x^2*φ*(1-x)^2) * (1-x^2)^2 - (x^2)^2 * (1-x^2)^4
        - 2 * (x^2)^2 * (x^2*φ*(1-x)^2) * (1-x^2)^2 + 4 * x^2 * (x^2*φ*(1-x)^2) * (1-x^2)^2 := by
  sorry
theorem cert₃ {x φ : ℝ} (hx0 : 0 < x) (hx1 : x < 1) (hφx : x ≤ φ) :
    0 ≤ 4 * (x^2*φ*(1-x)^2)^2 - (x^2)^2 * (x^2*φ*(1-x)^2) * (1-x^2)^2 := by
  sorry
/-- The polynomial inequality behind the `q`-letter ceiling. Its slack is exactly
`(q-2)·cert₁ + (q-2)²·cert₂ + (q-2)³·cert₃`. -/
theorem core_poly {q x φ : ℝ} (hq : 2 ≤ q) (hx0 : 0 < x) (hx1 : x < 1) (hφx : x ≤ φ)
    (hφ1 : φ ≤ 1) :
    (q * x^2 + 2 * (1 - x^2))^2 * ((1-x^2)^2 + (q-4) * (x^2*φ*(1-x)^2)) * (1-x^2)^2
      + 2 * (q-2) * (1-x^2)^4 * ((1-x^2)^2 + (2*q-4) * (x^2*φ*(1-x)^2))
    ≤ 2 * q * ((1-x^2)^2 + (2*q-4) * (x^2*φ*(1-x)^2))
        * ((1-x^2)^2 + (q-4) * (x^2*φ*(1-x)^2)) := by
  sorry
/-- Signal carried by two-letter patterns (copy-or-resample representation of the
symmetric `q`-letter channel: a branch copies with its retention, else draws a fresh
uniform letter). -/
noncomputable def qSig₁ (q θ φ : ℝ) : ℝ :=
  (q - 1) * (θ^2 * (1 - φ)) * (q * θ^2 + 2 * (1 - θ^2)) / q^2
/-- Coincidence for two-letter patterns. -/
noncomputable def qCoin₁ (q θ φ : ℝ) : ℝ :=
  (q - 1) * ((1 - θ^2)^2 + (2*q - 4) * (θ^2 * φ * (1 - θ)^2)) / q^3
/-- Signal carried by three-letter patterns. -/
noncomputable def qSig₂ (q θ φ : ℝ) : ℝ :=
  2 * (q - 1) * (q - 2) * (θ^2 * (1 - φ)) * (1 - θ^2) / q^2
/-- Coincidence for three-letter patterns. -/
noncomputable def qCoin₂ (q θ φ : ℝ) : ℝ :=
  2 * (q - 1) * (q - 2) * ((1 - θ^2)^2 + (q - 4) * (θ^2 * φ * (1 - θ)^2)) / q^3

/-- Information of one site of a symmetric `q`-letter channel: two copies of the shape. -/
noncomputable def qInfo (q θ φ : ℝ) : ℝ :=
  qSig₁ q θ φ * Real.log (1 + qSig₁ q θ φ / qCoin₁ q θ φ)
    + qSig₂ q θ φ * Real.log (1 + qSig₂ q θ φ / qCoin₂ q θ φ)

/-- **`q`-letter ceiling in the same shape:** information ≤ `2 (q - 1) r²`, whenever the
internal branch is no longer than the pendant edges. -/
theorem qInfo_le_tie {q θ φ : ℝ} (hq : 2 ≤ q) (hθ0 : 0 < θ) (hθ1 : θ < 1) (hφθ : θ ≤ φ)
    (hφ1 : φ ≤ 1) : qInfo q θ φ ≤ 2 * (q - 1) * tie (θ^2) φ ^ 2 := by
  sorry
/-- **The `q`-letter reading ceiling.** For every rate, a site of a symmetric `q`-letter
channel carries at most `(q - 1) / 2 · (τ / t)²` about an internal branch `τ ≤ t`. -/
theorem q_reading_ceiling {q ρ t τ : ℝ} (hq : 2 ≤ q) (hρ : 0 < ρ) (ht : 0 < t) (hτ : 0 ≤ τ)
    (hτt : τ ≤ t) :
    qInfo q (Real.exp (-(ρ * t))) (Real.exp (-(ρ * τ))) ≤ (q - 1) / 2 * (τ / t) ^ 2 := by
  sorry
/-- At `q = 2` the closed form of this section is the two-letter divergence that §3
derives from the Markov chain. -/
theorem qInfo_two {θ φ : ℝ} (hθ0 : 0 < θ) (hθ1 : θ < 1) (hφ1 : φ ≤ 1) :
    qInfo 2 θ φ = klBin θ φ := by
  sorry
/-- **The ceiling over all rate allocations, any symmetric alphabet.** If `L` independent
sites with arbitrary rates carry total information `κ` about a branch `τ ≤ t`, then
`κ t² ≤ (q - 1) L τ² / 2`. -/
theorem q_ceiling_over_rates {L : ℕ} {q : ℝ} (hq : 2 ≤ q) (ρ : Fin L → ℝ) (hρ : ∀ i, 0 < ρ i)
    {t τ κ : ℝ} (ht : 0 < t) (hτ : 0 ≤ τ) (hτt : τ ≤ t)
    (hκ : κ ≤ ∑ i, qInfo q (Real.exp (-(ρ i * t))) (Real.exp (-(ρ i * τ)))) :
    κ * t ^ 2 ≤ (q - 1) * L * τ ^ 2 / 2 := by
  sorry
/-! ## §7  The same function, read three ways -/

/-- **Genealogy over names.** Take sister distance `1 - a` and cousin distance `1 - a φ`.
Then `r` is the extra distance to a cousin, relative to the distance to a sister. -/
theorem tie_eq_genealogy_over_names (a φ : ℝ) :
    tie a φ = ((1 - a * φ) - (1 - a)) / (1 - a) := by
  sorry
/-- **Saturation.** Observed distance `1 - exp (-ρ ℓ)` grows more slowly than true distance
`ℓ`, so the extra distance to a cousin relative to a sister is at most `τ / (2 t)`. This is
`tie_le` stated for distances: the lower inequality of the programme, failing at a
quantified rate. -/
theorem saturation {ρ t τ : ℝ} (hρ : 0 < ρ) (ht : 0 < t) (hτ : 0 ≤ τ) :
    ((1 - Real.exp (-(ρ * (2 * t + τ)))) - (1 - Real.exp (-(2 * ρ * t))))
        / (1 - Real.exp (-(2 * ρ * t))) ≤ τ / (2 * t) := by
  sorry
/-- **A site is a bundle of clocks.** If a site relaxes through `k` modes and each
contributes at most `2 r²`, the site carries at most `k / 2 · (τ / t)²`. -/
theorem modes_ceiling {k : ℕ} (lam : Fin k → ℝ) (hlam : ∀ i, 0 < lam i) {t τ : ℝ}
    (ht : 0 < t) (hτ : 0 ≤ τ) :
    ∑ i, 2 * tie (Real.exp (-(2 * lam i * t))) (Real.exp (-(lam i * τ))) ^ 2
      ≤ k / 2 * (τ / t) ^ 2 := by
  sorry
/-- The harmonic mean never exceeds the arithmetic mean: a constrained alphabet always
sits below the free one. -/
theorem hm_le_am {x y : ℝ} (hx : 0 < x) (hy : 0 < y) : hm x y ≤ (x + y) / 2 := by
  sorry
/-! ## §8  Reading from a clade -/

/-- Replace each of the four tips by the mean of `n` descendants, each of which keeps a
fraction `c` of its tip. The signal shrinks by `c²`. The names-noise is what arose above
the tips, `c² (1 - a)`, plus what arose inside the clade, `1 - c²`; only the second is
divided by `n`. -/
noncomputable def tieClade (a φ c n : ℝ) : ℝ :=
  c ^ 2 * a * (1 - φ) / (c ^ 2 * (1 - a) + (1 - c ^ 2) / n)

/-- One descendant per clade is just a deeper tip. -/
theorem tieClade_one (a φ c : ℝ) : tieClade a φ c 1 = tie (c ^ 2 * a) φ := by
  sorry
/-- More descendants never hurt. -/
theorem tieClade_mono {a φ c n m : ℝ} (ha0 : 0 ≤ a) (ha1 : a < 1) (hφ1 : φ ≤ 1)
    (hc0 : 0 < c) (hc1 : c ≤ 1) (hn : 0 < n) (hnm : n ≤ m) :
    tieClade a φ c n ≤ tieClade a φ c m := by
  sorry
/-- **Averaging recovers the ancestor and no more.** However many descendants are averaged,
the clade reads no better than a single tip placed at the clade's root. -/
theorem tieClade_le_root {a φ c n : ℝ} (ha0 : 0 ≤ a) (ha1 : a < 1) (hφ1 : φ ≤ 1)
    (hc0 : 0 < c) (hc1 : c ≤ 1) (hn : 0 < n) :
    tieClade a φ c n ≤ tie a φ := by
  sorry
end ReadingCeiling

end Challenges.ReadingCeiling
