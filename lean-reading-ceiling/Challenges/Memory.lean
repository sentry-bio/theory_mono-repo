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

namespace Challenges.Memory

namespace Memory

set_option linter.deprecated false

open BigOperators

/-! ### Kimura's factor -/

/-- Fixation rate of a change of scaled fitness effect `d`, relative to a neutral change. -/
noncomputable def K (d : ℝ) : ℝ := if d = 0 then 1 else d / (1 - Real.exp (-d))

theorem K_zero : K 0 = 1 := by
  sorry
theorem K_pos_of_pos {d : ℝ} (hd : 0 < d) : 0 < K d := by
  sorry
/-- For `x > 0`, a harmful change is fixed at the rate `x / (e^x - 1)` used in Paper II. -/
theorem K_neg_eq {x : ℝ} (hx : x ≠ 0) : K (-x) = x / (Real.exp x - 1) := by
  sorry
theorem K_neg_pos {x : ℝ} (hx : 0 < x) : 0 < K (-x) := by
  sorry
theorem K_pos (d : ℝ) : 0 < K d := by
  sorry
/-- `K x - K (-x) = x`. -/
theorem K_sub (x : ℝ) : K x - K (-x) = x := by
  sorry
theorem aux_exp {d : ℝ} (hd : 0 ≤ d) : 0 ≤ (d - 2) * Real.exp d + d + 2 := by
  sorry
/-- Going and coming back together are never slower than under neutrality. -/
theorem two_le_K_add (d : ℝ) : 2 ≤ K d + K (-d) := by
  sorry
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
    gen Q g i = ∑ a, Q i a * (g a - g i) := by
  sorry
/-- The chain run for a time `t`: `flow Q t g i` is the mean of `g` after time `t` from `i`. -/
noncomputable def flow (Q : ι → ι → ℝ) (t : ℝ) : (ι → ℝ) →L[ℝ] (ι → ℝ) :=
  NormedSpace.exp (t • gen Q)

theorem half_step {Q : ι → ι → ℝ} (hQ : ∀ i j, i ≠ j → 0 ≤ Q i j) {g : ι → ℝ} {D : ℝ}
    (hg : ∀ i j, g i - g j ≤ D) {i j : ι} (hij : i ≠ j) :
    ∑ a, Q i a * (g a - g i)
      ≤ (∑ a, if a = i then 0 else Q i a) * (D - (g i - g j)) - Q i j * D := by
  sorry
/-- One small step of the chain shrinks every spread by the factor `1 - c/Λ`. -/
theorem step_contract {Q : ι → ι → ℝ} (hQ : ∀ i j, i ≠ j → 0 ≤ Q i j) {c Λ D : ℝ} (hΛ : 0 < Λ)
    (hcΛ : c ≤ Λ)
    (hd : ∀ i j, (∑ a, if a = i then 0 else Q i a) + (∑ a, if a = j then 0 else Q j a) ≤ Λ)
    (hc : ∀ i j, i ≠ j → c ≤ Q i j + Q j i)
    {g : ι → ℝ} (hg : ∀ i j, g i - g j ≤ D) (i j : ι) :
    ((1 + Λ⁻¹ • gen Q) g) i - ((1 + Λ⁻¹ • gen Q) g) j ≤ (1 - c / Λ) * D := by
  sorry
theorem iter_contract {Q : ι → ι → ℝ} (hQ : ∀ i j, i ≠ j → 0 ≤ Q i j) {c Λ D : ℝ} (hΛ : 0 < Λ)
    (hcΛ : c ≤ Λ)
    (hd : ∀ i j, (∑ a, if a = i then 0 else Q i a) + (∑ a, if a = j then 0 else Q j a) ≤ Λ)
    (hc : ∀ i j, i ≠ j → c ≤ Q i j + Q j i)
    {g : ι → ℝ} (hg : ∀ i j, g i - g j ≤ D) (n : ℕ) : ∀ i j,
    (((1 + Λ⁻¹ • gen Q) ^ n) g) i - (((1 + Λ⁻¹ • gen Q) ^ n) g) j ≤ (1 - c / Λ) ^ n * D := by
  sorry
