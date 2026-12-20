/-
  RoomReadingBranching.lean   (second file; self-contained)

  §A  the shape and the odds (restated from ReadingCeiling.lean so this file stands alone)
  §B  a two-letter site with ANY preference `p`, derived from the Markov chain on the
      quartet:  KL = 2 e log (1 + e / h)  ≤  2 r²  ≤  (τ / t)² / 2
  §C  the testing inequality on a finite space: every reader's total error is at least
      half the squared affinity  (Σ √(P Q))² / 2
  §D  branching: the Gaussian broadcast recursion and its threshold  b c² = 1
      (Kesten–Stigum for linear readers, which are optimal in the Gaussian model)
  §E  independent sites: affinity multiplies, divergence controls affinity, and so any
      reader of L sites errs with probability at least (1 - L κ / 2)² / 2
  §F  the two-letter alignment end to end: from the Markov chain at each site to the
      error of any reader of the whole alignment

  Axioms: propext, Classical.choice, Quot.sound.
-/
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.GCongr
import Mathlib.Tactic.LinearCombination

namespace Challenges.RoomReadingBranching

namespace RRB

open BigOperators

/-! ## §A  The shape and the odds -/

theorem shape {s h : ℝ} (hs : 0 ≤ s) (hh : 0 < h) :
    s * Real.log (1 + s / h) ≤ s ^ 2 / h := by
  sorry
noncomputable def tie (a φ : ℝ) : ℝ := a * (1 - φ) / (1 - a)

theorem tie_nonneg {a φ : ℝ} (ha0 : 0 ≤ a) (ha1 : a < 1) (hφ1 : φ ≤ 1) : 0 ≤ tie a φ := by
  sorry
theorem sister_lt_one {ρ t : ℝ} (hρ : 0 < ρ) (ht : 0 < t) : Real.exp (-(2 * ρ * t)) < 1 := by
  sorry
theorem branch_le_one {ρ τ : ℝ} (hρ : 0 < ρ) (hτ : 0 ≤ τ) : Real.exp (-(ρ * τ)) ≤ 1 := by
  sorry
theorem tie_le {ρ t τ : ℝ} (hρ : 0 < ρ) (ht : 0 < t) (hτ : 0 ≤ τ) :
    tie (Real.exp (-(2 * ρ * t))) (Real.exp (-(ρ * τ))) ≤ τ / (2 * t) := by
  sorry
/-! ## §B  A two-letter site with any preference -/

/-- Stationary probability: the site sits on `true` with probability `p`. -/
noncomputable def st (p : ℝ) (y : Bool) : ℝ := if y then p else 1 - p

/-- The reversible two-letter channel with stationary law `st p` and retention `θ`. -/
noncomputable def ch2 (p θ : ℝ) (x y : Bool) : ℝ :=
  st p y + ((if x = y then 1 else 0) - st p y) * θ

/-- Probability of the leaf pattern on the tree `uv | wz`. -/
noncomputable def pat2 (p θ φ : ℝ) (u v w z : Bool) : ℝ :=
  ∑ x : Bool, ∑ y : Bool,
    st p x * ch2 p φ x y * ch2 p θ x u * ch2 p θ x v * ch2 p θ y w * ch2 p θ y z

/-- Signal: the extra probability of each of the two patterns that side with the tree. -/
noncomputable def sig2 (p θ φ : ℝ) : ℝ := θ ^ 2 * (1 - φ) * (p * (1 - p))

/-- Coincidence: the probability of such a pattern under the rival tree. -/
noncomputable def coin2 (p θ φ : ℝ) : ℝ :=
  (p * (1 - p)) ^ 2 * (1 - θ ^ 2) ^ 2 + φ * (p * (1 - p)) * (1 - 2 * p) ^ 2 * θ ^ 2 * (1 - θ) ^ 2

theorem pat2_TTFF (p θ φ : ℝ) : pat2 p θ φ true true false false = coin2 p θ φ + sig2 p θ φ := by
  sorry
