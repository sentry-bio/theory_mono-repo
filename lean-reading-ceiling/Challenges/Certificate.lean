/-
  Certificate.lean: what a reader's lead guarantees.

  A reader compares a reference `w` with a rival `a`, group by group. A group is a set of sites that
  may depend on each other in any way; `a g ≥ 0` is the size of its net vote and the sign says for whom.
  If the rival is truly at least as close, a net vote for `w` is no more likely than the same net vote
  for the rival. Then, with S the sum of the net votes and V the sum of their squares,

      P (S ≥ 0 and S² / (2V) ≥ c) ≤ exp (-c).

  Nothing has to be estimated: S and V are read off the data, and the sizes of the votes may depend
  on each other in any way.

  1. `signs_bound`, `certificate`: the bound for one comparison.
  2. `reader_error`: a reader that names a family only when every other family is beaten by `c` is wrong
     with probability at most N exp (-c), where N counts the references outside the true family.
     `reader_error_delta`: so `c = log (N / δ)` keeps the error below `δ`.
  3. `single_sites`: with one site per group the certificate is at least L m² / 2 for a lead of m.
  4. `linked_sites_count_once`: n linked sites that vote together give the certificate of one.
  5. `closer_is_favoured`: when the rival matches at least as often, the hypothesis holds at single sites.

  Hoeffding's inequality and self-normalised sums are classical; the packaging is ours.
-/
import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Algebra.BigOperators.Field
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import Mathlib.Tactic.GCongr

namespace Challenges.Certificate

namespace Certificate

set_option linter.deprecated false

open BigOperators

/-- Sign of a vote: `true` is for the named reference. -/
def sg (b : Bool) : ℝ := if b then 1 else -1

/-- Probability of a pattern of signs when group `g` votes for the named reference with chance `p g`. -/
noncomputable def signLaw {G : ℕ} (p : Fin G → ℝ) (ω : Fin G → Bool) : ℝ :=
  ∏ g, (if ω g then p g else 1 - p g)

theorem signLaw_nonneg {G : ℕ} {p : Fin G → ℝ} (h0 : ∀ g, 0 ≤ p g) (h1 : ∀ g, p g ≤ 1 / 2)
    (ω : Fin G → Bool) : 0 ≤ signLaw p ω := by
  sorry
theorem signLaw_mass {G : ℕ} (p : Fin G → ℝ) : ∑ ω, signLaw p ω = 1 := by
  sorry
/-- Net vote. -/
def net {G : ℕ} (a : Fin G → ℝ) (ω : Fin G → Bool) : ℝ := ∑ g, sg (ω g) * a g

/-- Sum of squared votes. -/
def sq {G : ℕ} (a : Fin G → ℝ) : ℝ := ∑ g, a g ^ 2

theorem slope_aux {x : ℝ} (hx : 0 ≤ x) :
    0 ≤ (x - 1) * Real.exp x + (x + 1) * Real.exp (-x) := by
  sorry
/-- `cosh x ≤ e^(x²/2)`, for `x ≥ 0`. -/
theorem cosh_bound {x : ℝ} (hx : 0 ≤ x) :
    (Real.exp x + Real.exp (-x)) / 2 ≤ Real.exp (x ^ 2 / 2) := by
  sorry
/-- One group: a vote that does not favour the named reference has exponential moment at most `cosh`. -/
theorem one_group {p x : ℝ} (h1 : p ≤ 1 / 2) (hx : 0 ≤ x) :
    p * Real.exp x + (1 - p) * Real.exp (-x) ≤ Real.exp (x ^ 2 / 2) := by
  sorry
theorem moment {G : ℕ} {p a : Fin G → ℝ} (h0 : ∀ g, 0 ≤ p g) (h1 : ∀ g, p g ≤ 1 / 2)
    (ha : ∀ g, 0 ≤ a g) {l : ℝ} (hl : 0 ≤ l) :
    ∑ ω, signLaw p ω * Real.exp (l * net a ω) ≤ Real.exp (l ^ 2 * sq a / 2) := by
  sorry
