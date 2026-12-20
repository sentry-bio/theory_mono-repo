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

namespace ReadingCeiling

open BigOperators

/-! ## §0  The shape -/

/-- **The shape of the limit.** A pattern that the true tree produces with extra
probability `s` (signal) and that coincidence produces with probability `h`
carries information `s · log (1 + s / h)`, which never exceeds `s² / h`. -/
theorem shape {s h : ℝ} (hs : 0 ≤ s) (hh : 0 < h) :
    s * Real.log (1 + s / h) ≤ s ^ 2 / h := by
  have hpos : 0 < 1 + s / h := by positivity
  have hlog : Real.log (1 + s / h) ≤ s / h := by
    have := Real.log_le_sub_one_of_pos hpos
    linarith
  calc s * Real.log (1 + s / h) ≤ s * (s / h) := mul_le_mul_of_nonneg_left hlog hs
    _ = s ^ 2 / h := by ring

/-! ## §1  The odds -/

/-- `r = a (1 - φ) / (1 - a)`: the branch was written (`1 - φ`) and the sister
pair is still tied, as odds (`a / (1 - a)`). -/
noncomputable def tie (a φ : ℝ) : ℝ := a * (1 - φ) / (1 - a)

theorem tie_nonneg {a φ : ℝ} (ha0 : 0 ≤ a) (ha1 : a < 1) (hφ1 : φ ≤ 1) : 0 ≤ tie a φ :=
  div_nonneg (mul_nonneg ha0 (by linarith)) (by linarith)

/-- Sister correlation is strictly between 0 and 1 at any positive rate and depth. -/
theorem sister_lt_one {ρ t : ℝ} (hρ : 0 < ρ) (ht : 0 < t) :
    Real.exp (-(2 * ρ * t)) < 1 := by
  rw [Real.exp_lt_one_iff]
  have : 0 < 2 * ρ * t := by positivity
  linarith

theorem branch_le_one {ρ τ : ℝ} (hρ : 0 < ρ) (hτ : 0 ≤ τ) :
    Real.exp (-(ρ * τ)) ≤ 1 := by
  rw [Real.exp_le_one_iff]
  have : 0 ≤ ρ * τ := mul_nonneg hρ.le hτ
  linarith

/-- **The odds never exceed `τ / (2 t)`, whatever the rate.** This is the whole
reason no choice of rate escapes the ceiling. -/
theorem tie_le {ρ t τ : ℝ} (hρ : 0 < ρ) (ht : 0 < t) (hτ : 0 ≤ τ) :
    tie (Real.exp (-(2 * ρ * t))) (Real.exp (-(ρ * τ))) ≤ τ / (2 * t) := by
  have ha_pos : 0 < Real.exp (-(2 * ρ * t)) := Real.exp_pos _
  have ha1 := sister_lt_one hρ ht
  have hφ1 := branch_le_one hρ hτ
  have hmul : Real.exp (-(2 * ρ * t)) * Real.exp (2 * ρ * t) = 1 := by
    rw [← Real.exp_add]; simp
  -- a (1 + 2ρt) ≤ a e^{2ρt} = 1
  have h1 : Real.exp (-(2 * ρ * t)) * (2 * ρ * t) ≤ 1 - Real.exp (-(2 * ρ * t)) := by
    have h := Real.add_one_le_exp (2 * ρ * t)
    have := mul_le_mul_of_nonneg_left h ha_pos.le
    nlinarith
  -- 1 - e^{-ρτ} ≤ ρτ
  have h2 : 1 - Real.exp (-(ρ * τ)) ≤ ρ * τ := by
    have h := Real.add_one_le_exp (-(ρ * τ))
    linarith
  unfold tie
  rw [div_le_div_iff₀ (by linarith) (by positivity)]
  have hat : 0 ≤ Real.exp (-(2 * ρ * t)) * (2 * t) := by positivity
  nlinarith [mul_nonneg (sub_nonneg.2 h2) hat, mul_nonneg hτ (sub_nonneg.2 h1)]

/-! ## §2  A Gaussian coordinate -/

/-- Divergence between centred normal laws of variance `v` and `w`. -/
noncomputable def gaussKL (v w : ℝ) : ℝ := (v / w - 1 - Real.log (v / w)) / 2

/-- Exchanging two variances costs `(v - w)² / (2 v w)`; the logarithms cancel. -/
theorem gaussKL_pair {v w : ℝ} (hv : 0 < v) (hw : 0 < w) :
    gaussKL v w + gaussKL w v = (v - w) ^ 2 / (2 * v * w) := by
  unfold gaussKL
  rw [Real.log_div hv.ne' hw.ne', Real.log_div hw.ne' hv.ne']
  field_simp
  ring

/-- Information about the split in one stationary coordinate. The four leaves
give three orthogonal contrasts. The contrast that the topology selects has
variance `1 + a - 2 a φ`; the other two have variance `1 - a`. Swapping the
topology swaps two of the variances. -/
noncomputable def ouInfo (a φ : ℝ) : ℝ :=
  gaussKL (1 + a - 2 * (a * φ)) (1 - a) + gaussKL (1 - a) (1 + a - 2 * (a * φ))

/-- **Exact information of a Gaussian coordinate:** `2 r² / (1 + 2 r)`. -/
theorem ouInfo_eq {a φ : ℝ} (ha0 : 0 < a) (ha1 : a < 1) (hφ1 : φ ≤ 1) :
    ouInfo a φ = 2 * tie a φ ^ 2 / (1 + 2 * tie a φ) := by
  have h1 : 0 < 1 - a := by linarith
  have h2 : 0 < 1 + a - 2 * (a * φ) := by
    nlinarith [mul_nonneg ha0.le (sub_nonneg.2 hφ1)]
  have h3 : 1 + 2 * tie a φ = (1 + a - 2 * (a * φ)) / (1 - a) := by
    unfold tie; field_simp; ring
  unfold ouInfo
  rw [gaussKL_pair h2 h1, h3]
  unfold tie
  field_simp
  ring