theorem pat2_FFTT (p θ φ : ℝ) : pat2 p θ φ false false true true = coin2 p θ φ + sig2 p θ φ := by
  sorry
theorem pat2_TFTF (p θ φ : ℝ) : pat2 p θ φ true false true false = coin2 p θ φ := by
  sorry
theorem pat2_FTFT (p θ φ : ℝ) : pat2 p θ φ false true false true = coin2 p θ φ := by
  sorry
theorem pat2_TTFT (p θ φ : ℝ) :
    pat2 p θ φ true true false true = pat2 p θ φ true false true true := by
  sorry
theorem pat2_FTFF (p θ φ : ℝ) :
    pat2 p θ φ false true false false = pat2 p θ φ false false true false := by
  sorry
/-- Divergence between the tree `uv | wz` and the tree `uw | vz` for one site. -/
noncomputable def kl2 (p θ φ : ℝ) : ℝ :=
  ∑ u : Bool, ∑ v : Bool, ∑ w : Bool, ∑ z : Bool,
    pat2 p θ φ u v w z * Real.log (pat2 p θ φ u v w z / pat2 p θ φ u w v z)

theorem mul_log_div_self (x : ℝ) : x * Real.log (x / x) = 0 := by
  sorry
theorem coin2_pos {p θ φ : ℝ} (hp0 : 0 < p) (hp1 : p < 1) (hθ0 : 0 ≤ θ) (hθ1 : θ < 1)
    (hφ0 : 0 ≤ φ) : 0 < coin2 p θ φ := by
  sorry
/-- **Exact information of a two-letter site with any preference:** twice the shape,
`KL = 2 e log (1 + e / h)`. -/
theorem kl2_eq {p θ φ : ℝ} (hp0 : 0 < p) (hp1 : p < 1) (hθ0 : 0 ≤ θ) (hθ1 : θ < 1)
    (hφ0 : 0 ≤ φ) (hφ1 : φ ≤ 1) :
    kl2 p θ φ = 2 * (sig2 p θ φ * Real.log (1 + sig2 p θ φ / coin2 p θ φ)) := by
  sorry
/-- **Two-letter ceiling, any preference, in the shape of §A:** information ≤ `2 r²`. -/
theorem kl2_le_tie {p θ φ : ℝ} (hp0 : 0 < p) (hp1 : p < 1) (hθ0 : 0 ≤ θ) (hθ1 : θ < 1)
    (hφ0 : 0 ≤ φ) (hφ1 : φ ≤ 1) : kl2 p θ φ ≤ 2 * tie (θ ^ 2) φ ^ 2 := by
  sorry
/-- **The two-letter reading ceiling for every preference and every rate.** -/
theorem two_letter_reading_ceiling {p ρ t τ : ℝ} (hp0 : 0 < p) (hp1 : p < 1) (hρ : 0 < ρ)
    (ht : 0 < t) (hτ : 0 ≤ τ) :
    kl2 p (Real.exp (-(ρ * t))) (Real.exp (-(ρ * τ))) ≤ (τ / t) ^ 2 / 2 := by
  sorry
/-! ## §C  The testing inequality -/

/-- **Every reader.** `P` and `Q` are two laws on a finite set of possible data. A reader
is any set `A` of data on which it answers "the first tree". Its two error probabilities
add up to at least half the squared affinity. -/
theorem every_reader {Ω : Type*} [Fintype Ω] [DecidableEq Ω] (P Q : Ω → ℝ)
    (hP : ∀ ω, 0 ≤ P ω) (hQ : ∀ ω, 0 ≤ Q ω) (hP1 : ∑ ω, P ω = 1) (hQ1 : ∑ ω, Q ω = 1)
    (A : Finset Ω) :
    (∑ ω, Real.sqrt (P ω * Q ω)) ^ 2 / 2 ≤ ∑ ω ∈ Aᶜ, P ω + ∑ ω ∈ A, Q ω := by
  sorry