/-- **One comparison, vote sizes given.** -/
theorem signs_bound {G : ℕ} {p a : Fin G → ℝ} (h0 : ∀ g, 0 ≤ p g) (h1 : ∀ g, p g ≤ 1 / 2)
    (ha : ∀ g, 0 ≤ a g) (hV : 0 < sq a) {s : ℝ} (hs : 0 ≤ s) :
    ∑ ω, (if s ≤ net a ω then signLaw p ω else 0) ≤ Real.exp (-(s ^ 2 / (2 * sq a))) := by
  sorry
/-- The certificate passes at level `c`: the net vote is for the named reference and
`2 c V ≤ S²`, that is `c ≤ S² / (2V)`. -/
def passes {G : ℕ} (a : Fin G → ℝ) (c : ℝ) (ω : Fin G → Bool) : Prop :=
  0 < net a ω ∧ 2 * c * sq a ≤ net a ω ^ 2

theorem sq_nonneg' {G : ℕ} (a : Fin G → ℝ) : 0 ≤ sq a := by
  sorry
open Classical in
/-- **The certificate.** The sizes of the votes are drawn from any law `w` at all, dependent or not.
Given the sizes, no group favours the named reference. Then the certificate passes at level `c`
with probability at most `exp (-c)`. -/
theorem certificate {G : ℕ} {Ω : Type*} [Fintype Ω] (w : Ω → ℝ) (hw : ∀ m, 0 ≤ w m)
    (hw1 : ∑ m, w m = 1) (a p : Ω → Fin G → ℝ) (ha : ∀ m g, 0 ≤ a m g)
    (h0 : ∀ m g, 0 ≤ p m g) (h1 : ∀ m g, p m g ≤ 1 / 2) {c : ℝ} (hc : 0 ≤ c) :
    ∑ m, w m * ∑ ω, (if passes (a m) c ω then signLaw (p m) ω else 0) ≤ Real.exp (-c) := by
  sorry
/-! ### A reader that names families -/

open Classical in
/-- **The reader's error.** `beats ω r s` says that on data `ω` the certificate of `r` against `s`
passes at level `c`. The reader picks any reference `pick ω` it likes, and names its family only if
that reference beats every reference outside the family. Some reference `a` of the true family is at
hand, and no reference of another family is closer, so each beats `a` with probability at most
`exp (-c)`. Then the reader names a wrong family with probability at most `N exp (-c)`. -/
theorem reader_error {Ω R Φ : Type*} [Fintype Ω] [Fintype R] (P : Ω → ℝ) (hP : ∀ ω, 0 ≤ P ω)
    (fam : R → Φ) (a : R) (beats : Ω → R → R → Prop) (pick : Ω → R) {c : ℝ}
    (h : ∀ r, fam r ≠ fam a → ∑ ω, (if beats ω r a then P ω else 0) ≤ Real.exp (-c)) :
    ∑ ω, (if (∀ s, fam s ≠ fam (pick ω) → beats ω (pick ω) s) ∧ fam (pick ω) ≠ fam a then P ω else 0)
      ≤ ((Finset.univ.filter (fun r => fam r ≠ fam a)).card : ℝ) * Real.exp (-c) := by
  sorry
/-- Setting `c = log (N / δ)` keeps the error at `δ`. -/
theorem reader_error_delta {N δ : ℝ} (hN : 0 < N) (hδ : 0 < δ) :
    N * Real.exp (-Real.log (N / δ)) = δ := by
  sorry
/-! ### Reading the certificate -/

/-- **Single sites.** With one site per group the certificate is `S² / (2 D)`, where `D` is the number
of sites at which exactly one of the two references matches. For a lead `m` over `L` sites it is at
least `L m² / 2`. -/
theorem single_sites {L D m : ℝ} (hL : 0 < L) (hD : 0 < D) (hDL : D ≤ L) :
    L * m ^ 2 / 2 ≤ (L * m) ^ 2 / (2 * D) := by
  sorry
