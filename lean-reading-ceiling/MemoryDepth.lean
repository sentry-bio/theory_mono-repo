/-
  MemoryDepth.lean: with fixed preferences, no reader of any kind sees past a depth of order log L.

  Two trees on four leaves differ only in which pairs of leaves share a parent. When each leaf's
  law hardly depends on its parent, both trees look like four independent leaves, up to an error
  of second order. With `letters_forget` this gives `fixed_preferences_every_reader` and
  `fixed_preferences_depth`: depth at most log (72 L / (1 - sqrt (2e))) / (4 m).
-/
import Memory

namespace Memory

open BigOperators

set_option linter.unusedSectionVars false
set_option linter.deprecated false

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

abbrev Pat (ι : Type*) := ι × ι × ι × ι

theorem sum4 (f g h k : ι → ℝ) :
    ∑ p : Pat ι, f p.1 * g p.2.1 * h p.2.2.1 * k p.2.2.2
      = (∑ a, f a) * (∑ a, g a) * (∑ a, h a) * (∑ a, k a) := by
  simp only [Fintype.sum_prod_type, ← Finset.mul_sum, ← Finset.sum_mul]

theorem abs4 (f g h k : ι → ℝ) :
    ∑ p : Pat ι, |f p.1 * g p.2.1 * h p.2.2.1 * k p.2.2.2|
      = (∑ a, |f a|) * (∑ a, |g a|) * (∑ a, |h a|) * (∑ a, |k a|) := by
  rw [← sum4 (fun a => |f a|) (fun a => |g a|) (fun a => |h a|) (fun a => |k a|)]
  exact Finset.sum_congr rfl (fun p _ => by rw [abs_mul, abs_mul, abs_mul])

theorem abs11 (a b c d e f g h i j k : ℝ) :
    |a + b + c + d + e + f + g + h + i + j + k|
      ≤ |a| + |b| + |c| + |d| + |e| + |f| + |g| + |h| + |i| + |j| + |k| := by
  rw [abs_le]
  constructor
  · linarith [neg_abs_le a, neg_abs_le b, neg_abs_le c, neg_abs_le d, neg_abs_le e, neg_abs_le f,
      neg_abs_le g, neg_abs_le h, neg_abs_le i, neg_abs_le j, neg_abs_le k]
  · linarith [le_abs_self a, le_abs_self b, le_abs_self c, le_abs_self d, le_abs_self e,
      le_abs_self f, le_abs_self g, le_abs_self h, le_abs_self i, le_abs_self j, le_abs_self k]

/-- What is left of a product of four perturbed laws after the constant and linear parts. -/
def rest (b d₁ d₂ d₃ d₄ : ι → ℝ) (p : Pat ι) : ℝ :=
  (b p.1 + d₁ p.1) * (b p.2.1 + d₂ p.2.1) * (b p.2.2.1 + d₃ p.2.2.1) * (b p.2.2.2 + d₄ p.2.2.2)
    - b p.1 * b p.2.1 * b p.2.2.1 * b p.2.2.2
    - d₁ p.1 * b p.2.1 * b p.2.2.1 * b p.2.2.2 - b p.1 * d₂ p.2.1 * b p.2.2.1 * b p.2.2.2
    - b p.1 * b p.2.1 * d₃ p.2.2.1 * b p.2.2.2 - b p.1 * b p.2.1 * b p.2.2.1 * d₄ p.2.2.2