/-! ## §D  Branching -/

/-- Noise of the best linear reconstruction of a node from the tips `n` levels below it.
Each node has `b` children; a child keeps a fraction `c` of its parent. One level turns
noise `σ` into `((1 - c²) + σ) / (b c²)`: the child's own drift is added, the retention
`c²` is divided out, and `b` independent children are averaged. -/
noncomputable def noise (b c : ℝ) : ℕ → ℝ
  | 0 => 0
  | n + 1 => ((1 - c ^ 2) + noise b c n) / (b * c ^ 2)

/-- Closed form of the recursion, written without inverses: with `k = b c²`,
`noise n · (k - 1) · kⁿ = (1 - c²) (kⁿ - 1)`. -/
theorem noise_closed {b c : ℝ} (hb : 0 < b) (hc : 0 < c) (n : ℕ) :
    noise b c n * (b * c ^ 2 - 1) * (b * c ^ 2) ^ n = (1 - c ^ 2) * ((b * c ^ 2) ^ n - 1) := by
  sorry
theorem noise_nonneg {b c : ℝ} (hb : 0 < b) (hc0 : 0 < c) (hc1 : c ≤ 1) (n : ℕ) :
    0 ≤ noise b c n := by
  sorry
/-- **Above the threshold the record survives at every depth.** If `b c² > 1`, the noise
never exceeds `(1 - c²) / (b c² - 1)`, however deep the clade. -/
theorem noise_bounded {b c : ℝ} (hb : 0 < b) (hc0 : 0 < c) (hc1 : c ≤ 1)
    (hks : 1 < b * c ^ 2) (n : ℕ) : noise b c n ≤ (1 - c ^ 2) / (b * c ^ 2 - 1) := by
  sorry
/-- **At or below the threshold the record is lost.** If `b c² ≤ 1`, each level adds at
least the child's own drift, so the noise grows without bound. -/
theorem noise_grows {b c : ℝ} (hb : 0 < b) (hc0 : 0 < c) (hc1 : c ≤ 1)
    (hks : b * c ^ 2 ≤ 1) (n : ℕ) : n * (1 - c ^ 2) ≤ noise b c n := by
  sorry
theorem noise_unbounded {b c : ℝ} (hb : 0 < b) (hc0 : 0 < c) (hc1 : c < 1)
    (hks : b * c ^ 2 ≤ 1) (M : ℝ) : ∃ n : ℕ, M < noise b c n := by
  sorry
/-- **Kesten–Stigum, in rates.** With `b = exp (β s)` children per level and retention
`c = exp (-ρ s)` per level, the threshold `b c² > 1` is exactly `β > 2 ρ`. -/
theorem threshold_iff {β ρ s : ℝ} (hs : 0 < s) :
    1 < Real.exp (β * s) * Real.exp (-(ρ * s)) ^ 2 ↔ 2 * ρ < β := by
  sorry
/-- Reading through noisy tips: noise `σ` on each tip adds to the names-noise. -/
noncomputable def tieNoisy (a φ σ : ℝ) : ℝ := a * (1 - φ) / (1 - a + σ)

theorem tieNoisy_zero (a φ : ℝ) : tieNoisy a φ 0 = tie a φ := by
  sorry
/-- **Above the threshold a clade reads a split at every depth**, with the genealogy-over-
names ratio bounded below by a positive constant independent of the clade's depth. -/
theorem reading_survives {a φ b c : ℝ} (ha0 : 0 ≤ a) (ha1 : a < 1) (hφ1 : φ ≤ 1)
    (hb : 0 < b) (hc0 : 0 < c) (hc1 : c ≤ 1) (hks : 1 < b * c ^ 2) (n : ℕ) :
    tieNoisy a φ ((1 - c ^ 2) / (b * c ^ 2 - 1)) ≤ tieNoisy a φ (noise b c n) := by
  sorry