/-- Splitting off the diagonal: `exp (tG) = e^(-tΛ) exp (tΛ (1 + G/Λ))`. -/
theorem exp_split (G : (ι → ℝ) →L[ℝ] (ι → ℝ)) {Λ : ℝ} (hΛ : Λ ≠ 0) (t : ℝ) :
    NormedSpace.exp (t • G)
      = Real.exp (-(t * Λ)) • NormedSpace.exp ((t * Λ) • (1 + Λ⁻¹ • G)) := by
  sorry
/-- Applying an exponential series to a function, read at one state. -/
theorem exp_apply_hasSum (A : (ι → ℝ) →L[ℝ] (ι → ℝ)) (g : ι → ℝ) (i : ι) :
    HasSum (fun n : ℕ => (n.factorial⁻¹ : ℝ) * ((A ^ n) g) i) (NormedSpace.exp A g i) := by
  sorry
/-- **Forgetting.** If any two states meet at rate at least `c`, every spread decays as `e^(-ct)`. -/
theorem forget {Q : ι → ι → ℝ} (hQ : ∀ i j, i ≠ j → 0 ≤ Q i j) {c D : ℝ}
    (hc : ∀ i j, i ≠ j → c ≤ Q i j + Q j i) {t : ℝ} (ht : 0 ≤ t)
    {g : ι → ℝ} (hg : ∀ i j, g i - g j ≤ D) (i j : ι) :
    flow Q t g i - flow Q t g j ≤ Real.exp (-(c * t)) * D := by
  sorry
/-! ### Selection with fixed preferences -/

/-- Substitution rates when letters mutate at rates `M` and have scaled fitnesses `f`. -/
noncomputable def sel (M : ι → ι → ℝ) (f : ι → ℝ) (i j : ι) : ℝ := M i j * K (f j - f i)

theorem sel_nonneg {M : ι → ι → ℝ} {m : ℝ} (hm : 0 ≤ m) (hM : ∀ i j, i ≠ j → m ≤ M i j)
    (f : ι → ℝ) (i j : ι) (hij : i ≠ j) : 0 ≤ sel M f i j := by
  sorry
/-- Whatever the preferences, two letters meet at least at twice the slowest mutation rate. -/
theorem sel_meet {M : ι → ι → ℝ} {m : ℝ} (hm : 0 ≤ m) (hM : ∀ i j, i ≠ j → m ≤ M i j)
    (f : ι → ℝ) (i j : ι) (hij : i ≠ j) : 2 * m ≤ sel M f i j + sel M f j i := by
  sorry
/-- **Letters forget.** With fixed preferences, no selection can make a site forget more slowly
than twice its slowest mutation rate. -/
theorem letters_forget {M : ι → ι → ℝ} {m : ℝ} (hm : 0 ≤ m) (hM : ∀ i j, i ≠ j → m ≤ M i j)
    (f : ι → ℝ) {t : ℝ} (ht : 0 ≤ t) {g : ι → ℝ} {D : ℝ} (hg : ∀ i j, g i - g j ≤ D) (i j : ι) :
    flow (sel M f) t g i - flow (sel M f) t g j ≤ Real.exp (-(2 * m * t)) * D := by
  sorry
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
  sorry
/-! ### Rows of the flow are probability laws -/

/-- Probability of reading `a` after time `t`, starting from `i`. -/
noncomputable def law (Q : ι → ι → ℝ) (t : ℝ) (i a : ι) : ℝ := flow Q t (Pi.single a 1) i

theorem flow_eq_sum (Q : ι → ι → ℝ) (t : ℝ) (g : ι → ℝ) (i : ι) :
    flow Q t g i = ∑ a, law Q t i a * g a := by
  sorry
/-- A function on which the generator acts as a number flows as an exponential. -/
theorem flow_eigen {Q : ι → ι → ℝ} {g : ι → ℝ} {r : ℝ} (hg : gen Q g = (-r) • g) (t : ℝ) (i : ι) :
    flow Q t g i = Real.exp (-(r * t)) * g i := by
  sorry
theorem law_sum (Q : ι → ι → ℝ) (t : ℝ) (i : ι) : ∑ a, law Q t i a = 1 := by
  sorry