theorem two_sq_div_mono {r s : ℝ} (hr : 0 ≤ r) (hrs : r ≤ s) :
    2 * r ^ 2 / (1 + 2 * r) ≤ 2 * s ^ 2 / (1 + 2 * s) := by
  have hs : 0 ≤ s := hr.trans hrs
  rw [div_le_div_iff₀ (by positivity) (by positivity)]
  have hprod : 0 ≤ s + r + 2 * r * s := by positivity
  nlinarith [mul_nonneg (sub_nonneg.2 hrs) hprod]

/-- **Gaussian ceiling, every rate:** information ≤ `τ² / (2 t (t + τ))`. -/
theorem ou_reading_ceiling {ρ t τ : ℝ} (hρ : 0 < ρ) (ht : 0 < t) (hτ : 0 ≤ τ) :
    ouInfo (Real.exp (-(2 * ρ * t))) (Real.exp (-(ρ * τ))) ≤ τ ^ 2 / (2 * t * (t + τ)) := by
  have ha0 : 0 < Real.exp (-(2 * ρ * t)) := Real.exp_pos _
  have ha1 := sister_lt_one hρ ht
  have hφ1 := branch_le_one hρ hτ
  rw [ouInfo_eq ha0 ha1 hφ1]
  have hr0 := tie_nonneg ha0.le ha1 hφ1
  have hr := tie_le hρ ht hτ
  calc 2 * tie (Real.exp (-(2 * ρ * t))) (Real.exp (-(ρ * τ))) ^ 2
          / (1 + 2 * tie (Real.exp (-(2 * ρ * t))) (Real.exp (-(ρ * τ))))
        ≤ 2 * (τ / (2 * t)) ^ 2 / (1 + 2 * (τ / (2 * t))) := two_sq_div_mono hr0 hr
    _ = τ ^ 2 / (2 * t * (t + τ)) := by field_simp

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
  cases u <;> cases v <;> cases w <;> cases z <;>
    simp [pat, ch, sg] <;> ring

/-- Divergence between the tree `uv | wz` and the tree `uw | vz` for one site. -/
noncomputable def klBin (θ φ : ℝ) : ℝ :=
  ∑ u : Bool, ∑ v : Bool, ∑ w : Bool, ∑ z : Bool,
    pat θ φ u v w z * Real.log (pat θ φ u v w z / pat θ φ u w v z)

theorem mul_log_div_self (x : ℝ) : x * Real.log (x / x) = 0 := by
  by_cases hx : x = 0
  · simp [hx]
  · simp [div_self hx]

/-- **Exact information of a two-letter site.** With `a = θ²`:
`KL = a (1 - φ) / 2 · log (1 + 4 a (1 - φ) / (1 - a)²)`. -/
theorem klBin_eq {θ φ : ℝ} (hθ0 : 0 < θ) (hθ1 : θ < 1) (hφ1 : φ ≤ 1) :
    klBin θ φ =
      θ ^ 2 * (1 - φ) / 2 * Real.log (1 + 4 * (θ ^ 2 * (1 - φ)) / (1 - θ ^ 2) ^ 2) := by
  have ha1 : θ ^ 2 < 1 := by nlinarith
  have hZ : 0 < (1 - θ ^ 2) ^ 2 := by
    have : 0 < 1 - θ ^ 2 := by linarith
    positivity
  have hS : 0 < (1 + θ ^ 2) ^ 2 - 4 * (θ ^ 2 * φ) := by
    nlinarith [mul_nonneg (sq_nonneg θ) (sub_nonneg.2 hφ1)]
  -- the two patterns that agree with the tree, and the two that agree with its rival
  have e1 : pat θ φ true true false false = ((1 + θ ^ 2) ^ 2 - 4 * (θ ^ 2 * φ)) / 16 := by
    rw [pat_eq]; simp [sg]; ring
  have e2 : pat θ φ false false true true = ((1 + θ ^ 2) ^ 2 - 4 * (θ ^ 2 * φ)) / 16 := by
    rw [pat_eq]; simp [sg]; ring
  have e3 : pat θ φ true false true false = (1 - θ ^ 2) ^ 2 / 16 := by
    rw [pat_eq]; simp [sg]; ring
  have e4 : pat θ φ false true false true = (1 - θ ^ 2) ^ 2 / 16 := by
    rw [pat_eq]; simp [sg]; ring
  -- patterns on which the two trees agree
  have e5 : pat θ φ true true false true = pat θ φ true false true true := by
    rw [pat_eq, pat_eq]; simp [sg]
  have e6 : pat θ φ false true false false = pat θ φ false false true false := by
    rw [pat_eq, pat_eq]; simp [sg]
  have hratio : ((1 + θ ^ 2) ^ 2 - 4 * (θ ^ 2 * φ)) / 16 / ((1 - θ ^ 2) ^ 2 / 16)
      = 1 + 4 * (θ ^ 2 * (1 - φ)) / (1 - θ ^ 2) ^ 2 := by
    have hne : (1 - θ ^ 2) ≠ 0 := by
      have : 0 < 1 - θ ^ 2 := by linarith
      exact this.ne'
    field_simp
    ring
  have hinv : (1 - θ ^ 2) ^ 2 / 16 / (((1 + θ ^ 2) ^ 2 - 4 * (θ ^ 2 * φ)) / 16)
      = (1 + 4 * (θ ^ 2 * (1 - φ)) / (1 - θ ^ 2) ^ 2)⁻¹ := by
    rw [← hratio, inv_div]
  unfold klBin
  simp only [Fintype.sum_bool]
  rw [e1, e2, e3, e4, e5, e6]
  simp only [mul_log_div_self, hratio, hinv, Real.log_inv]
  ring

