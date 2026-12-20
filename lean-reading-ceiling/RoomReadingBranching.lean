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

namespace RRB

open BigOperators

/-! ## §A  The shape and the odds -/

theorem shape {s h : ℝ} (hs : 0 ≤ s) (hh : 0 < h) :
    s * Real.log (1 + s / h) ≤ s ^ 2 / h := by
  have hpos : 0 < 1 + s / h := by positivity
  have hlog : Real.log (1 + s / h) ≤ s / h := by
    have := Real.log_le_sub_one_of_pos hpos
    linarith
  calc s * Real.log (1 + s / h) ≤ s * (s / h) := mul_le_mul_of_nonneg_left hlog hs
    _ = s ^ 2 / h := by ring

noncomputable def tie (a φ : ℝ) : ℝ := a * (1 - φ) / (1 - a)

theorem tie_nonneg {a φ : ℝ} (ha0 : 0 ≤ a) (ha1 : a < 1) (hφ1 : φ ≤ 1) : 0 ≤ tie a φ :=
  div_nonneg (mul_nonneg ha0 (by linarith)) (by linarith)

theorem sister_lt_one {ρ t : ℝ} (hρ : 0 < ρ) (ht : 0 < t) : Real.exp (-(2 * ρ * t)) < 1 := by
  rw [Real.exp_lt_one_iff]
  have : 0 < 2 * ρ * t := by positivity
  linarith

theorem branch_le_one {ρ τ : ℝ} (hρ : 0 < ρ) (hτ : 0 ≤ τ) : Real.exp (-(ρ * τ)) ≤ 1 := by
  rw [Real.exp_le_one_iff]
  have : 0 ≤ ρ * τ := mul_nonneg hρ.le hτ
  linarith

theorem tie_le {ρ t τ : ℝ} (hρ : 0 < ρ) (ht : 0 < t) (hτ : 0 ≤ τ) :
    tie (Real.exp (-(2 * ρ * t))) (Real.exp (-(ρ * τ))) ≤ τ / (2 * t) := by
  have ha_pos : 0 < Real.exp (-(2 * ρ * t)) := Real.exp_pos _
  have ha1 := sister_lt_one hρ ht
  have hmul : Real.exp (-(2 * ρ * t)) * Real.exp (2 * ρ * t) = 1 := by
    rw [← Real.exp_add]; simp
  have h1 : Real.exp (-(2 * ρ * t)) * (2 * ρ * t) ≤ 1 - Real.exp (-(2 * ρ * t)) := by
    have h := Real.add_one_le_exp (2 * ρ * t)
    have := mul_le_mul_of_nonneg_left h ha_pos.le
    nlinarith
  have h2 : 1 - Real.exp (-(ρ * τ)) ≤ ρ * τ := by
    have h := Real.add_one_le_exp (-(ρ * τ))
    linarith
  unfold tie
  rw [div_le_div_iff₀ (by linarith) (by positivity)]
  have hat : 0 ≤ Real.exp (-(2 * ρ * t)) * (2 * t) := by positivity
  nlinarith [mul_nonneg (sub_nonneg.2 h2) hat, mul_nonneg hτ (sub_nonneg.2 h1)]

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
  simp [pat2, ch2, st, coin2, sig2]; ring
theorem pat2_FFTT (p θ φ : ℝ) : pat2 p θ φ false false true true = coin2 p θ φ + sig2 p θ φ := by
  simp [pat2, ch2, st, coin2, sig2]; ring
theorem pat2_TFTF (p θ φ : ℝ) : pat2 p θ φ true false true false = coin2 p θ φ := by
  simp [pat2, ch2, st, coin2]; ring
theorem pat2_FTFT (p θ φ : ℝ) : pat2 p θ φ false true false true = coin2 p θ φ := by
  simp [pat2, ch2, st, coin2]; ring
theorem pat2_TTFT (p θ φ : ℝ) :
    pat2 p θ φ true true false true = pat2 p θ φ true false true true := by
  simp [pat2, ch2, st]; ring
theorem pat2_FTFF (p θ φ : ℝ) :
    pat2 p θ φ false true false false = pat2 p θ φ false false true false := by
  simp [pat2, ch2, st]; ring

/-- Divergence between the tree `uv | wz` and the tree `uw | vz` for one site. -/
noncomputable def kl2 (p θ φ : ℝ) : ℝ :=
  ∑ u : Bool, ∑ v : Bool, ∑ w : Bool, ∑ z : Bool,
    pat2 p θ φ u v w z * Real.log (pat2 p θ φ u v w z / pat2 p θ φ u w v z)

theorem mul_log_div_self (x : ℝ) : x * Real.log (x / x) = 0 := by
  by_cases hx : x = 0
  · simp [hx]
  · simp [div_self hx]