theorem law_nonneg {Q : ι → ι → ℝ} (hQ : ∀ i j, i ≠ j → 0 ≤ Q i j) {t : ℝ} (ht : 0 ≤ t) (i a : ι) :
    0 ≤ law Q t i a := by
  sorry
/-- The laws from any two starting letters differ by at most `2 e^(-2mt)` in total. -/
theorem laws_merge {M : ι → ι → ℝ} {m : ℝ} (hm : 0 ≤ m) (hM : ∀ i j, i ≠ j → m ≤ M i j)
    (f : ι → ℝ) {t : ℝ} (ht : 0 ≤ t) (i j : ι) :
    ∑ a, |law (sel M f) t i a - law (sel M f) t j a| ≤ 2 * Real.exp (-(2 * m * t)) := by
  sorry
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
  sorry
theorem pair_fast (μ x : ℝ) :
    gen (pairQ μ x) (fun s => sgn s.1 - sgn s.2)
      = (-(2 * μ * K x)) • (fun s : Bool × Bool => sgn s.1 - sgn s.2) := by
  sorry
/-- Chance that the first site shows letter `c` after time `t`. -/
noncomputable def shows (μ x t : ℝ) (s : Bool × Bool) (c : Bool) : ℝ :=
  flow (pairQ μ x) t (fun r => if r.1 = c then 1 else 0) s

theorem shows_eq (μ x t : ℝ) (s : Bool × Bool) (c : Bool) :
    shows μ x t s c = 1 / 2 + sgn c / 4 * (Real.exp (-(2 * μ * K (-x) * t)) * (sgn s.1 + sgn s.2)
      + Real.exp (-(2 * μ * K x * t)) * (sgn s.1 - sgn s.2)) := by
  sorry
/-- **The clock of an interacting pair.** Starting from a matched pair, the first site still shows
its letter with probability `(1 + e^(-ρt))/2`, exactly as for a lone two-letter site, with
`ρ = 2μ x/(e^x - 1)`: Kimura's filter, where `x` measures the interaction. -/
theorem pair_clock (μ t : ℝ) {x : ℝ} (hx : x ≠ 0) (a : Bool) :
    shows μ x t (a, a) a = (1 + Real.exp (-(2 * μ * (x / (Real.exp x - 1)) * t))) / 2 := by
  sorry
/-- **Reversal when preferences move.** After a change the old letter is back with probability
`(1 - e^(-2μ K(x) t))/2`, so it returns in fewer than half of the cases. -/
theorem moving_reversal (μ x t : ℝ) (a : Bool) :
    shows μ x t (!a, a) a = (1 - Real.exp (-(2 * μ * K x * t))) / 2 := by
  sorry
theorem moving_reversal_lt_half (μ x t : ℝ) (a : Bool) : shows μ x t (!a, a) a < 1 / 2 := by
  sorry
/-- One site with a fixed preference of strength `x` for the letter `true`. -/
noncomputable def soloQ (μ x : ℝ) (s r : Bool) : ℝ :=
  sel (fun _ _ => μ) (fun c => if c then x else 0) s r

/-- **Reversal when the preference is fixed.** After a change the preferred letter is back with
probability `(1 - e^(-μ (K x + K (-x)) t)) / (1 + e^(-x))`, which tends to `1/(1 + e^(-x))`. -/
theorem fixed_reversal (μ t : ℝ) {x : ℝ} :
    flow (soloQ μ x) t (fun c => if c then 1 else 0) false
      = K x / (K x + K (-x)) * (1 - Real.exp (-(μ * (K x + K (-x)) * t))) := by
  sorry
/-- The fixed-preference plateau is `1/(1 + e^(-x))`. -/
theorem fixed_plateau {x : ℝ} (hx : x ≠ 0) : K x / (K x + K (-x)) = 1 / (1 + Real.exp (-x)) := by
  sorry
/-- A pair can remember for as long as one likes: the clock falls below any positive rate. -/
theorem pair_clock_slow {x : ℝ} (hx : 0 < x) : x / (Real.exp x - 1) ≤ 2 / x := by
  sorry
end Memory

end Challenges.Memory