/-- **Two-letter ceiling in the shape of §0:** information ≤ `2 r²`. -/
theorem klBin_le_tie {θ φ : ℝ} (hθ0 : 0 < θ) (hθ1 : θ < 1) (hφ1 : φ ≤ 1) :
    klBin θ φ ≤ 2 * tie (θ ^ 2) φ ^ 2 := by
  have ha1 : θ ^ 2 < 1 := by nlinarith
  have h1a : 0 < 1 - θ ^ 2 := by linarith
  rw [klBin_eq hθ0 hθ1 hφ1]
  have hs : 0 ≤ θ ^ 2 * (1 - φ) / 2 := by
    have : 0 ≤ θ ^ 2 * (1 - φ) := mul_nonneg (sq_nonneg θ) (by linarith)
    linarith
  have hh : 0 < (1 - θ ^ 2) ^ 2 / 8 := by positivity
  have key := shape hs hh
  have harg : θ ^ 2 * (1 - φ) / 2 / ((1 - θ ^ 2) ^ 2 / 8)
      = 4 * (θ ^ 2 * (1 - φ)) / (1 - θ ^ 2) ^ 2 := by
    field_simp; ring
  rw [harg] at key
  have hval : (θ ^ 2 * (1 - φ) / 2) ^ 2 / ((1 - θ ^ 2) ^ 2 / 8) = 2 * tie (θ ^ 2) φ ^ 2 := by
    unfold tie; field_simp; ring
  linarith [hval ▸ key]

/-- **The two-letter reading ceiling, from the Markov chain to the bound.**
For every rate `ρ`, a site at depth `t` carries at most `(τ / t)² / 2` about an
internal branch of duration `τ`. -/
theorem binary_reading_ceiling {ρ t τ : ℝ} (hρ : 0 < ρ) (ht : 0 < t) (hτ : 0 ≤ τ) :
    klBin (Real.exp (-(ρ * t))) (Real.exp (-(ρ * τ))) ≤ (τ / t) ^ 2 / 2 := by
  have hθ0 : 0 < Real.exp (-(ρ * t)) := Real.exp_pos _
  have hθ1 : Real.exp (-(ρ * t)) < 1 := by
    rw [Real.exp_lt_one_iff]
    have : 0 < ρ * t := by positivity
    linarith
  have hφ1 := branch_le_one hρ hτ
  have hsq : Real.exp (-(ρ * t)) ^ 2 = Real.exp (-(2 * ρ * t)) := by
    rw [sq, ← Real.exp_add]; ring_nf
  have hr0 : 0 ≤ tie (Real.exp (-(2 * ρ * t))) (Real.exp (-(ρ * τ))) :=
    tie_nonneg (Real.exp_pos _).le (sister_lt_one hρ ht) hφ1
  have hr := tie_le hρ ht hτ
  have hτt : 0 ≤ τ / (2 * t) := by positivity
  calc klBin (Real.exp (-(ρ * t))) (Real.exp (-(ρ * τ)))
        ≤ 2 * tie (Real.exp (-(ρ * t)) ^ 2) (Real.exp (-(ρ * τ))) ^ 2 :=
          klBin_le_tie hθ0 hθ1 hφ1
    _ = 2 * tie (Real.exp (-(2 * ρ * t))) (Real.exp (-(ρ * τ))) ^ 2 := by rw [hsq]
    _ ≤ 2 * (τ / (2 * t)) ^ 2 := by
          have := mul_self_le_mul_self hr0 hr
          nlinarith
    _ = (τ / t) ^ 2 / 2 := by field_simp

/-! ## §4  Many sites, any rates -/

/-- **The ceiling over all rate allocations.** Give each of `L` independent
two-letter sites its own rate. If their total information reaches `κ`, then
`κ t² ≤ L τ² / 2`, that is, `t ≤ τ √(L / (2 κ))`. -/
theorem ceiling_over_rates {L : ℕ} (ρ : Fin L → ℝ) (hρ : ∀ i, 0 < ρ i)
    {t τ κ : ℝ} (ht : 0 < t) (hτ : 0 ≤ τ)
    (hκ : κ ≤ ∑ i, klBin (Real.exp (-(ρ i * t))) (Real.exp (-(ρ i * τ)))) :
    κ * t ^ 2 ≤ L * τ ^ 2 / 2 := by
  have hsum : ∑ i, klBin (Real.exp (-(ρ i * t))) (Real.exp (-(ρ i * τ)))
      ≤ ∑ _i : Fin L, (τ / t) ^ 2 / 2 :=
    Finset.sum_le_sum (fun i _ => binary_reading_ceiling (hρ i) ht hτ)
  rw [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul] at hsum
  have h := hκ.trans hsum
  have ht2 : 0 < t ^ 2 := by positivity
  calc κ * t ^ 2 ≤ (L * ((τ / t) ^ 2 / 2)) * t ^ 2 := mul_le_mul_of_nonneg_right h ht2.le
    _ = L * τ ^ 2 / 2 := by field_simp

/-! ## §5  The trade-off lives in state space -/