theorem coin2_pos {p θ φ : ℝ} (hp0 : 0 < p) (hp1 : p < 1) (hθ0 : 0 ≤ θ) (hθ1 : θ < 1)
    (hφ0 : 0 ≤ φ) : 0 < coin2 p θ φ := by
  have hpq : 0 < p * (1 - p) := mul_pos hp0 (by linarith)
  have hA : 0 < 1 - θ ^ 2 := by nlinarith
  have h1 : 0 < (p * (1 - p)) ^ 2 * (1 - θ ^ 2) ^ 2 := by positivity
  have h2 : 0 ≤ φ * (p * (1 - p)) * (1 - 2 * p) ^ 2 * θ ^ 2 * (1 - θ) ^ 2 := by positivity
  unfold coin2; linarith

/-- **Exact information of a two-letter site with any preference:** twice the shape,
`KL = 2 e log (1 + e / h)`. -/
theorem kl2_eq {p θ φ : ℝ} (hp0 : 0 < p) (hp1 : p < 1) (hθ0 : 0 ≤ θ) (hθ1 : θ < 1)
    (hφ0 : 0 ≤ φ) (hφ1 : φ ≤ 1) :
    kl2 p θ φ = 2 * (sig2 p θ φ * Real.log (1 + sig2 p θ φ / coin2 p θ φ)) := by
  have hh := coin2_pos hp0 hp1 hθ0 hθ1 hφ0
  have he : 0 ≤ sig2 p θ φ := by
    have : 0 ≤ p * (1 - p) := mul_nonneg hp0.le (by linarith)
    have : 0 ≤ 1 - φ := by linarith
    unfold sig2; positivity
  have hsum : 0 < coin2 p θ φ + sig2 p θ φ := by linarith
  have hratio : (coin2 p θ φ + sig2 p θ φ) / coin2 p θ φ = 1 + sig2 p θ φ / coin2 p θ φ := by
    field_simp
  have hinv : coin2 p θ φ / (coin2 p θ φ + sig2 p θ φ)
      = (1 + sig2 p θ φ / coin2 p θ φ)⁻¹ := by
    rw [← hratio, inv_div]
  unfold kl2
  simp only [Fintype.sum_bool]
  rw [pat2_TTFF, pat2_FFTT, pat2_TFTF, pat2_FTFT, pat2_TTFT, pat2_FTFF]
  simp only [mul_log_div_self, hratio, hinv, Real.log_inv]
  ring

/-- **Two-letter ceiling, any preference, in the shape of §A:** information ≤ `2 r²`. -/
theorem kl2_le_tie {p θ φ : ℝ} (hp0 : 0 < p) (hp1 : p < 1) (hθ0 : 0 ≤ θ) (hθ1 : θ < 1)
    (hφ0 : 0 ≤ φ) (hφ1 : φ ≤ 1) : kl2 p θ φ ≤ 2 * tie (θ ^ 2) φ ^ 2 := by
  have hh := coin2_pos hp0 hp1 hθ0 hθ1 hφ0
  have hpq : 0 < p * (1 - p) := mul_pos hp0 (by linarith)
  have hA : 0 < 1 - θ ^ 2 := by nlinarith
  have he : 0 ≤ sig2 p θ φ := by
    have : 0 ≤ 1 - φ := by linarith
    unfold sig2; positivity
  rw [kl2_eq hp0 hp1 hθ0 hθ1 hφ0 hφ1]
  have key := shape he hh
  -- coincidence is at least its first term
  have hbase : 0 < (p * (1 - p)) ^ 2 * (1 - θ ^ 2) ^ 2 := by positivity
  have hlow : (p * (1 - p)) ^ 2 * (1 - θ ^ 2) ^ 2 ≤ coin2 p θ φ := by
    have h2 : 0 ≤ φ * (p * (1 - p)) * (1 - 2 * p) ^ 2 * θ ^ 2 * (1 - θ) ^ 2 := by positivity
    unfold coin2; linarith
  have hstep : sig2 p θ φ ^ 2 / coin2 p θ φ
      ≤ sig2 p θ φ ^ 2 / ((p * (1 - p)) ^ 2 * (1 - θ ^ 2) ^ 2) :=
    div_le_div_of_nonneg_left (sq_nonneg _) hbase hlow
  have hval : sig2 p θ φ ^ 2 / ((p * (1 - p)) ^ 2 * (1 - θ ^ 2) ^ 2) = tie (θ ^ 2) φ ^ 2 := by
    unfold sig2 tie
    have hp' : p ≠ 0 := hp0.ne'
    have hq' : 1 - p ≠ 0 := by
      have : 0 < 1 - p := by linarith
      exact this.ne'
    have hA' : 1 - θ ^ 2 ≠ 0 := hA.ne'
    field_simp
  linarith

