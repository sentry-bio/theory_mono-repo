/-
  MemoryDepth.lean: with fixed preferences, no reader of any kind sees past a depth of order log L.

  Two trees on four leaves differ only in which pairs of leaves share a parent. When each leaf's
  law hardly depends on its parent, both trees look like four independent leaves, up to an error
  of second order. With `letters_forget` this gives `fixed_preferences_every_reader` and
  `fixed_preferences_depth`: depth at most log (72 L / (1 - sqrt (2e))) / (4 m).
-/
import Memory

namespace Challenges.MemoryDepth

namespace Memory

open _root_.Memory

open BigOperators

set_option linter.unusedSectionVars false
set_option linter.deprecated false

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

abbrev Pat (ι : Type*) := ι × ι × ι × ι

theorem sum4 (f g h k : ι → ℝ) :
    ∑ p : Pat ι, f p.1 * g p.2.1 * h p.2.2.1 * k p.2.2.2
      = (∑ a, f a) * (∑ a, g a) * (∑ a, h a) * (∑ a, k a) := by
  sorry
theorem abs4 (f g h k : ι → ℝ) :
    ∑ p : Pat ι, |f p.1 * g p.2.1 * h p.2.2.1 * k p.2.2.2|
      = (∑ a, |f a|) * (∑ a, |g a|) * (∑ a, |h a|) * (∑ a, |k a|) := by
  sorry
theorem abs11 (a b c d e f g h i j k : ℝ) :
    |a + b + c + d + e + f + g + h + i + j + k|
      ≤ |a| + |b| + |c| + |d| + |e| + |f| + |g| + |h| + |i| + |j| + |k| := by
  sorry
/-- What is left of a product of four perturbed laws after the constant and linear parts. -/
def rest (b d₁ d₂ d₃ d₄ : ι → ℝ) (p : Pat ι) : ℝ :=
  (b p.1 + d₁ p.1) * (b p.2.1 + d₂ p.2.1) * (b p.2.2.1 + d₃ p.2.2.1) * (b p.2.2.2 + d₄ p.2.2.2)
    - b p.1 * b p.2.1 * b p.2.2.1 * b p.2.2.2
    - d₁ p.1 * b p.2.1 * b p.2.2.1 * b p.2.2.2 - b p.1 * d₂ p.2.1 * b p.2.2.1 * b p.2.2.2
    - b p.1 * b p.2.1 * d₃ p.2.2.1 * b p.2.2.2 - b p.1 * b p.2.1 * b p.2.2.1 * d₄ p.2.2.2

theorem rest_small {b d₁ d₂ d₃ d₄ : ι → ℝ} {η : ℝ} (hb : ∑ a, |b a| = 1)
    (h1 : ∑ a, |d₁ a| ≤ η) (h2 : ∑ a, |d₂ a| ≤ η) (h3 : ∑ a, |d₃ a| ≤ η) (h4 : ∑ a, |d₄ a| ≤ η) :
    ∑ p : Pat ι, |rest b d₁ d₂ d₃ d₄ p| ≤ 6 * η ^ 2 + 4 * η ^ 3 + η ^ 4 := by
  sorry
/-- The law of the four leaves when leaf `i` hangs from the ancestor picked by `cᵢ`. -/
noncomputable def leaves (J A : ι → ι → ℝ) (c₁ c₂ c₃ c₄ : ι → ι → ι) (p : Pat ι) : ℝ :=
  ∑ x, ∑ y, J x y * (A (c₁ x y) p.1 * A (c₂ x y) p.2.1 * A (c₃ x y) p.2.2.1 * A (c₄ x y) p.2.2.2)

/-- Any such tree is close to four independent leaves with common law `b`. -/
theorem leaves_close {J A : ι → ι → ℝ} {b : ι → ℝ} {η : ℝ} (hJ : ∀ x y, 0 ≤ J x y)
    (hJ1 : ∑ x, ∑ y, J x y = 1) (hb : ∑ a, |b a| = 1) (hA : ∀ x, ∑ a, |A x a - b a| ≤ η)
    (c₁ c₂ c₃ c₄ : ι → ι → ι)
    (z1 : ∀ a, ∑ x, ∑ y, J x y * (A (c₁ x y) a - b a) = 0)
    (z2 : ∀ a, ∑ x, ∑ y, J x y * (A (c₂ x y) a - b a) = 0)
    (z3 : ∀ a, ∑ x, ∑ y, J x y * (A (c₃ x y) a - b a) = 0)
    (z4 : ∀ a, ∑ x, ∑ y, J x y * (A (c₄ x y) a - b a) = 0) :
    ∑ p : Pat ι, |leaves J A c₁ c₂ c₃ c₄ p - b p.1 * b p.2.1 * b p.2.2.1 * b p.2.2.2|
      ≤ 6 * η ^ 2 + 4 * η ^ 3 + η ^ 4 := by
  sorry
/-- The tree `uv | wz`. -/
noncomputable def treeP (J A : ι → ι → ℝ) : Pat ι → ℝ :=
  leaves J A (fun x _ => x) (fun x _ => x) (fun _ y => y) (fun _ y => y)

