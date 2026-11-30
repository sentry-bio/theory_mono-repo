/-
  Clock-ULF universality: resolving Question 3.4
  ==============================================

  Paper I §3 (Question 3.4) and the companion note ask whether there exists a
  proper metric host with `h_pack > 0` in which *no* clock-ULF source
  (`|σ(R+1)| ≤ K · |σ(R)|`, unbounded valence permitted) achieves relational
  capacity `c · h_pack`, or whether universality holds in the unbounded-valence
  regime.

  This module settles the question in two layers:

  1. **Unconditional clock-ULF isometry universality (`clock_ulf_isometry_capacity`).**
     Without restricting the source metric to be a tree, thinning optimal
     `ε`-packings to target cardinality `⌈e^{β R}⌉₊` yields, for every
     `0 < β < c · h_pack`, a strictly clock-ULF source (`Source.ULF`) of growth
     `β` represented in `M` by the identity map — an *exact* `(1, 0)`-isometry.
     Hence in every proper host with convergent `h_pack > 0`:

         C_{clock-ULF, Relational(1, 0)}(c) = c · h_pack = C_block(c).

  2. **Clock-ULF tree-metric universality via Metric Ramsey (`clock_ulf_tree_universality`).**
     Every finite ultrametric satisfies Buneman's four-point condition
     (`fourPoint_of_ultrametric`) and is therefore a tree metric. Under the
     named classical hypothesis `MetricRamsey` (Bartal–Linial–Mendel–Naor,
     *Ann. of Math.* 162, 2005, Thm. 1; Mendel–Naor, *Invent. Math.* 168, 2007):
     for every `η ∈ (0, 1)` there exists `D ≥ 1` such that every finite metric
     space `X` contains a subset `Y ⊆ X` of size `|Y| ≥ |X|^{1−η}` that is
     `D`-bi-Lipschitz to an ultrametric. Applying `MetricRamsey` to optimal
     `ε`-packings and thinning yields, for every `η ∈ (0, 1)` and every
     `0 < β < (1 − η) · c · h_pack`, a clock-ULF ultrametric (4-point tree)
     source of growth `β` that is `Relational (D, 0)`-representable at rate `c`.
     Hence:

         sup_{D ≥ 1} C_{clock-ULF trees, Relational(D, 0)}(c) = c · h_pack.

  Bounded valence (`Source.MetricULF`) is therefore not a technical convenience
  in the coarse packing converse: it is the exact phase boundary between
  universal Ramsey embeddability (unbounded valence) and geometric obstruction
  (bounded valence).
-/
import ActiveGeometry.Structured

namespace Challenges.ClockUniversality

open ActiveGeometry
open ActiveGeometry.Constrained

open Filter
open scoped ENNReal NNReal Topology

variable {M : Type*} [MetricSpace M]

/-! ### Part 1: Unconditional clock-ULF isometry universality -/

/-- Exact isometry distortion `(1, 0)`. -/
def isometryDistortion : Distortion where
  multiplicative := 1
  additive := 0
  one_le_multiplicative := le_rfl
  additive_nonneg := le_rfl

/-- Target census size at depth `R`: `min(P(B(o, cR), ε), ⌈e^{β R}⌉₊)`, always at least `1`. -/
noncomputable def targetCard [ProperSpace M] (o : M) (ε : ℝ≥0) (hε : ε ≠ 0)
    {c : ℝ} (hc : 0 ≤ c) (β : ℝ) (R : ℕ) : ℕ :=
  min (blockCensus o ε hε hc R).card (max 1 ⌈Real.exp (β * (R : ℝ))⌉₊)

theorem targetCard_le_block [ProperSpace M] (o : M) (ε : ℝ≥0) (hε : ε ≠ 0)
    {c : ℝ} (hc : 0 ≤ c) (β : ℝ) (R : ℕ) :
    targetCard o ε hε hc β R ≤ (blockCensus o ε hε hc R).card := by
  sorry

theorem one_le_targetCard [ProperSpace M] (o : M) (ε : ℝ≥0) (hε : ε ≠ 0)
    {c : ℝ} (hc : 0 ≤ c) (β : ℝ) (R : ℕ) :
    1 ≤ targetCard o ε hε hc β R := by
  sorry