/-- **The two-letter reading ceiling for every preference and every rate.** -/
theorem two_letter_reading_ceiling {p ρ t τ : ℝ} (hp0 : 0 < p) (hp1 : p < 1) (hρ : 0 < ρ)
    (ht : 0 < t) (hτ : 0 ≤ τ) :
    kl2 p (Real.exp (-(ρ * t))) (Real.exp (-(ρ * τ))) ≤ (τ / t) ^ 2 / 2 := by
  have hθ0 : 0 ≤ Real.exp (-(ρ * t)) := (Real.exp_pos _).le
  have hθ1 : Real.exp (-(ρ * t)) < 1 := by
    rw [Real.exp_lt_one_iff]
    have : 0 < ρ * t := by positivity
    linarith
  have hφ0 : 0 ≤ Real.exp (-(ρ * τ)) := (Real.exp_pos _).le
  have hφ1 := branch_le_one hρ hτ
  have hsq : Real.exp (-(ρ * t)) ^ 2 = Real.exp (-(2 * ρ * t)) := by
    rw [sq, ← Real.exp_add]; ring_nf
  have hr0 : 0 ≤ tie (Real.exp (-(2 * ρ * t))) (Real.exp (-(ρ * τ))) :=
    tie_nonneg (Real.exp_pos _).le (sister_lt_one hρ ht) hφ1
  have hr := tie_le hρ ht hτ
  calc kl2 p (Real.exp (-(ρ * t))) (Real.exp (-(ρ * τ)))
        ≤ 2 * tie (Real.exp (-(ρ * t)) ^ 2) (Real.exp (-(ρ * τ))) ^ 2 :=
          kl2_le_tie hp0 hp1 hθ0 hθ1 hφ0 hφ1
    _ = 2 * tie (Real.exp (-(2 * ρ * t))) (Real.exp (-(ρ * τ))) ^ 2 := by rw [hsq]
    _ ≤ 2 * (τ / (2 * t)) ^ 2 := by
          have := mul_self_le_mul_self hr0 hr
          nlinarith
    _ = (τ / t) ^ 2 / 2 := by field_simp

/-! ## §C  The testing inequality -/

/-- **Every reader.** `P` and `Q` are two laws on a finite set of possible data. A reader
is any set `A` of data on which it answers "the first tree". Its two error probabilities
add up to at least half the squared affinity. -/
theorem every_reader {Ω : Type*} [Fintype Ω] [DecidableEq Ω] (P Q : Ω → ℝ)
    (hP : ∀ ω, 0 ≤ P ω) (hQ : ∀ ω, 0 ≤ Q ω) (hP1 : ∑ ω, P ω = 1) (hQ1 : ∑ ω, Q ω = 1)
    (A : Finset Ω) :
    (∑ ω, Real.sqrt (P ω * Q ω)) ^ 2 / 2 ≤ ∑ ω ∈ Aᶜ, P ω + ∑ ω ∈ A, Q ω := by
  -- the errors dominate the overlap  Σ min (P, Q)
  have hover : ∑ ω, min (P ω) (Q ω) ≤ ∑ ω ∈ Aᶜ, P ω + ∑ ω ∈ A, Q ω := by
    have hsplit : ∑ ω, min (P ω) (Q ω)
        = ∑ ω ∈ A, min (P ω) (Q ω) + ∑ ω ∈ Aᶜ, min (P ω) (Q ω) :=
      (Finset.sum_add_sum_compl A _).symm
    have h1 : ∑ ω ∈ A, min (P ω) (Q ω) ≤ ∑ ω ∈ A, Q ω :=
      Finset.sum_le_sum (fun ω _ => min_le_right _ _)
    have h2 : ∑ ω ∈ Aᶜ, min (P ω) (Q ω) ≤ ∑ ω ∈ Aᶜ, P ω :=
      Finset.sum_le_sum (fun ω _ => min_le_left _ _)
    linarith
  -- Cauchy–Schwarz on √min · √max
  have hmin0 : ∀ ω, 0 ≤ min (P ω) (Q ω) := fun ω => le_min (hP ω) (hQ ω)
  have hmax0 : ∀ ω, 0 ≤ max (P ω) (Q ω) := fun ω => le_max_of_le_left (hP ω)
  have hfac : ∀ ω, Real.sqrt (P ω * Q ω)
      = Real.sqrt (min (P ω) (Q ω)) * Real.sqrt (max (P ω) (Q ω)) := by
    intro ω
    rw [← Real.sqrt_mul (hmin0 ω), min_mul_max]
  have hCS : (∑ ω, Real.sqrt (P ω * Q ω)) ^ 2
      ≤ (∑ ω, min (P ω) (Q ω)) * (∑ ω, max (P ω) (Q ω)) := by
    have h := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ
      (fun ω => Real.sqrt (min (P ω) (Q ω))) (fun ω => Real.sqrt (max (P ω) (Q ω)))
    simp only [Real.sq_sqrt (hmin0 _), Real.sq_sqrt (hmax0 _)] at h
    simpa only [hfac] using h
  have hmax2 : ∑ ω, max (P ω) (Q ω) ≤ 2 := by
    have : ∑ ω, max (P ω) (Q ω) ≤ ∑ ω, (P ω + Q ω) :=
      Finset.sum_le_sum (fun ω _ => max_le (by linarith [hQ ω]) (by linarith [hP ω]))
    rw [Finset.sum_add_distrib, hP1, hQ1] at this
    linarith
  have hmin_nonneg : 0 ≤ ∑ ω, min (P ω) (Q ω) := Finset.sum_nonneg (fun ω _ => hmin0 ω)
  have : (∑ ω, Real.sqrt (P ω * Q ω)) ^ 2 ≤ (∑ ω, min (P ω) (Q ω)) * 2 :=
    hCS.trans (mul_le_mul_of_nonneg_left hmax2 hmin_nonneg)
  linarith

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
  have hk : 0 < b * c ^ 2 := by positivity
  have hk' : b * c ^ 2 ≠ 0 := hk.ne'
  induction n with
  | zero => simp [noise]
  | succ n ih =>
    have hstep : noise b c (n + 1) * (b * c ^ 2 - 1) * (b * c ^ 2) ^ (n + 1)
        = ((1 - c ^ 2) * (b * c ^ 2 - 1) + noise b c n * (b * c ^ 2 - 1)) * (b * c ^ 2) ^ n := by
      simp only [noise, pow_succ]
      field_simp
    have hp : (b * c ^ 2) ^ (n + 1) = (b * c ^ 2) ^ n * (b * c ^ 2) := pow_succ _ _
    rw [hstep, hp]
    linear_combination ih