/-- Harmonic mean. -/
noncomputable def hm (x y : ℝ) : ℝ := 2 * x * y / (x + y)

/-- Slow-rate ceiling of a two-letter site that sits on its preferred letter
with probability `p`: the harmonic mean of `p` and `1 - p`. -/
theorem hm_two_letter (p : ℝ) : hm p (1 - p) = 2 * p * (1 - p) := by
  unfold hm; simp

/-- A site that is indifferent between its two letters is the best recorder. -/
theorem two_letter_le_half (p : ℝ) : 2 * p * (1 - p) ≤ 1 / 2 := by
  nlinarith [sq_nonneg (2 * p - 1)]

theorem two_letter_eq_half_iff (p : ℝ) : 2 * p * (1 - p) = 1 / 2 ↔ p = 1 / 2 := by
  constructor
  · intro h
    have : (2 * p - 1) ^ 2 = 0 := by nlinarith
    have := pow_eq_zero_iff (two_ne_zero) |>.mp this
    linarith
  · rintro rfl; norm_num

/-- A site committed to one letter records nothing. -/
theorem two_letter_committed : 2 * (1 : ℝ) * (1 - 1) = 0 := by norm_num

/-- **The trade-off, for every reader:** past indifference, every gain in
commitment to one letter lowers the ceiling. -/
theorem two_letter_strictAnti {p p' : ℝ} (hp : 1 / 2 ≤ p) (hpp : p < p') :
    2 * p' * (1 - p') < 2 * p * (1 - p) := by
  nlinarith [mul_pos (sub_pos.2 hpp) (by linarith : (0 : ℝ) < p + p' - 1)]

/-- A free alphabet of `q` equally likely letters: `q (q - 1) / 2` allowed
substitutions, each worth `hm (1/q) (1/q) = 1/q`, total `(q - 1) / 2`. -/
theorem uniform_ceiling {q : ℝ} (hq : 0 < q) :
    q * (q - 1) / 2 * hm (1 / q) (1 / q) = (q - 1) / 2 := by
  unfold hm; field_simp; ring

/-! ## §6  A symmetric alphabet of `q` letters -/

/-- First certificate. With `x` the pendant retention and `x ≤ φ ≤ 1` (that is, `τ ≤ t`),
the expression is a sum of products of non-negative factors. -/
theorem cert₁ {x φ : ℝ} (hx0 : 0 < x) (hx1 : x < 1) (hφx : x ≤ φ) (hφ1 : φ ≤ 1) :
    0 ≤ 4 * (x^2*φ*(1-x)^2) * (1-x^2)^2 - 16 * (x^2*φ*(1-x)^2)^2
        + 8 * x^2 * (x^2*φ*(1-x)^2) * (1-x^2)^2 - 2 * (x^2)^2 * (1-x^2)^4 := by
  have key : 4 * (x^2*φ*(1-x)^2) * (1-x^2)^2 - 16 * (x^2*φ*(1-x)^2)^2
        + 8 * x^2 * (x^2*φ*(1-x)^2) * (1-x^2)^2 - 2 * (x^2)^2 * (1-x^2)^4
      = (1-x)^4 * (4*x^2*((φ-x)*(1+2*x-x^2+4*x^3+2*x^4) + 4*x^2*(φ-x)*(1-φ) + 4*x^3*(1-φ))
          + 2*x^3*(1-x)*(x^4+x^3-x^2+5*x+2)) := by ring
  rw [key]
  have hx : 0 ≤ x := hx0.le
  have hd : 0 ≤ φ - x := by linarith
  have hf : 0 ≤ 1 - φ := by linarith
  have hg : 0 ≤ 1 - x := by linarith
  have hxx : 0 ≤ x * (1 - x) := mul_nonneg hx hg
  have hW : 0 ≤ 1+2*x-x^2+4*x^3+2*x^4 := by nlinarith [pow_nonneg hx 3, pow_nonneg hx 4]
  have hV : 0 ≤ x^4+x^3-x^2+5*x+2 := by nlinarith [pow_nonneg hx 3, pow_nonneg hx 4]
  apply mul_nonneg (by positivity)
  apply add_nonneg
  · apply mul_nonneg (by positivity)
    apply add_nonneg
    · apply add_nonneg
      · exact mul_nonneg hd hW
      · exact mul_nonneg (mul_nonneg (by positivity) hd) hf
    · exact mul_nonneg (by positivity) hf
  · exact mul_nonneg (mul_nonneg (by positivity) hg) hV

theorem cert₂ {x φ : ℝ} (hx0 : 0 < x) (hx1 : x < 1) (hφx : x ≤ φ) :
    0 ≤ 2 * (x^2*φ*(1-x)^2) * (1-x^2)^2 - (x^2)^2 * (1-x^2)^4
        - 2 * (x^2)^2 * (x^2*φ*(1-x)^2) * (1-x^2)^2 + 4 * x^2 * (x^2*φ*(1-x)^2) * (1-x^2)^2 := by
  have key : 2 * (x^2*φ*(1-x)^2) * (1-x^2)^2 - (x^2)^2 * (1-x^2)^4
        - 2 * (x^2)^2 * (x^2*φ*(1-x)^2) * (1-x^2)^2 + 4 * x^2 * (x^2*φ*(1-x)^2) * (1-x^2)^2
      = (1-x^2)^2 * (x^2*(1-x)^2 * ((φ-x)*(2+4*x^2-2*x^4) + x*(1-x)*(2+x+3*x^2+2*x^3))) := by ring
  rw [key]
  have hx : 0 ≤ x := hx0.le
  have hd : 0 ≤ φ - x := by linarith
  have hg : 0 ≤ 1 - x := by linarith
  have hU : 0 ≤ 2+4*x^2-2*x^4 := by
    have h4 : x^4 ≤ 1 := pow_le_one₀ hx hx1.le
    nlinarith [sq_nonneg x]
  apply mul_nonneg (by positivity)
  apply mul_nonneg (by positivity)
  apply add_nonneg
  · exact mul_nonneg hd hU
  · exact mul_nonneg (mul_nonneg hx hg) (by positivity)

theorem cert₃ {x φ : ℝ} (hx0 : 0 < x) (hx1 : x < 1) (hφx : x ≤ φ) :
    0 ≤ 4 * (x^2*φ*(1-x)^2)^2 - (x^2)^2 * (x^2*φ*(1-x)^2) * (1-x^2)^2 := by
  have key : 4 * (x^2*φ*(1-x)^2)^2 - (x^2)^2 * (x^2*φ*(1-x)^2) * (1-x^2)^2
      = (x^2*φ*(1-x)^2) * (x^2*(1-x)^2 * (4*(φ-x) + x*(4 - x*(1+x)^2))) := by ring
  rw [key]
  have hx : 0 ≤ x := hx0.le
  have hφ : 0 ≤ φ := hx.trans hφx
  have hd : 0 ≤ φ - x := by linarith
  have h4 : 0 ≤ 4 - x*(1+x)^2 := by nlinarith [mul_nonneg hx (sub_nonneg.2 hx1.le), sq_nonneg x]
  apply mul_nonneg (by positivity)
  apply mul_nonneg (by positivity)
  exact add_nonneg (by linarith) (mul_nonneg hx h4)

/-- The polynomial inequality behind the `q`-letter ceiling. Its slack is exactly
`(q-2)·cert₁ + (q-2)²·cert₂ + (q-2)³·cert₃`. -/
theorem core_poly {q x φ : ℝ} (hq : 2 ≤ q) (hx0 : 0 < x) (hx1 : x < 1) (hφx : x ≤ φ)
    (hφ1 : φ ≤ 1) :
    (q * x^2 + 2 * (1 - x^2))^2 * ((1-x^2)^2 + (q-4) * (x^2*φ*(1-x)^2)) * (1-x^2)^2
      + 2 * (q-2) * (1-x^2)^4 * ((1-x^2)^2 + (2*q-4) * (x^2*φ*(1-x)^2))
    ≤ 2 * q * ((1-x^2)^2 + (2*q-4) * (x^2*φ*(1-x)^2))
        * ((1-x^2)^2 + (q-4) * (x^2*φ*(1-x)^2)) := by
  have h1 := cert₁ hx0 hx1 hφx hφ1
  have h2 := cert₂ hx0 hx1 hφx
  have h3 := cert₃ hx0 hx1 hφx
  have hm : 0 ≤ q - 2 := by linarith
  nlinarith [mul_nonneg hm h1, mul_nonneg (mul_nonneg hm hm) h2,
    mul_nonneg (mul_nonneg (mul_nonneg hm hm) hm) h3]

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
  have hq0 : 0 < q := by linarith
  have hq1 : 0 < q - 1 := by linarith
  have hA : 0 < 1 - θ^2 := by nlinarith
  have hφ0 : 0 < φ := lt_of_lt_of_le hθ0 hφθ
  have h1θ : 0 < 1 - θ := by linarith
  have hC : 0 < θ^2 * φ * (1 - θ)^2 := by positivity
  have he : 0 ≤ θ^2 * (1 - φ) := mul_nonneg (sq_nonneg θ) (by linarith)
  have hN : 0 ≤ (1 - θ^2)^2 - 4 * (θ^2 * φ * (1 - θ)^2) := by
    have key : (1 - θ^2)^2 - 4 * (θ^2 * φ * (1 - θ)^2)
        = (1-θ)^2 * ((1-θ)*(1+3*θ) + 4*θ^2*(1-φ)) := by ring
    rw [key]
    apply mul_nonneg (sq_nonneg _)
    exact add_nonneg (mul_nonneg h1θ.le (by positivity)) (mul_nonneg (by positivity) (by linarith))
  have hP : 0 < (1 - θ^2)^2 + (2*q - 4) * (θ^2 * φ * (1 - θ)^2) := by
    have h1 : 0 ≤ (2*q - 4) * (θ^2 * φ * (1 - θ)^2) := mul_nonneg (by linarith) hC.le
    have h2 : 0 < (1 - θ^2)^2 := by positivity
    linarith
  have hQ : 0 < (1 - θ^2)^2 + (q - 4) * (θ^2 * φ * (1 - θ)^2) := by
    nlinarith [mul_pos hq0 hC]
  have hq0' : q ≠ 0 := hq0.ne'
  have hq1' : q - 1 ≠ 0 := hq1.ne'
  have hA' : 1 - θ^2 ≠ 0 := hA.ne'
  have hP' := hP.ne'
  have hQ' := hQ.ne'
  -- each term is bounded by signal² / coincidence
  have hs1 : 0 ≤ qSig₁ q θ φ :=
    div_nonneg (mul_nonneg (mul_nonneg hq1.le he) (by nlinarith [sq_nonneg θ])) (by positivity)
  have hh1 : 0 < qCoin₁ q θ φ := div_pos (mul_pos hq1 hP) (by positivity)
  have t1 := shape hs1 hh1
  have c1 : qSig₁ q θ φ ^ 2 / qCoin₁ q θ φ
      = (q - 1) * (θ^2 * (1 - φ))^2 / q
          * ((q * θ^2 + 2 * (1 - θ^2))^2
              / ((1 - θ^2)^2 + (2*q - 4) * (θ^2 * φ * (1 - θ)^2))) := by
    unfold qSig₁ qCoin₁; field_simp
  have t2 : qSig₂ q θ φ * Real.log (1 + qSig₂ q θ φ / qCoin₂ q θ φ)
      ≤ (q - 1) * (θ^2 * (1 - φ))^2 / q
          * (2 * (q - 2) * (1 - θ^2)^2
              / ((1 - θ^2)^2 + (q - 4) * (θ^2 * φ * (1 - θ)^2))) := by
    rcases eq_or_lt_of_le hq with h | h
    · subst h; simp [qSig₂]
    · have hq2 : 0 < q - 2 := by linarith
      have hq2' : q - 2 ≠ 0 := hq2.ne'
      have hs2 : 0 ≤ qSig₂ q θ φ :=
        div_nonneg (mul_nonneg (mul_nonneg (by positivity) he) hA.le) (by positivity)
      have hh2 : 0 < qCoin₂ q θ φ := div_pos (mul_pos (by positivity) hQ) (by positivity)
      have c2 : qSig₂ q θ φ ^ 2 / qCoin₂ q θ φ
          = (q - 1) * (θ^2 * (1 - φ))^2 / q
              * (2 * (q - 2) * (1 - θ^2)^2
                  / ((1 - θ^2)^2 + (q - 4) * (θ^2 * φ * (1 - θ)^2))) := by
        unfold qSig₂ qCoin₂; field_simp
      exact c2 ▸ shape hs2 hh2
  -- the polynomial inequality, in division form
  have hX : (q * θ^2 + 2 * (1 - θ^2))^2 / ((1 - θ^2)^2 + (2*q - 4) * (θ^2 * φ * (1 - θ)^2))
        + 2 * (q - 2) * (1 - θ^2)^2 / ((1 - θ^2)^2 + (q - 4) * (θ^2 * φ * (1 - θ)^2))
      ≤ 2 * q / (1 - θ^2)^2 := by
    rw [div_add_div _ _ hP' hQ', div_le_div_iff₀ (mul_pos hP hQ) (by positivity)]
    nlinarith [core_poly hq hθ0 hθ1 hφθ hφ1]
  have hpref : 0 ≤ (q - 1) * (θ^2 * (1 - φ))^2 / q :=
    div_nonneg (mul_nonneg hq1.le (sq_nonneg _)) hq0.le
  unfold qInfo
  calc qSig₁ q θ φ * Real.log (1 + qSig₁ q θ φ / qCoin₁ q θ φ)
        + qSig₂ q θ φ * Real.log (1 + qSig₂ q θ φ / qCoin₂ q θ φ)
      ≤ (q - 1) * (θ^2 * (1 - φ))^2 / q
          * ((q * θ^2 + 2 * (1 - θ^2))^2
              / ((1 - θ^2)^2 + (2*q - 4) * (θ^2 * φ * (1 - θ)^2)))
        + (q - 1) * (θ^2 * (1 - φ))^2 / q
          * (2 * (q - 2) * (1 - θ^2)^2
              / ((1 - θ^2)^2 + (q - 4) * (θ^2 * φ * (1 - θ)^2))) := by
        rw [← c1]; exact add_le_add t1 t2
    _ = (q - 1) * (θ^2 * (1 - φ))^2 / q
          * ((q * θ^2 + 2 * (1 - θ^2))^2
              / ((1 - θ^2)^2 + (2*q - 4) * (θ^2 * φ * (1 - θ)^2))
            + 2 * (q - 2) * (1 - θ^2)^2
              / ((1 - θ^2)^2 + (q - 4) * (θ^2 * φ * (1 - θ)^2))) := by ring
    _ ≤ (q - 1) * (θ^2 * (1 - φ))^2 / q * (2 * q / (1 - θ^2)^2) :=
        mul_le_mul_of_nonneg_left hX hpref
    _ = 2 * (q - 1) * tie (θ^2) φ ^ 2 := by unfold tie; field_simp

/-- **The `q`-letter reading ceiling.** For every rate, a site of a symmetric `q`-letter
channel carries at most `(q - 1) / 2 · (τ / t)²` about an internal branch `τ ≤ t`. -/
theorem q_reading_ceiling {q ρ t τ : ℝ} (hq : 2 ≤ q) (hρ : 0 < ρ) (ht : 0 < t) (hτ : 0 ≤ τ)
    (hτt : τ ≤ t) :
    qInfo q (Real.exp (-(ρ * t))) (Real.exp (-(ρ * τ))) ≤ (q - 1) / 2 * (τ / t) ^ 2 := by
  have hθ0 : 0 < Real.exp (-(ρ * t)) := Real.exp_pos _
  have hθ1 : Real.exp (-(ρ * t)) < 1 := by
    rw [Real.exp_lt_one_iff]
    have : 0 < ρ * t := by positivity
    linarith
  have hφθ : Real.exp (-(ρ * t)) ≤ Real.exp (-(ρ * τ)) := by
    apply Real.exp_le_exp.mpr
    have := mul_le_mul_of_nonneg_left hτt hρ.le
    linarith
  have hφ1 := branch_le_one hρ hτ
  have hsq : Real.exp (-(ρ * t)) ^ 2 = Real.exp (-(2 * ρ * t)) := by
    rw [sq, ← Real.exp_add]; ring_nf
  have hr0 : 0 ≤ tie (Real.exp (-(2 * ρ * t))) (Real.exp (-(ρ * τ))) :=
    tie_nonneg (Real.exp_pos _).le (sister_lt_one hρ ht) hφ1
  have hr := tie_le hρ ht hτ
  have hq1 : 0 ≤ q - 1 := by linarith
  calc qInfo q (Real.exp (-(ρ * t))) (Real.exp (-(ρ * τ)))
        ≤ 2 * (q - 1) * tie (Real.exp (-(ρ * t)) ^ 2) (Real.exp (-(ρ * τ))) ^ 2 :=
          qInfo_le_tie hq hθ0 hθ1 hφθ hφ1
    _ = 2 * (q - 1) * tie (Real.exp (-(2 * ρ * t))) (Real.exp (-(ρ * τ))) ^ 2 := by rw [hsq]
    _ ≤ 2 * (q - 1) * (τ / (2 * t)) ^ 2 := by
          have := mul_self_le_mul_self hr0 hr
          nlinarith
    _ = (q - 1) / 2 * (τ / t) ^ 2 := by field_simp

/-- At `q = 2` the closed form of this section is the two-letter divergence that §3
derives from the Markov chain. -/
theorem qInfo_two {θ φ : ℝ} (hθ0 : 0 < θ) (hθ1 : θ < 1) (hφ1 : φ ≤ 1) :
    qInfo 2 θ φ = klBin θ φ := by
  have hA : (1 - θ^2) ≠ 0 := by
    have : 0 < 1 - θ^2 := by nlinarith
    exact this.ne'
  rw [klBin_eq hθ0 hθ1 hφ1]
  have h1 : qSig₁ 2 θ φ = θ^2 * (1 - φ) / 2 := by unfold qSig₁; ring
  have h0 : qCoin₁ 2 θ φ = (1 - θ^2)^2 / 8 := by unfold qCoin₁; ring
  have h2 : qSig₁ 2 θ φ / qCoin₁ 2 θ φ = 4 * (θ^2 * (1 - φ)) / (1 - θ^2)^2 := by
    rw [h1, h0]; field_simp; ring
  have h3 : qSig₂ 2 θ φ = 0 := by unfold qSig₂; ring
  unfold qInfo
  rw [h2, h3, h1]; simp

/-- **The ceiling over all rate allocations, any symmetric alphabet.** If `L` independent
sites with arbitrary rates carry total information `κ` about a branch `τ ≤ t`, then
`κ t² ≤ (q - 1) L τ² / 2`. -/
theorem q_ceiling_over_rates {L : ℕ} {q : ℝ} (hq : 2 ≤ q) (ρ : Fin L → ℝ) (hρ : ∀ i, 0 < ρ i)
    {t τ κ : ℝ} (ht : 0 < t) (hτ : 0 ≤ τ) (hτt : τ ≤ t)
    (hκ : κ ≤ ∑ i, qInfo q (Real.exp (-(ρ i * t))) (Real.exp (-(ρ i * τ)))) :
    κ * t ^ 2 ≤ (q - 1) * L * τ ^ 2 / 2 := by
  have hsum : ∑ i, qInfo q (Real.exp (-(ρ i * t))) (Real.exp (-(ρ i * τ)))
      ≤ ∑ _i : Fin L, (q - 1) / 2 * (τ / t) ^ 2 :=
    Finset.sum_le_sum (fun i _ => q_reading_ceiling hq (hρ i) ht hτ hτt)
  rw [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul] at hsum
  have h := hκ.trans hsum
  have ht2 : 0 < t ^ 2 := by positivity
  calc κ * t ^ 2 ≤ (L * ((q - 1) / 2 * (τ / t) ^ 2)) * t ^ 2 :=
        mul_le_mul_of_nonneg_right h ht2.le
    _ = (q - 1) * L * τ ^ 2 / 2 := by field_simp

/-! ## §7  The same function, read three ways -/

/-- **Genealogy over names.** Take sister distance `1 - a` and cousin distance `1 - a φ`.
Then `r` is the extra distance to a cousin, relative to the distance to a sister. -/
theorem tie_eq_genealogy_over_names (a φ : ℝ) :
    tie a φ = ((1 - a * φ) - (1 - a)) / (1 - a) := by
  unfold tie; ring

/-- **Saturation.** Observed distance `1 - exp (-ρ ℓ)` grows more slowly than true distance
`ℓ`, so the extra distance to a cousin relative to a sister is at most `τ / (2 t)`. This is
`tie_le` stated for distances: the lower inequality of the programme, failing at a
quantified rate. -/
theorem saturation {ρ t τ : ℝ} (hρ : 0 < ρ) (ht : 0 < t) (hτ : 0 ≤ τ) :
    ((1 - Real.exp (-(ρ * (2 * t + τ)))) - (1 - Real.exp (-(2 * ρ * t))))
        / (1 - Real.exp (-(2 * ρ * t))) ≤ τ / (2 * t) := by
  have hexp : Real.exp (-(ρ * (2 * t + τ)))
      = Real.exp (-(2 * ρ * t)) * Real.exp (-(ρ * τ)) := by
    rw [← Real.exp_add]; ring_nf
  rw [hexp, ← tie_eq_genealogy_over_names]
  exact tie_le hρ ht hτ

/-- **A site is a bundle of clocks.** If a site relaxes through `k` modes and each
contributes at most `2 r²`, the site carries at most `k / 2 · (τ / t)²`. -/
theorem modes_ceiling {k : ℕ} (lam : Fin k → ℝ) (hlam : ∀ i, 0 < lam i) {t τ : ℝ}
    (ht : 0 < t) (hτ : 0 ≤ τ) :
    ∑ i, 2 * tie (Real.exp (-(2 * lam i * t))) (Real.exp (-(lam i * τ))) ^ 2
      ≤ k / 2 * (τ / t) ^ 2 := by
  have hterm : ∀ i : Fin k,
      2 * tie (Real.exp (-(2 * lam i * t))) (Real.exp (-(lam i * τ))) ^ 2 ≤ (τ / t) ^ 2 / 2 := by
    intro i
    have hr0 : 0 ≤ tie (Real.exp (-(2 * lam i * t))) (Real.exp (-(lam i * τ))) :=
      tie_nonneg (Real.exp_pos _).le (sister_lt_one (hlam i) ht) (branch_le_one (hlam i) hτ)
    have hr := tie_le (hlam i) ht hτ
    have h2 := mul_self_le_mul_self hr0 hr
    have hval : 2 * (τ / (2 * t) * (τ / (2 * t))) = (τ / t) ^ 2 / 2 := by field_simp
    nlinarith
  calc ∑ i, 2 * tie (Real.exp (-(2 * lam i * t))) (Real.exp (-(lam i * τ))) ^ 2
        ≤ ∑ _i : Fin k, (τ / t) ^ 2 / 2 := Finset.sum_le_sum (fun i _ => hterm i)
    _ = k / 2 * (τ / t) ^ 2 := by
        rw [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]; ring

/-- The harmonic mean never exceeds the arithmetic mean: a constrained alphabet always
sits below the free one. -/
theorem hm_le_am {x y : ℝ} (hx : 0 < x) (hy : 0 < y) : hm x y ≤ (x + y) / 2 := by
  unfold hm
  rw [div_le_iff₀ (by positivity)]
  nlinarith [sq_nonneg (x - y)]

/-! ## §8  Reading from a clade -/

/-- Replace each of the four tips by the mean of `n` descendants, each of which keeps a
fraction `c` of its tip. The signal shrinks by `c²`. The names-noise is what arose above
the tips, `c² (1 - a)`, plus what arose inside the clade, `1 - c²`; only the second is
divided by `n`. -/
noncomputable def tieClade (a φ c n : ℝ) : ℝ :=
  c ^ 2 * a * (1 - φ) / (c ^ 2 * (1 - a) + (1 - c ^ 2) / n)

/-- One descendant per clade is just a deeper tip. -/
theorem tieClade_one (a φ c : ℝ) : tieClade a φ c 1 = tie (c ^ 2 * a) φ := by
  unfold tieClade tie
  rw [div_one]
  congr 1
  ring

/-- More descendants never hurt. -/
theorem tieClade_mono {a φ c n m : ℝ} (ha0 : 0 ≤ a) (ha1 : a < 1) (hφ1 : φ ≤ 1)
    (hc0 : 0 < c) (hc1 : c ≤ 1) (hn : 0 < n) (hnm : n ≤ m) :
    tieClade a φ c n ≤ tieClade a φ c m := by
  unfold tieClade
  have hnum : 0 ≤ c ^ 2 * a * (1 - φ) :=
    mul_nonneg (mul_nonneg (sq_nonneg c) ha0) (by linarith)
  have h1c : 0 ≤ 1 - c ^ 2 := by nlinarith
  have hin : (1 - c ^ 2) / m ≤ (1 - c ^ 2) / n := div_le_div_of_nonneg_left h1c hn hnm
  have hbase : 0 < c ^ 2 * (1 - a) := mul_pos (pow_pos hc0 2) (by linarith)
  have hm0 : 0 ≤ (1 - c ^ 2) / m := div_nonneg h1c (hn.trans_le hnm).le
  exact div_le_div_of_nonneg_left hnum (by linarith) (by linarith)

/-- **Averaging recovers the ancestor and no more.** However many descendants are averaged,
the clade reads no better than a single tip placed at the clade's root. -/
theorem tieClade_le_root {a φ c n : ℝ} (ha0 : 0 ≤ a) (ha1 : a < 1) (hφ1 : φ ≤ 1)
    (hc0 : 0 < c) (hc1 : c ≤ 1) (hn : 0 < n) :
    tieClade a φ c n ≤ tie a φ := by
  have h1a : 0 < 1 - a := by linarith
  have hnum : 0 ≤ c ^ 2 * a * (1 - φ) :=
    mul_nonneg (mul_nonneg (sq_nonneg c) ha0) (by linarith)
  have h1c : 0 ≤ 1 - c ^ 2 := by nlinarith
  have hbase : 0 < c ^ 2 * (1 - a) := mul_pos (pow_pos hc0 2) h1a
  have hroot : tie a φ = c ^ 2 * a * (1 - φ) / (c ^ 2 * (1 - a)) := by
    unfold tie
    have hc : c ^ 2 ≠ 0 := (pow_pos hc0 2).ne'
    field_simp
  rw [hroot]
  unfold tieClade
  have hextra : 0 ≤ (1 - c ^ 2) / n := div_nonneg h1c hn.le
  exact div_le_div_of_nonneg_left hnum hbase (by linarith)

end ReadingCeiling

#print axioms ReadingCeiling.binary_reading_ceiling
#print axioms ReadingCeiling.ceiling_over_rates
#print axioms ReadingCeiling.ou_reading_ceiling
#print axioms ReadingCeiling.two_letter_strictAnti
#print axioms ReadingCeiling.q_reading_ceiling
#print axioms ReadingCeiling.q_ceiling_over_rates
#print axioms ReadingCeiling.qInfo_two
#print axioms ReadingCeiling.saturation
#print axioms ReadingCeiling.modes_ceiling
#print axioms ReadingCeiling.tieClade_le_root