theorem rest_small {b d₁ d₂ d₃ d₄ : ι → ℝ} {η : ℝ} (hb : ∑ a, |b a| = 1)
    (h1 : ∑ a, |d₁ a| ≤ η) (h2 : ∑ a, |d₂ a| ≤ η) (h3 : ∑ a, |d₃ a| ≤ η) (h4 : ∑ a, |d₄ a| ≤ η) :
    ∑ p : Pat ι, |rest b d₁ d₂ d₃ d₄ p| ≤ 6 * η ^ 2 + 4 * η ^ 3 + η ^ 4 := by
  have n1 : 0 ≤ ∑ a, |d₁ a| := Finset.sum_nonneg (fun a _ => abs_nonneg _)
  have n2 : 0 ≤ ∑ a, |d₂ a| := Finset.sum_nonneg (fun a _ => abs_nonneg _)
  have n3 : 0 ≤ ∑ a, |d₃ a| := Finset.sum_nonneg (fun a _ => abs_nonneg _)
  have n4 : 0 ≤ ∑ a, |d₄ a| := Finset.sum_nonneg (fun a _ => abs_nonneg _)
  have hη : 0 ≤ η := n1.trans h1
  have hpt : ∀ p : Pat ι, |rest b d₁ d₂ d₃ d₄ p| ≤
      |d₁ p.1 * d₂ p.2.1 * b p.2.2.1 * b p.2.2.2| + |d₁ p.1 * b p.2.1 * d₃ p.2.2.1 * b p.2.2.2|
      + |d₁ p.1 * b p.2.1 * b p.2.2.1 * d₄ p.2.2.2| + |b p.1 * d₂ p.2.1 * d₃ p.2.2.1 * b p.2.2.2|
      + |b p.1 * d₂ p.2.1 * b p.2.2.1 * d₄ p.2.2.2| + |b p.1 * b p.2.1 * d₃ p.2.2.1 * d₄ p.2.2.2|
      + |d₁ p.1 * d₂ p.2.1 * d₃ p.2.2.1 * b p.2.2.2| + |d₁ p.1 * d₂ p.2.1 * b p.2.2.1 * d₄ p.2.2.2|
      + |d₁ p.1 * b p.2.1 * d₃ p.2.2.1 * d₄ p.2.2.2| + |b p.1 * d₂ p.2.1 * d₃ p.2.2.1 * d₄ p.2.2.2|
      + |d₁ p.1 * d₂ p.2.1 * d₃ p.2.2.1 * d₄ p.2.2.2| := by
    intro p
    refine le_trans (le_of_eq ?_) (abs11 _ _ _ _ _ _ _ _ _ _ _)
    congr 1
    unfold rest
    ring
  refine (Finset.sum_le_sum (fun p _ => hpt p)).trans ?_
  simp only [Finset.sum_add_distrib, abs4, hb, one_mul, mul_one]
  have m12 := mul_le_mul h1 h2 n2 hη
  have m13 := mul_le_mul h1 h3 n3 hη
  have m14 := mul_le_mul h1 h4 n4 hη
  have m23 := mul_le_mul h2 h3 n3 hη
  have m24 := mul_le_mul h2 h4 n4 hη
  have m34 := mul_le_mul h3 h4 n4 hη
  have hηη : 0 ≤ η * η := mul_nonneg hη hη
  have m123 := mul_le_mul m12 h3 n3 hηη
  have m124 := mul_le_mul m12 h4 n4 hηη
  have m134 := mul_le_mul m13 h4 n4 hηη
  have m234 := mul_le_mul m23 h4 n4 hηη
  have m1234 := mul_le_mul m123 h4 n4 (mul_nonneg hηη hη)
  nlinarith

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
  have hpt : ∀ p : Pat ι, leaves J A c₁ c₂ c₃ c₄ p - b p.1 * b p.2.1 * b p.2.2.1 * b p.2.2.2
      = ∑ x, ∑ y, J x y * rest b (fun a => A (c₁ x y) a - b a) (fun a => A (c₂ x y) a - b a)
        (fun a => A (c₃ x y) a - b a) (fun a => A (c₄ x y) a - b a) p := by
    intro p
    have e : ∀ x y, J x y * rest b (fun a => A (c₁ x y) a - b a) (fun a => A (c₂ x y) a - b a)
        (fun a => A (c₃ x y) a - b a) (fun a => A (c₄ x y) a - b a) p
        = J x y * (A (c₁ x y) p.1 * A (c₂ x y) p.2.1 * A (c₃ x y) p.2.2.1 * A (c₄ x y) p.2.2.2)
          - J x y * (b p.1 * b p.2.1 * b p.2.2.1 * b p.2.2.2)
          - J x y * (A (c₁ x y) p.1 - b p.1) * (b p.2.1 * b p.2.2.1 * b p.2.2.2)
          - J x y * (A (c₂ x y) p.2.1 - b p.2.1) * (b p.1 * b p.2.2.1 * b p.2.2.2)
          - J x y * (A (c₃ x y) p.2.2.1 - b p.2.2.1) * (b p.1 * b p.2.1 * b p.2.2.2)
          - J x y * (A (c₄ x y) p.2.2.2 - b p.2.2.2) * (b p.1 * b p.2.1 * b p.2.2.1) := by
      intro x y; unfold rest; ring
    simp only [e, Finset.sum_sub_distrib, ← Finset.sum_mul, z1, z2, z3, z4, hJ1]
    unfold leaves
    ring
  have hK : ∀ x y, ∑ p : Pat ι, |rest b (fun a => A (c₁ x y) a - b a)
      (fun a => A (c₂ x y) a - b a) (fun a => A (c₃ x y) a - b a) (fun a => A (c₄ x y) a - b a) p|
      ≤ 6 * η ^ 2 + 4 * η ^ 3 + η ^ 4 :=
    fun x y => rest_small hb (hA _) (hA _) (hA _) (hA _)
  calc ∑ p : Pat ι, |leaves J A c₁ c₂ c₃ c₄ p - b p.1 * b p.2.1 * b p.2.2.1 * b p.2.2.2|
      ≤ ∑ p : Pat ι, ∑ x, ∑ y, J x y * |rest b (fun a => A (c₁ x y) a - b a)
        (fun a => A (c₂ x y) a - b a) (fun a => A (c₃ x y) a - b a)
        (fun a => A (c₄ x y) a - b a) p| := by
        refine Finset.sum_le_sum (fun p _ => ?_)
        rw [hpt p]
        refine (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum (fun x _ => ?_))
        refine (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum (fun y _ => ?_))
        rw [abs_mul, abs_of_nonneg (hJ x y)]
    _ = ∑ x, ∑ y, J x y * ∑ p : Pat ι, |rest b (fun a => A (c₁ x y) a - b a)
        (fun a => A (c₂ x y) a - b a) (fun a => A (c₃ x y) a - b a)
        (fun a => A (c₄ x y) a - b a) p| := by
        rw [Finset.sum_comm]
        refine Finset.sum_congr rfl (fun x _ => ?_)
        rw [Finset.sum_comm]
        exact Finset.sum_congr rfl (fun y _ => by rw [Finset.mul_sum])
    _ ≤ ∑ x, ∑ y, J x y * (6 * η ^ 2 + 4 * η ^ 3 + η ^ 4) :=
        Finset.sum_le_sum (fun x _ => Finset.sum_le_sum (fun y _ =>
          mul_le_mul_of_nonneg_left (hK x y) (hJ x y)))
    _ = 6 * η ^ 2 + 4 * η ^ 3 + η ^ 4 := by
        simp only [← Finset.sum_mul, hJ1, one_mul]