theorem noise_nonneg {b c : ℝ} (hb : 0 < b) (hc0 : 0 < c) (hc1 : c ≤ 1) (n : ℕ) :
    0 ≤ noise b c n := by
  induction n with
  | zero => simp [noise]
  | succ n ih =>
    have h1 : 0 ≤ 1 - c ^ 2 := by nlinarith
    simp only [noise]
    exact div_nonneg (by linarith) (by positivity)

/-- **Above the threshold the record survives at every depth.** If `b c² > 1`, the noise
never exceeds `(1 - c²) / (b c² - 1)`, however deep the clade. -/
theorem noise_bounded {b c : ℝ} (hb : 0 < b) (hc0 : 0 < c) (hc1 : c ≤ 1)
    (hks : 1 < b * c ^ 2) (n : ℕ) : noise b c n ≤ (1 - c ^ 2) / (b * c ^ 2 - 1) := by
  have hk : 0 < b * c ^ 2 := by positivity
  have hk1 : 0 < b * c ^ 2 - 1 := by linarith
  have h1 : 0 ≤ 1 - c ^ 2 := by nlinarith
  induction n with
  | zero => simp only [noise]; exact div_nonneg h1 hk1.le
  | succ n ih =>
    simp only [noise]
    rw [div_le_div_iff₀ hk hk1]
    have hfix : (1 - c ^ 2) / (b * c ^ 2 - 1) * (b * c ^ 2 - 1) = 1 - c ^ 2 :=
      div_mul_cancel₀ _ hk1.ne'
    nlinarith [mul_le_mul_of_nonneg_right ih hk1.le]

/-- **At or below the threshold the record is lost.** If `b c² ≤ 1`, each level adds at
least the child's own drift, so the noise grows without bound. -/
theorem noise_grows {b c : ℝ} (hb : 0 < b) (hc0 : 0 < c) (hc1 : c ≤ 1)
    (hks : b * c ^ 2 ≤ 1) (n : ℕ) : n * (1 - c ^ 2) ≤ noise b c n := by
  have hk : 0 < b * c ^ 2 := by positivity
  have h1 : 0 ≤ 1 - c ^ 2 := by nlinarith
  induction n with
  | zero => simp [noise]
  | succ n ih =>
    simp only [noise]
    rw [le_div_iff₀ hk]
    have hnum : 0 ≤ (1 - c ^ 2) + noise b c n := by
      have := noise_nonneg hb hc0 hc1 n; linarith
    have hn : (0 : ℝ) ≤ n := Nat.cast_nonneg n
    push_cast
    nlinarith [mul_le_mul_of_nonneg_left hks hnum, mul_nonneg hn h1]