/-- **Below the threshold a deep enough clade reads nothing.** -/
theorem reading_dies {a φ b c ε : ℝ} (ha0 : 0 ≤ a) (ha1 : a < 1) (hφ1 : φ ≤ 1)
    (hb : 0 < b) (hc0 : 0 < c) (hc1 : c < 1) (hks : b * c ^ 2 ≤ 1) (hε : 0 < ε) :
    ∃ n : ℕ, tieNoisy a φ (noise b c n) ≤ ε := by
  sorry
/-! ## §E  Independent sites: from one site to a whole alignment -/

theorem sqrt_prod_nonneg {ι : Type*} (s : Finset ι) (f : ι → ℝ) (hf : ∀ i, 0 ≤ f i) :
    Real.sqrt (∏ i ∈ s, f i) = ∏ i ∈ s, Real.sqrt (f i) := by
  sorry
/-- Affinity multiplies across independent sites. -/
theorem affinity_prod {L : ℕ} {α : Type*} [Fintype α] [DecidableEq α] (P Q : Fin L → α → ℝ)
    (hP : ∀ i a, 0 ≤ P i a) (hQ : ∀ i a, 0 ≤ Q i a) :
    ∑ ω : Fin L → α, Real.sqrt ((∏ i, P i (ω i)) * (∏ i, Q i (ω i)))
      = ∏ i, ∑ a, Real.sqrt (P i a * Q i a) := by
  sorry
theorem mass_prod {L : ℕ} {α : Type*} [Fintype α] [DecidableEq α] (P : Fin L → α → ℝ)
    (hP1 : ∀ i, ∑ a, P i a = 1) : ∑ ω : Fin L → α, ∏ i, P i (ω i) = 1 := by
  sorry
theorem prod_ge_one_sub_sum {ι : Type*} [DecidableEq ι] (s : Finset ι) (y : ι → ℝ)
    (h0 : ∀ i, 0 ≤ y i) (h1 : ∀ i, y i ≤ 1) : 1 - ∑ i ∈ s, (1 - y i) ≤ ∏ i ∈ s, y i := by
  sorry
/-- Divergence controls affinity: `1 - KL / 2 ≤ Σ √(P Q)`. One use of `log x ≤ x - 1`. -/
theorem affinity_ge_of_kl {Ω : Type*} [Fintype Ω] (P Q : Ω → ℝ) (hP : ∀ ω, 0 < P ω)
    (hQ : ∀ ω, 0 < Q ω) (hP1 : ∑ ω, P ω = 1) :
    1 - (∑ ω, P ω * Real.log (P ω / Q ω)) / 2 ≤ ∑ ω, Real.sqrt (P ω * Q ω) := by
  sorry
theorem affinity_le_one {Ω : Type*} [Fintype Ω] (P Q : Ω → ℝ) (hP : ∀ ω, 0 ≤ P ω)
    (hQ : ∀ ω, 0 ≤ Q ω) (hP1 : ∑ ω, P ω = 1) (hQ1 : ∑ ω, Q ω = 1) :
    ∑ ω, Real.sqrt (P ω * Q ω) ≤ 1 := by
  sorry
/-- **Every reader, on `L` independent sites.** If each site carries divergence at most
`κ` between the two trees, then any reader whatsoever, looking at all `L` sites at once,
has total error at least `(1 - L κ / 2)² / 2`. -/
theorem every_reader_independent {L : ℕ} {α : Type*} [Fintype α] [DecidableEq α]
    (P Q : Fin L → α → ℝ) (hP : ∀ i a, 0 < P i a) (hQ : ∀ i a, 0 < Q i a)
    (hP1 : ∀ i, ∑ a, P i a = 1) (hQ1 : ∀ i, ∑ a, Q i a = 1) {κ : ℝ}
    (hκ : ∀ i, ∑ a, P i a * Real.log (P i a / Q i a) ≤ κ) (hκL : L * κ ≤ 2)
    (A : Finset (Fin L → α)) :
    (1 - L * κ / 2) ^ 2 / 2
      ≤ ∑ ω ∈ Aᶜ, ∏ i, P i (ω i) + ∑ ω ∈ A, ∏ i, Q i (ω i) := by
  sorry