/-- **Linked sites count once.** If every group is made of `n` sites that vote together, the
certificate is the one that single sites, one per group, would give. -/
theorem linked_sites_count_once {G : ℕ} (a : Fin G → ℝ) (ω : Fin G → Bool) {n : ℝ} (hn : n ≠ 0) :
    net (fun g => n * a g) ω ^ 2 / (2 * sq (fun g => n * a g)) = net a ω ^ 2 / (2 * sq a) := by
  sorry
/-- **The closer reference is favoured.** `both` is the chance that both references match at a site,
`mw` and `ma` the chances that each matches. If the rival matches at least as often, then among the
sites where exactly one matches, the named reference is the one in at most half. -/
theorem closer_is_favoured {both mw ma : ℝ} (h : mw ≤ ma) (hd : 0 < (mw - both) + (ma - both)) :
    (mw - both) / ((mw - both) + (ma - both)) ≤ 1 / 2 := by
  sorry
end Certificate


/-! ### Why four points are needed: unequal rates

Tree `wa | qo`: the named reference `w` and the rival `a` are sisters, so the query `q` is equally related
to both and an honest comparison is a tie. Two-letter symmetric sites; each edge keeps its letter's sign
with correlation `θ` (or `φ` for the inner branch). -/

namespace Rates

open BigOperators

/-- Chance of ending in `y` from `x` along an edge of correlation `θ`. -/
noncomputable def edge (θ : ℝ) (x y : Bool) : ℝ := if x = y then (1 + θ) / 2 else (1 - θ) / 2

/-- Law of the letters at `(w, a, q, o)`. -/
noncomputable def leafLaw (θw θa θq θo φ : ℝ) (w a q o : Bool) : ℝ :=
  ∑ x : Bool, ∑ y : Bool,
    1 / 2 * edge φ x y * edge θw x w * edge θa x a * edge θq y q * edge θo y o

/-- Two-way comparison: votes for `w` (query matches `w` only) minus votes for `a`. -/
noncomputable def twoWay (θw θa θq θo φ : ℝ) : ℝ :=
  ∑ w : Bool, ∑ a : Bool, ∑ q : Bool, ∑ o : Bool, leafLaw θw θa θq θo φ w a q o *
    ((if q = w ∧ q ≠ a then 1 else 0) - (if q = a ∧ q ≠ w then 1 else 0))

/-- Four-point comparison with a partner `o`: votes for `qw | ao` minus votes for `qa | wo`. -/
noncomputable def fourPoint (θw θa θq θo φ : ℝ) : ℝ :=
  ∑ w : Bool, ∑ a : Bool, ∑ q : Bool, ∑ o : Bool, leafLaw θw θa θq θo φ w a q o *
    ((if q = w ∧ a = o ∧ q ≠ a then 1 else 0) - (if q = a ∧ w = o ∧ q ≠ w then 1 else 0))

/-- **The two-way reader is fooled at first order**: if `w` evolved more slowly than `a`, it wins a tie. -/
theorem twoWay_bias (θw θa θq θo φ : ℝ) :
    twoWay θw θa θq θo φ = φ * θq * (θw - θa) / 2 := by
  sorry
/-- **The four-point reader is fooled only at second order**: the bias is a product of two rate
differences. -/
theorem fourPoint_bias (θw θa θq θo φ : ℝ) :
    fourPoint θw θa θq θo φ = φ * (θq - θo) * (θw - θa) / 4 := by
  sorry
/-- It vanishes when the partner is as far away as the query, however unequal `w` and `a` are. -/
theorem fourPoint_fair (θw θa θq φ : ℝ) : fourPoint θw θa θq θq φ = 0 := by
  sorry
end Rates

end Challenges.Certificate