theorem noise_unbounded {b c : ℝ} (hb : 0 < b) (hc0 : 0 < c) (hc1 : c < 1)
    (hks : b * c ^ 2 ≤ 1) (M : ℝ) : ∃ n : ℕ, M < noise b c n := by
  have h1 : 0 < 1 - c ^ 2 := by nlinarith
  obtain ⟨n, hn⟩ := exists_nat_gt (M / (1 - c ^ 2))
  refine ⟨n, lt_of_lt_of_le ?_ (noise_grows hb hc0 hc1.le hks n)⟩
  rw [div_lt_iff₀ h1] at hn
  exact hn

/-- **Kesten–Stigum, in rates.** With `b = exp (β s)` children per level and retention
`c = exp (-ρ s)` per level, the threshold `b c² > 1` is exactly `β > 2 ρ`. -/
theorem threshold_iff {β ρ s : ℝ} (hs : 0 < s) :
    1 < Real.exp (β * s) * Real.exp (-(ρ * s)) ^ 2 ↔ 2 * ρ < β := by
  have h : Real.exp (β * s) * Real.exp (-(ρ * s)) ^ 2 = Real.exp ((β - 2 * ρ) * s) := by
    rw [sq, ← Real.exp_add, ← Real.exp_add]; ring_nf
  rw [h, Real.one_lt_exp_iff]
  constructor
  · intro hpos
    by_contra hcon
    have : (β - 2 * ρ) * s ≤ 0 := mul_nonpos_of_nonpos_of_nonneg (by linarith) hs.le
    linarith
  · intro hlt
    exact mul_pos (by linarith) hs

/-- Reading through noisy tips: noise `σ` on each tip adds to the names-noise. -/
noncomputable def tieNoisy (a φ σ : ℝ) : ℝ := a * (1 - φ) / (1 - a + σ)

theorem tieNoisy_zero (a φ : ℝ) : tieNoisy a φ 0 = tie a φ := by
  unfold tieNoisy tie; simp

/-- **Above the threshold a clade reads a split at every depth**, with the genealogy-over-
names ratio bounded below by a positive constant independent of the clade's depth. -/
theorem reading_survives {a φ b c : ℝ} (ha0 : 0 ≤ a) (ha1 : a < 1) (hφ1 : φ ≤ 1)
    (hb : 0 < b) (hc0 : 0 < c) (hc1 : c ≤ 1) (hks : 1 < b * c ^ 2) (n : ℕ) :
    tieNoisy a φ ((1 - c ^ 2) / (b * c ^ 2 - 1)) ≤ tieNoisy a φ (noise b c n) := by
  unfold tieNoisy
  have hnum : 0 ≤ a * (1 - φ) := mul_nonneg ha0 (by linarith)
  have hσ := noise_nonneg hb hc0 hc1 n
  exact div_le_div_of_nonneg_left hnum (by linarith) (by linarith [noise_bounded hb hc0 hc1 hks n])

/-- **Below the threshold a deep enough clade reads nothing.** -/
theorem reading_dies {a φ b c ε : ℝ} (ha0 : 0 ≤ a) (ha1 : a < 1) (hφ1 : φ ≤ 1)
    (hb : 0 < b) (hc0 : 0 < c) (hc1 : c < 1) (hks : b * c ^ 2 ≤ 1) (hε : 0 < ε) :
    ∃ n : ℕ, tieNoisy a φ (noise b c n) ≤ ε := by
  obtain ⟨n, hn⟩ := noise_unbounded hb hc0 hc1 hks (a * (1 - φ) / ε)
  refine ⟨n, ?_⟩
  have hnum : 0 ≤ a * (1 - φ) := mul_nonneg ha0 (by linarith)
  have hσpos : 0 < noise b c n := lt_of_le_of_lt (div_nonneg hnum hε.le) hn
  unfold tieNoisy
  rw [div_le_iff₀ (by linarith)]
  rw [div_lt_iff₀ hε] at hn
  nlinarith [mul_pos hε (by linarith : (0 : ℝ) < 1 - a)]

/-! ## §E  Independent sites: from one site to a whole alignment -/

theorem sqrt_prod_nonneg {ι : Type*} (s : Finset ι) (f : ι → ℝ) (hf : ∀ i, 0 ≤ f i) :
    Real.sqrt (∏ i ∈ s, f i) = ∏ i ∈ s, Real.sqrt (f i) := by
  rw [Real.sqrt_eq_iff_mul_self_eq (Finset.prod_nonneg (fun i _ => hf i))
    (Finset.prod_nonneg (fun i _ => Real.sqrt_nonneg _)), ← Finset.prod_mul_distrib]
  exact Finset.prod_congr rfl (fun i _ => (Real.mul_self_sqrt (hf i)).symm)