/-- The tree `uw | vz`. -/
noncomputable def treeQ (J A : ι → ι → ℝ) : Pat ι → ℝ :=
  leaves J A (fun x _ => x) (fun _ y => y) (fun x _ => x) (fun _ y => y)

theorem leaves_nonneg {J A : ι → ι → ℝ} (hJ : ∀ x y, 0 ≤ J x y) (hA : ∀ x a, 0 ≤ A x a)
    (c₁ c₂ c₃ c₄ : ι → ι → ι) (p : Pat ι) : 0 ≤ leaves J A c₁ c₂ c₃ c₄ p := by
  sorry
theorem leaves_mass {J A : ι → ι → ℝ} (hJ1 : ∑ x, ∑ y, J x y = 1) (hA1 : ∀ x, ∑ a, A x a = 1)
    (c₁ c₂ c₃ c₄ : ι → ι → ι) : ∑ p : Pat ι, leaves J A c₁ c₂ c₃ c₄ p = 1 := by
  sorry
/-- **The two trees merge at second order in what a leaf remembers.** -/
theorem trees_merge {J A : ι → ι → ℝ} {η : ℝ} (hJ : ∀ x y, 0 ≤ J x y)
    (hJ1 : ∑ x, ∑ y, J x y = 1) (hsym : ∀ x, ∑ y, J x y = ∑ y, J y x)
    (hA0 : ∀ x a, 0 ≤ A x a) (hA1 : ∀ x, ∑ a, A x a = 1)
    (hA : ∀ x y, ∑ a, |A x a - A y a| ≤ η) :
    ∑ p : Pat ι, |treeP J A p - treeQ J A p| ≤ 2 * (6 * η ^ 2 + 4 * η ^ 3 + η ^ 4) := by
  sorry
/-- Overlap of two laws from their total difference. -/
theorem affinity_ge_of_l1 {Ω : Type*} [Fintype Ω] (P Q : Ω → ℝ) (hP : ∀ ω, 0 ≤ P ω)
    (hQ : ∀ ω, 0 ≤ Q ω) (hP1 : ∑ ω, P ω = 1) (hQ1 : ∑ ω, Q ω = 1) :
    1 - (∑ ω, |P ω - Q ω|) / 2 ≤ ∑ ω, Real.sqrt (P ω * Q ω) := by
  sorry
/-- **Every reader, fixed preferences.** `L` independent sites, each with its own mutation rates
(none below `m`), its own fixed preferences and its own internal branch, all with pendant
duration `t`. Whatever rule `S` decides between the two trees, its two error probabilities add
up to at least `(1 - 72 L e^(-4mt))^2 / 2`. -/
theorem fixed_preferences_every_reader {L : ℕ} {m t : ℝ} (hm : 0 ≤ m) (ht : 0 ≤ t)
    (M : Fin L → ι → ι → ℝ) (hM : ∀ k i j, i ≠ j → m ≤ M k i j) (f : Fin L → ι → ℝ)
    (J : Fin L → ι → ι → ℝ) (hJ : ∀ k x y, 0 ≤ J k x y) (hJ1 : ∀ k, ∑ x, ∑ y, J k x y = 1)
    (hsym : ∀ k x, ∑ y, J k x y = ∑ y, J k y x)
    (hL : L * (72 * Real.exp (-(4 * m * t))) ≤ 1) (S : Finset (Fin L → Pat ι)) :
    (1 - L * (72 * Real.exp (-(4 * m * t)))) ^ 2 / 2
      ≤ ∑ ω ∈ Sᶜ, ∏ k, treeP (J k) (law (sel (M k) (f k)) t) (ω k)
        + ∑ ω ∈ S, ∏ k, treeQ (J k) (law (sel (M k) (f k)) t) (ω k) := by
  sorry
/-- **Depth, fixed preferences.** If some rule's two errors add up to at most `e < 1/2`, the split
is no deeper than `log (72 L / (1 - sqrt (2e))) / (4m)`, however the preferences are chosen. -/
theorem fixed_preferences_depth {L : ℕ} (hL0 : 0 < L) {m t e : ℝ} (hm : 0 < m) (ht : 0 ≤ t)
    (he : e < 1 / 2)
    (M : Fin L → ι → ι → ℝ) (hM : ∀ k i j, i ≠ j → m ≤ M k i j) (f : Fin L → ι → ℝ)
    (J : Fin L → ι → ι → ℝ) (hJ : ∀ k x y, 0 ≤ J k x y) (hJ1 : ∀ k, ∑ x, ∑ y, J k x y = 1)
    (hsym : ∀ k x, ∑ y, J k x y = ∑ y, J k y x) (S : Finset (Fin L → Pat ι))
    (hS : ∑ ω ∈ Sᶜ, ∏ k, treeP (J k) (law (sel (M k) (f k)) t) (ω k)
        + ∑ ω ∈ S, ∏ k, treeQ (J k) (law (sel (M k) (f k)) t) (ω k) ≤ e) :
    t ≤ Real.log (72 * L / (1 - Real.sqrt (2 * e))) / (4 * m) := by
  sorry
end Memory

end Challenges.MemoryDepth