/-- The tree `uv | wz`. -/
noncomputable def treeP (J A : ι → ι → ℝ) : Pat ι → ℝ :=
  leaves J A (fun x _ => x) (fun x _ => x) (fun _ y => y) (fun _ y => y)

/-- The tree `uw | vz`. -/
noncomputable def treeQ (J A : ι → ι → ℝ) : Pat ι → ℝ :=
  leaves J A (fun x _ => x) (fun _ y => y) (fun x _ => x) (fun _ y => y)

theorem leaves_nonneg {J A : ι → ι → ℝ} (hJ : ∀ x y, 0 ≤ J x y) (hA : ∀ x a, 0 ≤ A x a)
    (c₁ c₂ c₃ c₄ : ι → ι → ι) (p : Pat ι) : 0 ≤ leaves J A c₁ c₂ c₃ c₄ p :=
  Finset.sum_nonneg (fun x _ => Finset.sum_nonneg (fun y _ => mul_nonneg (hJ x y)
    (mul_nonneg (mul_nonneg (mul_nonneg (hA _ _) (hA _ _)) (hA _ _)) (hA _ _))))

theorem leaves_mass {J A : ι → ι → ℝ} (hJ1 : ∑ x, ∑ y, J x y = 1) (hA1 : ∀ x, ∑ a, A x a = 1)
    (c₁ c₂ c₃ c₄ : ι → ι → ι) : ∑ p : Pat ι, leaves J A c₁ c₂ c₃ c₄ p = 1 := by
  unfold leaves
  rw [Finset.sum_comm]
  have : ∀ x, ∑ p : Pat ι, ∑ y, J x y * (A (c₁ x y) p.1 * A (c₂ x y) p.2.1 * A (c₃ x y) p.2.2.1
      * A (c₄ x y) p.2.2.2) = ∑ y, J x y := by
    intro x
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl (fun y _ => ?_)
    rw [← Finset.mul_sum, sum4, hA1, hA1, hA1, hA1]
    ring
  rw [Finset.sum_congr rfl (fun x _ => this x), hJ1]