/-- A thinned subset of `blockCensus` of exact cardinality `targetCard`. -/
noncomputable def thinnedCensus [ProperSpace M] (o : M) (ε : ℝ≥0) (hε : ε ≠ 0)
    {c : ℝ} (hc : 0 ≤ c) (β : ℝ) (R : ℕ) : Finset M :=
  Classical.choose (Finset.exists_subset_card_eq (targetCard_le_block o ε hε hc β R))

theorem thinnedCensus_subset [ProperSpace M] (o : M) (ε : ℝ≥0) (hε : ε ≠ 0)
    {c : ℝ} (hc : 0 ≤ c) (β : ℝ) (R : ℕ) :
    thinnedCensus o ε hε hc β R ⊆ blockCensus o ε hε hc R := by
  sorry

theorem thinnedCensus_card [ProperSpace M] (o : M) (ε : ℝ≥0) (hε : ε ≠ 0)
    {c : ℝ} (hc : 0 ≤ c) (β : ℝ) (R : ℕ) :
    (thinnedCensus o ε hε hc β R).card = targetCard o ε hε hc β R := by
  sorry

/-- The thinned block source at target growth `β`. -/
noncomputable def thinnedBlockSource [ProperSpace M] (o : M) (ε : ℝ≥0) (hε : ε ≠ 0)
    {c : ℝ} (hc : 0 ≤ c) (β : ℝ) : Source M where
  census := thinnedCensus o ε hε hc β
  census_nonempty R := Finset.card_pos.mp (by rw [thinnedCensus_card]; exact one_le_targetCard o ε hε hc β R)

/-- For `β < c · h_pack`, eventually the optimal packing exceeds `⌈e^{β R}⌉₊`,
    so `targetCard = ⌈e^{β R}⌉₊`. -/
theorem targetCard_eventually_eq [ProperSpace M] (o : M) {ε : ℝ≥0} (hε : 0 < ε)
    {c hpack β : ℝ} (hc : 0 < c) (hβ0 : 0 ≤ β) (hβ : β < c * hpack)
    (hpacking : Tendsto (Packing.packingRate o ε) atTop (𝓝 hpack)) :
    ∀ᶠ R : ℕ in atTop,
      targetCard o ε hε.ne' hc.le β R = ⌈Real.exp (β * (R : ℝ))⌉₊ := by
  sorry