/-- Affinity multiplies across independent sites. -/
theorem affinity_prod {L : ℕ} {α : Type*} [Fintype α] [DecidableEq α] (P Q : Fin L → α → ℝ)
    (hP : ∀ i a, 0 ≤ P i a) (hQ : ∀ i a, 0 ≤ Q i a) :
    ∑ ω : Fin L → α, Real.sqrt ((∏ i, P i (ω i)) * (∏ i, Q i (ω i)))
      = ∏ i, ∑ a, Real.sqrt (P i a * Q i a) := by
  rw [Fintype.prod_sum]
  refine Finset.sum_congr rfl (fun ω _ => ?_)
  rw [← Finset.prod_mul_distrib, sqrt_prod_nonneg _ _ (fun i => mul_nonneg (hP i _) (hQ i _))]

theorem mass_prod {L : ℕ} {α : Type*} [Fintype α] [DecidableEq α] (P : Fin L → α → ℝ)
    (hP1 : ∀ i, ∑ a, P i a = 1) : ∑ ω : Fin L → α, ∏ i, P i (ω i) = 1 := by
  rw [← Fintype.prod_sum]
  exact Finset.prod_eq_one (fun i _ => hP1 i)

theorem prod_ge_one_sub_sum {ι : Type*} [DecidableEq ι] (s : Finset ι) (y : ι → ℝ)
    (h0 : ∀ i, 0 ≤ y i) (h1 : ∀ i, y i ≤ 1) : 1 - ∑ i ∈ s, (1 - y i) ≤ ∏ i ∈ s, y i := by
  refine Finset.induction_on s ?_ ?_
  · simp
  · intro a s ha ih
    rw [Finset.sum_insert ha, Finset.prod_insert ha]
    have hS0 : 0 ≤ ∑ i ∈ s, (1 - y i) := Finset.sum_nonneg (fun i _ => by linarith [h1 i])
    nlinarith [mul_le_mul_of_nonneg_left ih (h0 a), mul_nonneg hS0 (sub_nonneg.2 (h1 a))]

/-- Divergence controls affinity: `1 - KL / 2 ≤ Σ √(P Q)`. One use of `log x ≤ x - 1`. -/
theorem affinity_ge_of_kl {Ω : Type*} [Fintype Ω] (P Q : Ω → ℝ) (hP : ∀ ω, 0 < P ω)
    (hQ : ∀ ω, 0 < Q ω) (hP1 : ∑ ω, P ω = 1) :
    1 - (∑ ω, P ω * Real.log (P ω / Q ω)) / 2 ≤ ∑ ω, Real.sqrt (P ω * Q ω) := by
  have hterm : ∀ ω, P ω - P ω * Real.log (P ω / Q ω) / 2 ≤ Real.sqrt (P ω * Q ω) := by
    intro ω
    have hp := hP ω
    have hq := hQ ω
    have hqp : 0 < Q ω / P ω := div_pos hq hp
    obtain ⟨x, hx⟩ : ∃ x, x = Real.sqrt (Q ω / P ω) := ⟨_, rfl⟩
    have hxpos : 0 < x := by rw [hx]; exact Real.sqrt_pos.mpr hqp
    have hlog : Real.log x ≤ x - 1 := Real.log_le_sub_one_of_pos hxpos
    have hlogx : Real.log x = -Real.log (P ω / Q ω) / 2 := by
      rw [hx, Real.log_sqrt hqp.le, Real.log_div hq.ne' hp.ne', Real.log_div hp.ne' hq.ne']
      ring
    have hx2 : x * x = Q ω / P ω := by rw [hx]; exact Real.mul_self_sqrt hqp.le
    have hsq : Real.sqrt (P ω * Q ω) = P ω * x := by
      rw [Real.sqrt_eq_iff_mul_self_eq (mul_nonneg hp.le hq.le) (mul_nonneg hp.le hxpos.le)]
      have : P ω * x * (P ω * x) = P ω * P ω * (x * x) := by ring
      rw [this, hx2]
      field_simp
    rw [hsq]
    nlinarith [mul_le_mul_of_nonneg_left hlog hp.le]
  calc 1 - (∑ ω, P ω * Real.log (P ω / Q ω)) / 2
      = ∑ ω, (P ω - P ω * Real.log (P ω / Q ω) / 2) := by
        have hrew : ∀ ω, P ω - P ω * Real.log (P ω / Q ω) / 2
            = P ω - (1 / 2) * (P ω * Real.log (P ω / Q ω)) := fun ω => by ring
        rw [Finset.sum_congr rfl (fun ω _ => hrew ω), Finset.sum_sub_distrib,
          ← Finset.mul_sum, hP1]
        ring
    _ ≤ ∑ ω, Real.sqrt (P ω * Q ω) := Finset.sum_le_sum (fun ω _ => hterm ω)