/-- **The two trees merge at second order in what a leaf remembers.** -/
theorem trees_merge {J A : ι → ι → ℝ} {η : ℝ} (hJ : ∀ x y, 0 ≤ J x y)
    (hJ1 : ∑ x, ∑ y, J x y = 1) (hsym : ∀ x, ∑ y, J x y = ∑ y, J y x)
    (hA0 : ∀ x a, 0 ≤ A x a) (hA1 : ∀ x, ∑ a, A x a = 1)
    (hA : ∀ x y, ∑ a, |A x a - A y a| ≤ η) :
    ∑ p : Pat ι, |treeP J A p - treeQ J A p| ≤ 2 * (6 * η ^ 2 + 4 * η ^ 3 + η ^ 4) := by
  obtain ⟨π, hπ⟩ : ∃ π : ι → ℝ, π = fun x => ∑ y, J x y := ⟨_, rfl⟩
  have hπ0 : ∀ x, 0 ≤ π x := fun x => by rw [hπ]; exact Finset.sum_nonneg (fun y _ => hJ x y)
  have hπ1 : ∑ x, π x = 1 := by rw [hπ]; exact hJ1
  obtain ⟨b, hbdef⟩ : ∃ b : ι → ℝ, b = fun a => ∑ x, π x * A x a := ⟨_, rfl⟩
  have hb0 : ∀ a, 0 ≤ b a := fun a => by
    rw [hbdef]; exact Finset.sum_nonneg (fun x _ => mul_nonneg (hπ0 x) (hA0 x a))
  have hb : ∑ a, |b a| = 1 := by
    rw [Finset.sum_congr rfl (fun a _ => abs_of_nonneg (hb0 a)), hbdef]
    rw [Finset.sum_comm]
    simp only [← Finset.mul_sum, hA1, mul_one, hπ1]
  have hAb : ∀ x, ∑ a, |A x a - b a| ≤ η := by
    intro x
    have e : ∀ a, A x a - b a = ∑ y, π y * (A x a - A y a) := by
      intro a
      simp only [mul_sub, Finset.sum_sub_distrib, ← Finset.sum_mul, hπ1, one_mul]
      rw [hbdef]
    calc ∑ a, |A x a - b a| ≤ ∑ a, ∑ y, π y * |A x a - A y a| := by
          refine Finset.sum_le_sum (fun a _ => ?_)
          rw [e a]
          refine (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum (fun y _ => ?_))
          rw [abs_mul, abs_of_nonneg (hπ0 y)]
      _ = ∑ y, π y * ∑ a, |A x a - A y a| := by
          rw [Finset.sum_comm]
          exact Finset.sum_congr rfl (fun y _ => by rw [Finset.mul_sum])
      _ ≤ ∑ y, π y * η :=
          Finset.sum_le_sum (fun y _ => mul_le_mul_of_nonneg_left (hA x y) (hπ0 y))
      _ = η := by rw [← Finset.sum_mul, hπ1, one_mul]
  have zx : ∀ a, ∑ x, ∑ y, J x y * (A x a - b a) = 0 := by
    intro a
    have e : ∀ x, ∑ y, J x y * (A x a - b a) = π x * A x a - π x * b a := by
      intro x; rw [← Finset.sum_mul, hπ]; ring
    rw [Finset.sum_congr rfl (fun x _ => e x), Finset.sum_sub_distrib, ← Finset.sum_mul, hπ1,
      hbdef]
    ring
  have zy : ∀ a, ∑ x, ∑ y, J x y * (A y a - b a) = 0 := by
    intro a
    rw [Finset.sum_comm]
    have e : ∀ y, ∑ x, J x y * (A y a - b a) = π y * A y a - π y * b a := by
      intro y; rw [← Finset.sum_mul, ← hsym y, hπ]; ring
    rw [Finset.sum_congr rfl (fun x _ => e x), Finset.sum_sub_distrib, ← Finset.sum_mul, hπ1,
      hbdef]
    ring
  have h1 := leaves_close hJ hJ1 hb hAb (fun x _ => x) (fun x _ => x) (fun _ y => y)
    (fun _ y => y) zx zx zy zy
  have h2 := leaves_close hJ hJ1 hb hAb (fun x _ => x) (fun _ y => y) (fun x _ => x)
    (fun _ y => y) zx zy zx zy
  calc ∑ p : Pat ι, |treeP J A p - treeQ J A p|
      ≤ ∑ p : Pat ι, (|treeP J A p - b p.1 * b p.2.1 * b p.2.2.1 * b p.2.2.2|
        + |treeQ J A p - b p.1 * b p.2.1 * b p.2.2.1 * b p.2.2.2|) := by
        refine Finset.sum_le_sum (fun p _ => ?_)
        rw [← abs_neg (treeQ J A p - _)]
        refine le_trans (le_of_eq ?_) (abs_add_le _ _)
        congr 1
        ring
    _ ≤ _ := by rw [Finset.sum_add_distrib]; unfold treeP treeQ; linarith