/-! ## §F  A two-letter alignment: from the chain to the error of any reader -/

theorem st_pos {p : ℝ} (hp0 : 0 < p) (hp1 : p < 1) (y : Bool) : 0 < st p y := by
  sorry
theorem st_le_one {p : ℝ} (hp0 : 0 < p) (hp1 : p < 1) (y : Bool) : st p y ≤ 1 := by
  sorry
theorem ch2_pos {p θ : ℝ} (hp0 : 0 < p) (hp1 : p < 1) (hθ0 : 0 ≤ θ) (hθ1 : θ < 1)
    (x y : Bool) : 0 < ch2 p θ x y := by
  sorry
theorem pat2_pos {p θ φ : ℝ} (hp0 : 0 < p) (hp1 : p < 1) (hθ0 : 0 ≤ θ) (hθ1 : θ < 1)
    (hφ0 : 0 ≤ φ) (hφ1 : φ < 1) (u v w z : Bool) : 0 < pat2 p θ φ u v w z := by
  sorry
/-- A leaf pattern at one site. -/
abbrev Pattern := Bool × Bool × Bool × Bool

/-- Law of a site's pattern on the tree `uv | wz`. -/
noncomputable def siteP (p θ φ : ℝ) (x : Pattern) : ℝ :=
  pat2 p θ φ x.1 x.2.1 x.2.2.1 x.2.2.2

/-- Law of a site's pattern on the rival tree `uw | vz`. -/
noncomputable def siteQ (p θ φ : ℝ) (x : Pattern) : ℝ :=
  pat2 p θ φ x.1 x.2.2.1 x.2.1 x.2.2.2

theorem siteP_mass (p θ φ : ℝ) : ∑ x : Pattern, siteP p θ φ x = 1 := by
  sorry
theorem siteQ_mass (p θ φ : ℝ) : ∑ x : Pattern, siteQ p θ φ x = 1 := by
  sorry
theorem site_kl (p θ φ : ℝ) :
    ∑ x : Pattern, siteP p θ φ x * Real.log (siteP p θ φ x / siteQ p θ φ x) = kl2 p θ φ := by
  sorry
/-- **The every-reader ceiling for a two-letter alignment, from the Markov chain to the
error bound.** `L` independent sites, each with its own preference `p i` and its own rate
`ρ i`. Whatever a reader does with the whole alignment, its two error probabilities add
up to at least `(1 - L (τ/t)² / 4)² / 2`. So resolving a branch `τ` at depth `t` with
small error needs `L` of order `(t / τ)²`, for every reader and every choice of rates. -/
theorem two_letter_every_reader {L : ℕ} (p ρ : Fin L → ℝ) (hp0 : ∀ i, 0 < p i)
    (hp1 : ∀ i, p i < 1) (hρ : ∀ i, 0 < ρ i) {t τ : ℝ} (ht : 0 < t) (hτ : 0 < τ)
    (hL : L * (τ / t) ^ 2 ≤ 4) (A : Finset (Fin L → Pattern)) :
    (1 - L * (τ / t) ^ 2 / 4) ^ 2 / 2
      ≤ ∑ ω ∈ Aᶜ, ∏ i, siteP (p i) (Real.exp (-(ρ i * t))) (Real.exp (-(ρ i * τ))) (ω i)
        + ∑ ω ∈ A, ∏ i, siteQ (p i) (Real.exp (-(ρ i * t))) (Real.exp (-(ρ i * τ))) (ω i) := by
  sorry
end RRB

end Challenges.RoomReadingBranching