theorem affinity_le_one {Ω : Type*} [Fintype Ω] (P Q : Ω → ℝ) (hP : ∀ ω, 0 ≤ P ω)
    (hQ : ∀ ω, 0 ≤ Q ω) (hP1 : ∑ ω, P ω = 1) (hQ1 : ∑ ω, Q ω = 1) :
    ∑ ω, Real.sqrt (P ω * Q ω) ≤ 1 := by
  have hterm : ∀ ω, Real.sqrt (P ω * Q ω) ≤ (P ω + Q ω) / 2 := by
    intro ω
    rw [Real.sqrt_le_iff]
    exact ⟨by linarith [hP ω, hQ ω], by nlinarith [sq_nonneg (P ω - Q ω)]⟩
  calc ∑ ω, Real.sqrt (P ω * Q ω) ≤ ∑ ω, (P ω + Q ω) / 2 :=
        Finset.sum_le_sum (fun ω _ => hterm ω)
    _ = 1 := by
        have hrew : ∀ ω, (P ω + Q ω) / 2 = (1 / 2) * (P ω + Q ω) := fun ω => by ring
        rw [Finset.sum_congr rfl (fun ω _ => hrew ω), ← Finset.mul_sum,
          Finset.sum_add_distrib, hP1, hQ1]
        norm_num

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
  have hP0 : ∀ i a, 0 ≤ P i a := fun i a => (hP i a).le
  have hQ0 : ∀ i a, 0 ≤ Q i a := fun i a => (hQ i a).le
  have hr := every_reader (fun ω : Fin L → α => ∏ i, P i (ω i)) (fun ω => ∏ i, Q i (ω i))
    (fun ω => Finset.prod_nonneg (fun i _ => hP0 i _))
    (fun ω => Finset.prod_nonneg (fun i _ => hQ0 i _)) (mass_prod P hP1) (mass_prod Q hQ1) A
  rw [affinity_prod P Q hP0 hQ0] at hr
  have hy0 : ∀ i, 0 ≤ ∑ a, Real.sqrt (P i a * Q i a) :=
    fun i => Finset.sum_nonneg (fun a _ => Real.sqrt_nonneg _)
  have hy1 : ∀ i, ∑ a, Real.sqrt (P i a * Q i a) ≤ 1 :=
    fun i => affinity_le_one _ _ (hP0 i) (hQ0 i) (hP1 i) (hQ1 i)
  have hsite : ∀ i, 1 - ∑ a, Real.sqrt (P i a * Q i a) ≤ κ / 2 := by
    intro i
    have := affinity_ge_of_kl (P i) (Q i) (hP i) (hQ i) (hP1 i)
    linarith [hκ i]
  have hprod := prod_ge_one_sub_sum Finset.univ
    (fun i : Fin L => ∑ a, Real.sqrt (P i a * Q i a)) hy0 hy1
  have hsum : ∑ i : Fin L, (1 - ∑ a, Real.sqrt (P i a * Q i a)) ≤ L * (κ / 2) := by
    calc ∑ i : Fin L, (1 - ∑ a, Real.sqrt (P i a * Q i a))
        ≤ ∑ _i : Fin L, κ / 2 := Finset.sum_le_sum (fun i _ => hsite i)
      _ = L * (κ / 2) := by
          rw [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  have hlow : 1 - L * κ / 2 ≤ ∏ i, ∑ a, Real.sqrt (P i a * Q i a) := by linarith
  have hnn : 0 ≤ 1 - L * κ / 2 := by linarith
  have hsq := mul_self_le_mul_self hnn hlow
  nlinarith [hr]

/-! ## §F  A two-letter alignment: from the chain to the error of any reader -/

theorem st_pos {p : ℝ} (hp0 : 0 < p) (hp1 : p < 1) (y : Bool) : 0 < st p y := by
  cases y <;> simp [st] <;> linarith

theorem st_le_one {p : ℝ} (hp0 : 0 < p) (hp1 : p < 1) (y : Bool) : st p y ≤ 1 := by
  cases y <;> simp [st] <;> linarith

theorem ch2_pos {p θ : ℝ} (hp0 : 0 < p) (hp1 : p < 1) (hθ0 : 0 ≤ θ) (hθ1 : θ < 1)
    (x y : Bool) : 0 < ch2 p θ x y := by
  have hs := st_pos hp0 hp1 y
  have hs1 := st_le_one hp0 hp1 y
  unfold ch2
  by_cases h : x = y
  · rw [ite_eq_left h]
    nlinarith [mul_nonneg (sub_nonneg.2 hs1) hθ0]
  · rw [ite_eq_right h]
    nlinarith [mul_pos hs (sub_pos.2 hθ1)]

theorem pat2_pos {p θ φ : ℝ} (hp0 : 0 < p) (hp1 : p < 1) (hθ0 : 0 ≤ θ) (hθ1 : θ < 1)
    (hφ0 : 0 ≤ φ) (hφ1 : φ < 1) (u v w z : Bool) : 0 < pat2 p θ φ u v w z := by
  unfold pat2
  refine Finset.sum_pos (fun x _ => ?_) Finset.univ_nonempty
  refine Finset.sum_pos (fun y _ => ?_) Finset.univ_nonempty
  exact mul_pos (mul_pos (mul_pos (mul_pos (mul_pos (st_pos hp0 hp1 x)
    (ch2_pos hp0 hp1 hφ0 hφ1 x y)) (ch2_pos hp0 hp1 hθ0 hθ1 x u))
    (ch2_pos hp0 hp1 hθ0 hθ1 x v)) (ch2_pos hp0 hp1 hθ0 hθ1 y w)) (ch2_pos hp0 hp1 hθ0 hθ1 y z)

/-- A leaf pattern at one site. -/
abbrev Pattern := Bool × Bool × Bool × Bool

/-- Law of a site's pattern on the tree `uv | wz`. -/
noncomputable def siteP (p θ φ : ℝ) (x : Pattern) : ℝ :=
  pat2 p θ φ x.1 x.2.1 x.2.2.1 x.2.2.2

/-- Law of a site's pattern on the rival tree `uw | vz`. -/
noncomputable def siteQ (p θ φ : ℝ) (x : Pattern) : ℝ :=
  pat2 p θ φ x.1 x.2.2.1 x.2.1 x.2.2.2

theorem siteP_mass (p θ φ : ℝ) : ∑ x : Pattern, siteP p θ φ x = 1 := by
  simp [siteP, Fintype.sum_prod_type, pat2, ch2, st]; ring

theorem siteQ_mass (p θ φ : ℝ) : ∑ x : Pattern, siteQ p θ φ x = 1 := by
  simp [siteQ, Fintype.sum_prod_type, pat2, ch2, st]; ring

theorem site_kl (p θ φ : ℝ) :
    ∑ x : Pattern, siteP p θ φ x * Real.log (siteP p θ φ x / siteQ p θ φ x) = kl2 p θ φ := by
  simp only [siteP, siteQ, Fintype.sum_prod_type, kl2]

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
  have hθ0 : ∀ i, 0 ≤ Real.exp (-(ρ i * t)) := fun i => (Real.exp_pos _).le
  have hθ1 : ∀ i, Real.exp (-(ρ i * t)) < 1 := by
    intro i
    rw [Real.exp_lt_one_iff]
    have : 0 < ρ i * t := mul_pos (hρ i) ht
    linarith
  have hφ0 : ∀ i, 0 ≤ Real.exp (-(ρ i * τ)) := fun i => (Real.exp_pos _).le
  have hφ1 : ∀ i, Real.exp (-(ρ i * τ)) < 1 := by
    intro i
    rw [Real.exp_lt_one_iff]
    have : 0 < ρ i * τ := mul_pos (hρ i) hτ
    linarith
  have key := every_reader_independent (κ := (τ / t) ^ 2 / 2)
    (fun i => siteP (p i) (Real.exp (-(ρ i * t))) (Real.exp (-(ρ i * τ))))
    (fun i => siteQ (p i) (Real.exp (-(ρ i * t))) (Real.exp (-(ρ i * τ))))
    (fun i x => pat2_pos (hp0 i) (hp1 i) (hθ0 i) (hθ1 i) (hφ0 i) (hφ1 i) _ _ _ _)
    (fun i x => pat2_pos (hp0 i) (hp1 i) (hθ0 i) (hθ1 i) (hφ0 i) (hφ1 i) _ _ _ _)
    (fun i => siteP_mass _ _ _) (fun i => siteQ_mass _ _ _)
    (fun i => by
      rw [site_kl]
      exact two_letter_reading_ceiling (hp0 i) (hp1 i) (hρ i) ht hτ.le)
    (by linarith) A
  have hrew : (1 - (L : ℝ) * ((τ / t) ^ 2 / 2) / 2) = 1 - L * (τ / t) ^ 2 / 4 := by ring
  rw [hrew] at key
  exact key

end RRB

#print axioms RRB.two_letter_reading_ceiling
#print axioms RRB.every_reader
#print axioms RRB.noise_bounded
#print axioms RRB.noise_unbounded
#print axioms RRB.reading_survives
#print axioms RRB.reading_dies
#print axioms RRB.every_reader_independent
#print axioms RRB.noise_closed
#print axioms RRB.two_letter_every_reader