/-- Overlap of two laws from their total difference. -/
theorem affinity_ge_of_l1 {Ω : Type*} [Fintype Ω] (P Q : Ω → ℝ) (hP : ∀ ω, 0 ≤ P ω)
    (hQ : ∀ ω, 0 ≤ Q ω) (hP1 : ∑ ω, P ω = 1) (hQ1 : ∑ ω, Q ω = 1) :
    1 - (∑ ω, |P ω - Q ω|) / 2 ≤ ∑ ω, Real.sqrt (P ω * Q ω) := by
  have hpt : ∀ ω, (P ω + Q ω - |P ω - Q ω|) / 2 ≤ Real.sqrt (P ω * Q ω) := by
    intro ω
    apply Real.le_sqrt_of_sq_le
    rcases abs_cases (P ω - Q ω) with ⟨h, h'⟩ | ⟨h, h'⟩ <;> rw [h]
    · nlinarith [hP ω, hQ ω, mul_nonneg (hQ ω) h']
    · nlinarith [hP ω, hQ ω, mul_nonneg (hP ω) (by linarith : 0 ≤ Q ω - P ω)]
  refine le_trans (le_of_eq ?_) (Finset.sum_le_sum (fun ω _ => hpt ω))
  have e : ∀ ω, (P ω + Q ω - |P ω - Q ω|) / 2 = (1 / 2) * (P ω + Q ω - |P ω - Q ω|) :=
    fun ω => by ring
  rw [Finset.sum_congr rfl (fun ω _ => e ω), ← Finset.mul_sum, Finset.sum_sub_distrib,
    Finset.sum_add_distrib, hP1, hQ1]
  ring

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
  have a0 : ∀ k x a, 0 ≤ law (sel (M k) (f k)) t x a :=
    fun k x a => law_nonneg (sel_nonneg hm (hM k) (f k)) ht x a
  have a1 : ∀ k x, ∑ a, law (sel (M k) (f k)) t x a = 1 := fun k x => law_sum _ t x
  have P0 : ∀ k p, 0 ≤ treeP (J k) (law (sel (M k) (f k)) t) p :=
    fun k p => leaves_nonneg (hJ k) (a0 k) _ _ _ _ p
  have Q0 : ∀ k p, 0 ≤ treeQ (J k) (law (sel (M k) (f k)) t) p :=
    fun k p => leaves_nonneg (hJ k) (a0 k) _ _ _ _ p
  have P1 : ∀ k, ∑ p, treeP (J k) (law (sel (M k) (f k)) t) p = 1 :=
    fun k => leaves_mass (hJ1 k) (a1 k) _ _ _ _
  have Q1 : ∀ k, ∑ p, treeQ (J k) (law (sel (M k) (f k)) t) p = 1 :=
    fun k => leaves_mass (hJ1 k) (a1 k) _ _ _ _
  obtain ⟨ε, hε⟩ : ∃ ε, ε = Real.exp (-(2 * m * t)) := ⟨_, rfl⟩
  have hε0 : 0 < ε := by rw [hε]; exact Real.exp_pos _
  have hε1 : ε ≤ 1 := by rw [hε, Real.exp_le_one_iff]; nlinarith [mul_nonneg hm ht]
  have hε2 : Real.exp (-(4 * m * t)) = ε ^ 2 := by
    rw [hε, ← Real.exp_nat_mul]; congr 1; push_cast; ring
  have hy : ∀ k, 1 - 72 * ε ^ 2 ≤ ∑ p, Real.sqrt
      (treeP (J k) (law (sel (M k) (f k)) t) p * treeQ (J k) (law (sel (M k) (f k)) t) p) := by
    intro k
    have h1 := affinity_ge_of_l1 _ _ (P0 k) (Q0 k) (P1 k) (Q1 k)
    have h2 := trees_merge (hJ k) (hJ1 k) (hsym k) (a0 k) (a1 k)
      (fun x y => laws_merge hm (hM k) (f k) ht x y)
    rw [← hε] at h2
    have h3 : ε ^ 3 ≤ ε ^ 2 := by nlinarith [pow_pos hε0 2]
    have h4 : ε ^ 4 ≤ ε ^ 2 := by nlinarith [pow_pos hε0 2, pow_pos hε0 3]
    nlinarith
  have hr := RRB.every_reader
    (fun ω : Fin L → Pat ι => ∏ k, treeP (J k) (law (sel (M k) (f k)) t) (ω k))
    (fun ω => ∏ k, treeQ (J k) (law (sel (M k) (f k)) t) (ω k))
    (fun ω => Finset.prod_nonneg (fun k _ => P0 k _))
    (fun ω => Finset.prod_nonneg (fun k _ => Q0 k _))
    (RRB.mass_prod _ P1) (RRB.mass_prod _ Q1) S
  rw [RRB.affinity_prod _ _ P0 Q0] at hr
  have hprod := RRB.prod_ge_one_sub_sum Finset.univ
    (fun k => ∑ p, Real.sqrt (treeP (J k) (law (sel (M k) (f k)) t) p
      * treeQ (J k) (law (sel (M k) (f k)) t) p))
    (fun k => Finset.sum_nonneg (fun _ _ => Real.sqrt_nonneg _))
    (fun k => RRB.affinity_le_one _ _ (P0 k) (Q0 k) (P1 k) (Q1 k))
  have hsum : ∑ k : Fin L, (1 - ∑ p, Real.sqrt (treeP (J k) (law (sel (M k) (f k)) t) p
      * treeQ (J k) (law (sel (M k) (f k)) t) p)) ≤ L * (72 * ε ^ 2) := by
    have := Finset.sum_le_sum (fun (k : Fin L) (_ : k ∈ Finset.univ) =>
      (by linarith [hy k] : 1 - ∑ p, Real.sqrt (treeP (J k) (law (sel (M k) (f k)) t) p
        * treeQ (J k) (law (sel (M k) (f k)) t) p) ≤ 72 * ε ^ 2))
    simpa using this
  rw [hε2] at hL ⊢
  refine le_trans ?_ hr
  have hbase : 0 ≤ 1 - L * (72 * ε ^ 2) := by linarith
  have hle := pow_le_pow_left₀ hbase (le_trans (sub_le_sub_left hsum 1) hprod) 2
  linarith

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
  have hLpos : (0 : ℝ) < L := by exact_mod_cast hL0
  have hs0 : 0 ≤ Real.sqrt (2 * e) := Real.sqrt_nonneg _
  have hs1 : Real.sqrt (2 * e) < 1 := by
    rw [Real.sqrt_lt' one_pos]; linarith
  have hden : 0 < 1 - Real.sqrt (2 * e) := by linarith
  have key : 1 - Real.sqrt (2 * e) ≤ L * (72 * Real.exp (-(4 * m * t))) := by
    by_cases hL : L * (72 * Real.exp (-(4 * m * t))) ≤ 1
    · have h := (fixed_preferences_every_reader hm.le ht M hM f J hJ hJ1 hsym hL S).trans hS
      have h1 : (1 - L * (72 * Real.exp (-(4 * m * t)))) ≤ Real.sqrt (2 * e) :=
        Real.le_sqrt_of_sq_le (by linarith)
      linarith
    · linarith
  rw [le_div_iff₀ (by positivity), Real.le_log_iff_exp_le (by positivity), le_div_iff₀ hden]
  have h2 := mul_le_mul_of_nonneg_left key (Real.exp_pos (t * (4 * m))).le
  have h3 : Real.exp (t * (4 * m)) * Real.exp (-(4 * m * t)) = 1 := by
    rw [← Real.exp_add]; simp; ring
  calc Real.exp (t * (4 * m)) * (1 - Real.sqrt (2 * e))
      ≤ Real.exp (t * (4 * m)) * (L * (72 * Real.exp (-(4 * m * t)))) := h2
    _ = 72 * L * (Real.exp (t * (4 * m)) * Real.exp (-(4 * m * t))) := by ring
    _ = 72 * L := by rw [h3, mul_one]

end Memory

#print axioms Memory.fixed_preferences_every_reader
#print axioms Memory.fixed_preferences_depth