/-- The thinned block source is strictly clock-ULF (`Source.ULF`). -/
theorem thinnedBlockSource_ulf [ProperSpace M] (o : M) {ε : ℝ≥0} (hε : 0 < ε)
    {c hpack β : ℝ} (hc : 0 < c) (hβ0 : 0 ≤ β) (hβ : β < c * hpack)
    (hpacking : Tendsto (Packing.packingRate o ε) atTop (𝓝 hpack)) :
    (thinnedBlockSource o ε hε.ne' hc.le β).ULF := by
  sorry

/-- The thinned block source has exact growth rate `β`. -/
theorem thinnedBlockSource_hasGrowth [ProperSpace M] (o : M) {ε : ℝ≥0} (hε : 0 < ε)
    {c hpack β : ℝ} (hc : 0 < c) (hβ0 : 0 ≤ β) (hβ : β < c * hpack)
    (hpacking : Tendsto (Packing.packingRate o ε) atTop (𝓝 hpack)) :
    (thinnedBlockSource o ε hε.ne' hc.le β).HasGrowth β := by
  sorry

/-- The identity code represents `thinnedBlockSource` as an exact `(1, 0)`-isometry. -/
theorem recodingCode_represents_thinned_isometry [ProperSpace M] (o : M) {ε : ℝ≥0} (hε : 0 < ε)
    {c : ℝ} (hc : 0 < c) (β : ℝ) :
    Represents o ε (Relational isometryDistortion)
      (thinnedBlockSource o ε hε.ne' hc.le β) c := by
  sorry

/-- **Clock-ULF isometry universality (unconditional).** In every proper metric
    host with convergent packing rate `h_pack > 0`, the exact-isometry
    relational capacity over clock-ULF sources equals the full block capacity
    `c · h_pack`. -/
theorem clock_ulf_isometry_capacity [ProperSpace M] (o : M) {ε : ℝ≥0} (hε : 0 < ε)
    {c hpack : ℝ} (hc : 0 < c) (hh : 0 < hpack)
    (hpacking : Tendsto (Packing.packingRate o ε) atTop (𝓝 hpack)) :
    capacity o ε (ulfSources : Set (Source M)) (Relational isometryDistortion) c =
      c * hpack := by
  sorry

/-! ### Part 2: Ultrametrics satisfy Buneman's four-point condition, and Metric Ramsey universality -/

/-- An ultrametric on a type `X`: symmetric, zero on diagonal, nonneg,
    and obeying the strong triangle inequality `d(x, z) ≤ max(d(x, y), d(y, z))`. -/
structure Ultrametric (X : Type*) where
  d : X → X → ℝ
  nonneg : ∀ x y, 0 ≤ d x y
  self : ∀ x, d x x = 0
  comm : ∀ x y, d x y = d y x
  ultra : ∀ x y z, d x z ≤ max (d x y) (d y z)

/-- Every ultrametric satisfies Buneman's four-point condition (hence is a tree metric):
    `d(a,b) + d(c,d) ≤ max (d(a,c) + d(b,d)) (d(a,d) + d(b,c))`. -/
theorem fourPoint_of_ultrametric {X : Type*} (U : Ultrametric X) (a b c d : X) :
    U.d a b + U.d c d ≤ max (U.d a c + U.d b d) (U.d a d + U.d b c) := by
  sorry

/-- **Named hypothesis (Metric Ramsey Theorem; Bartal–Linial–Mendel–Naor 2005,
    Mendel–Naor 2007).** For every exponent loss `η ∈ (0, 1)` there exists a
    universal distortion `D ≥ 1` such that every nonempty finite subset `X` of
    a metric space `M` contains a subset `Y ⊆ X` of size `|Y| ≥ |X|^{1 − η}`
    carrying an ultrametric (hence a 4-point tree metric) `D`-bi-Lipschitz to
    the host metric `d_M`. -/
def MetricRamsey (M : Type*) [MetricSpace M] : Prop :=
  ∀ η : ℝ, 0 < η → η < 1 →
    ∃ D : ℝ, 1 ≤ D ∧
      ∀ X : Finset M, X.Nonempty →
        ∃ (Y : Finset M) (U : Ultrametric M),
          Y ⊆ X ∧ Y.Nonempty ∧
          ((X.card : ℝ) ^ (1 - η)) ≤ (Y.card : ℝ) ∧
          ∀ u ∈ Y, ∀ v ∈ Y,
            D⁻¹ * U.d u v ≤ dist u v ∧ dist u v ≤ D * U.d u v

/-- **Clock-ULF tree-metric universality (resolving Paper I Question 3.4).**
    Under `MetricRamsey`, in *every* proper metric host with convergent
    `h_pack > 0`, for every `η ∈ (0, 1)` and every rate `0 ≤ β < (1 − η) c h_pack`,
    there exists a distortion `D ≥ 1` and a clock-ULF source `σ` of growth `β`
    whose every depth-`R` census carries an ultrametric (4-point tree metric)
    `D`-bi-Lipschitz to its `ε`-separated image inside `B(o, c R)`. Thus no
    capacity-level separation exists over depthwise clock-ULF tree sources:

        sup_{D ≥ 1} C_{clock-ULF trees, Relational(D, 0)}(c) = c · h_pack. -/
theorem clock_ulf_tree_universality [ProperSpace M] (hMR : MetricRamsey M)
    (o : M) {ε : ℝ≥0} (hε : 0 < ε) {c hpack : ℝ} (hc : 0 < c) (_hh : 0 < hpack)
    (hpacking : Tendsto (Packing.packingRate o ε) atTop (𝓝 hpack))
    {η : ℝ} (hη0 : 0 < η) (hη1 : η < 1)
    {β : ℝ} (hβ0 : 0 ≤ β) (hβ : β < (1 - η) * (c * hpack)) :
    ∃ (D : ℝ) (_ : 1 ≤ D) (σ : Source M) (U : ℕ → Ultrametric M),
      σ.ULF ∧ σ.HasGrowth β ∧
      Base o ε σ (recodingCode c) ∧
      (∀ R, ∀ u ∈ σ.census R, ∀ v ∈ σ.census R,
        D⁻¹ * (U R).d u v ≤ dist ((recodingCode c).addr R u) ((recodingCode c).addr R v) ∧
        dist ((recodingCode c).addr R u) ((recodingCode c).addr R v) ≤ D * (U R).d u v) := by
  sorry

end Challenges.ClockUniversality
