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

namespace ActiveGeometry.Constrained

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
    targetCard o ε hε hc β R ≤ (blockCensus o ε hε hc R).card :=
  min_le_left _ _

theorem one_le_targetCard [ProperSpace M] (o : M) (ε : ℝ≥0) (hε : ε ≠ 0)
    {c : ℝ} (hc : 0 ≤ c) (β : ℝ) (R : ℕ) :
    1 ≤ targetCard o ε hε hc β R := by
  apply le_min
  · exact Finset.card_pos.mpr (blockCensus_nonempty o ε hε hc R)
  · exact le_max_left _ _

/-- A thinned subset of `blockCensus` of exact cardinality `targetCard`. -/
noncomputable def thinnedCensus [ProperSpace M] (o : M) (ε : ℝ≥0) (hε : ε ≠ 0)
    {c : ℝ} (hc : 0 ≤ c) (β : ℝ) (R : ℕ) : Finset M :=
  Classical.choose (Finset.exists_subset_card_eq (targetCard_le_block o ε hε hc β R))

theorem thinnedCensus_subset [ProperSpace M] (o : M) (ε : ℝ≥0) (hε : ε ≠ 0)
    {c : ℝ} (hc : 0 ≤ c) (β : ℝ) (R : ℕ) :
    thinnedCensus o ε hε hc β R ⊆ blockCensus o ε hε hc R :=
  (Classical.choose_spec (Finset.exists_subset_card_eq (targetCard_le_block o ε hε hc β R))).1

theorem thinnedCensus_card [ProperSpace M] (o : M) (ε : ℝ≥0) (hε : ε ≠ 0)
    {c : ℝ} (hc : 0 ≤ c) (β : ℝ) (R : ℕ) :
    (thinnedCensus o ε hε hc β R).card = targetCard o ε hε hc β R :=
  (Classical.choose_spec (Finset.exists_subset_card_eq (targetCard_le_block o ε hε hc β R))).2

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
  have hg := blockSource_hasGrowth o ε hε hc hpacking
  have hmid : β < (β + c * hpack) / 2 := by linarith
  have hmid2 : (β + c * hpack) / 2 < c * hpack := by linarith
  have h1 := hg.eventually (lt_mem_nhds hmid2)
  have hgap : 0 < (c * hpack - β) / 2 := by linarith
  -- Eventually `e^{(β + c h)/2 * R} ≥ e^{β R} + 1`
  have h2 : ∀ᶠ R : ℕ in atTop, Real.exp (β * (R : ℝ)) + 1 ≤ Real.exp ((β + c * hpack) / 2 * (R : ℝ)) := by
    have hlim : Tendsto (fun R : ℕ => Real.exp (((c * hpack - β) / 2) * (R : ℝ))) atTop atTop :=
      Real.tendsto_exp_atTop.comp (tendsto_natCast_atTop_atTop.const_mul_atTop hgap)
    filter_upwards [hlim.eventually (eventually_ge_atTop (2 : ℝ))] with R hR
    have hsplit : Real.exp ((β + c * hpack) / 2 * (R : ℝ)) =
        Real.exp (β * (R : ℝ)) * Real.exp (((c * hpack - β) / 2) * (R : ℝ)) := by
      rw [← Real.exp_add]; congr 1; ring
    have hexp1 : (1 : ℝ) ≤ Real.exp (β * (R : ℝ)) :=
      Real.one_le_exp (mul_nonneg hβ0 (Nat.cast_nonneg R))
    rw [hsplit]
    nlinarith
  filter_upwards [h1, h2, eventually_gt_atTop 0] with R hlog hexp hRpos
  have hRr : (0 : ℝ) < R := by exact_mod_cast hRpos
  have hcard_pos : (0 : ℝ) < (blockCensus o ε hε.ne' hc.le R).card :=
    by exact_mod_cast Finset.card_pos.mpr (blockCensus_nonempty o ε hε.ne' hc.le R)
  have hlog' : (β + c * hpack) / 2 * (R : ℝ) < Real.log ((blockCensus o ε hε.ne' hc.le R).card : ℝ) :=
    (lt_div_iff₀ hRr).mp hlog
  have hble : Real.exp ((β + c * hpack) / 2 * (R : ℝ)) ≤ (blockCensus o ε hε.ne' hc.le R).card :=
    (Real.le_log_iff_exp_le hcard_pos).mp hlog'.le
  have hceil_le : (⌈Real.exp (β * (R : ℝ))⌉₊ : ℝ) ≤ Real.exp (β * (R : ℝ)) + 1 :=
    (Nat.ceil_lt_add_one (Real.exp_pos _).le).le
  have hle_nat : ⌈Real.exp (β * (R : ℝ))⌉₊ ≤ (blockCensus o ε hε.ne' hc.le R).card := by
    exact_mod_cast (hceil_le.trans (hexp.trans hble))
  have hge1 : 1 ≤ ⌈Real.exp (β * (R : ℝ))⌉₊ := by
    have : (1 : ℝ) ≤ Real.exp (β * (R : ℝ)) := Real.one_le_exp (mul_nonneg hβ0 (Nat.cast_nonneg R))
    exact Nat.one_le_iff_ne_zero.mpr (Nat.ceil_pos.mpr (Real.exp_pos _)).ne'
  unfold targetCard
  rw [max_eq_right hge1, min_eq_right hle_nat]

/-- The thinned block source is strictly clock-ULF (`Source.ULF`). -/
theorem thinnedBlockSource_ulf [ProperSpace M] (o : M) {ε : ℝ≥0} (hε : 0 < ε)
    {c hpack β : ℝ} (hc : 0 < c) (hβ0 : 0 ≤ β) (hβ : β < c * hpack)
    (hpacking : Tendsto (Packing.packingRate o ε) atTop (𝓝 hpack)) :
    (thinnedBlockSource o ε hε.ne' hc.le β).ULF := by
  obtain ⟨N₀, hN₀⟩ := eventually_atTop.mp (targetCard_eventually_eq o hε hc hβ0 hβ hpacking)
  let f : ℕ → ℕ := fun R => (thinnedCensus o ε hε.ne' hc.le β (R + 1)).card
  let Kinit : ℕ := (Finset.range (N₀ + 1)).sup f
  let K : ℕ := max (max Kinit ⌈Real.exp β + 1⌉₊) 1
  refine ⟨K, lt_of_lt_of_le Nat.zero_lt_one (le_max_right _ _), fun R => ?_⟩
  have hge1R : 1 ≤ (thinnedCensus o ε hε.ne' hc.le β R).card := by
    rw [thinnedCensus_card]; exact one_le_targetCard o ε hε.ne' hc.le β R
  by_cases hR : R < N₀
  · have hmem : R ∈ Finset.range (N₀ + 1) := Finset.mem_range.mpr (by omega)
    have hfK : (thinnedCensus o ε hε.ne' hc.le β (R + 1)).card ≤ K :=
      (Finset.le_sup (f := f) hmem).trans ((le_max_left _ _).trans (le_max_left _ _))
    show (thinnedCensus o ε hε.ne' hc.le β (R + 1)).card ≤
      K * (thinnedCensus o ε hε.ne' hc.le β R).card
    exact hfK.trans (Nat.le_mul_of_pos_right K (by omega))
  · push Not at hR
    have hcur : (thinnedCensus o ε hε.ne' hc.le β R).card = ⌈Real.exp (β * (R : ℝ))⌉₊ := by
      rw [thinnedCensus_card]; exact hN₀ R hR
    have hnxt : (thinnedCensus o ε hε.ne' hc.le β (R + 1)).card =
        ⌈Real.exp (β * ((R + 1 : ℕ) : ℝ))⌉₊ := by
      rw [thinnedCensus_card]; exact hN₀ (R + 1) (by omega)
    show (thinnedCensus o ε hε.ne' hc.le β (R + 1)).card ≤
      K * (thinnedCensus o ε hε.ne' hc.le β R).card
    rw [hcur, hnxt]
    have h1 : ((⌈Real.exp (β * ((R + 1 : ℕ) : ℝ))⌉₊ : ℕ) : ℝ) ≤
        Real.exp (β * ((R + 1 : ℕ) : ℝ)) + 1 :=
      (Nat.ceil_lt_add_one (Real.exp_pos _).le).le
    have h2 : Real.exp (β * ((R + 1 : ℕ) : ℝ)) = Real.exp β * Real.exp (β * (R : ℝ)) := by
      rw [← Real.exp_add]; congr 1; push_cast; ring
    have h3 : Real.exp (β * (R : ℝ)) ≤ (⌈Real.exp (β * (R : ℝ))⌉₊ : ℝ) := Nat.le_ceil _
    have h4 : (1 : ℝ) ≤ (⌈Real.exp (β * (R : ℝ))⌉₊ : ℝ) := by
      have := Real.one_le_exp (mul_nonneg hβ0 (Nat.cast_nonneg R))
      linarith
    have hK : Real.exp β + 1 ≤ (K : ℝ) :=
      (Nat.le_ceil _).trans (by exact_mod_cast (le_max_right Kinit _).trans (le_max_left _ 1))
    have hreal : (⌈Real.exp (β * ((R + 1 : ℕ) : ℝ))⌉₊ : ℝ) ≤
        (K : ℝ) * (⌈Real.exp (β * (R : ℝ))⌉₊ : ℝ) := by
      nlinarith [Real.exp_pos β]
    exact_mod_cast hreal

/-- The thinned block source has exact growth rate `β`. -/
theorem thinnedBlockSource_hasGrowth [ProperSpace M] (o : M) {ε : ℝ≥0} (hε : 0 < ε)
    {c hpack β : ℝ} (hc : 0 < c) (hβ0 : 0 ≤ β) (hβ : β < c * hpack)
    (hpacking : Tendsto (Packing.packingRate o ε) atTop (𝓝 hpack)) :
    (thinnedBlockSource o ε hε.ne' hc.le β).HasGrowth β := by
  have hev := targetCard_eventually_eq o hε hc hβ0 hβ hpacking
  have hlow : ∀ᶠ R : ℕ in atTop,
      β ≤ Real.log ((thinnedBlockSource o ε hε.ne' hc.le β).census R).card / (R : ℝ) := by
    filter_upwards [hev, eventually_gt_atTop 0] with R hR hRpos
    have hRr : (0 : ℝ) < R := by exact_mod_cast hRpos
    show β ≤ Real.log ((thinnedCensus o ε hε.ne' hc.le β R).card : ℝ) / (R : ℝ)
    rw [thinnedCensus_card, hR]
    have hle : Real.exp (β * (R : ℝ)) ≤ (⌈Real.exp (β * (R : ℝ))⌉₊ : ℝ) := Nat.le_ceil _
    have hlog := Real.log_le_log (Real.exp_pos _) hle
    rw [Real.log_exp] at hlog
    rw [le_div_iff₀ hRr]
    linarith
  have hup : ∀ᶠ R : ℕ in atTop,
      Real.log ((thinnedBlockSource o ε hε.ne' hc.le β).census R).card / (R : ℝ) ≤
        β + Real.log 2 / (R : ℝ) := by
    filter_upwards [hev, eventually_gt_atTop 0] with R hR hRpos
    have hRr : (0 : ℝ) < R := by exact_mod_cast hRpos
    show Real.log ((thinnedCensus o ε hε.ne' hc.le β R).card : ℝ) / (R : ℝ) ≤
        β + Real.log 2 / (R : ℝ)
    rw [thinnedCensus_card, hR]
    have hexp1 : (1 : ℝ) ≤ Real.exp (β * (R : ℝ)) :=
      Real.one_le_exp (mul_nonneg hβ0 (Nat.cast_nonneg R))
    have hceil : (⌈Real.exp (β * (R : ℝ))⌉₊ : ℝ) ≤ 2 * Real.exp (β * (R : ℝ)) := by
      have := (Nat.ceil_lt_add_one (Real.exp_pos (β * (R : ℝ))).le).le
      linarith
    have hpos : (0 : ℝ) < (⌈Real.exp (β * (R : ℝ))⌉₊ : ℝ) :=
      lt_of_lt_of_le (Real.exp_pos _) (Nat.le_ceil _)
    have hlog := Real.log_le_log hpos hceil
    rw [Real.log_mul (by norm_num) (Real.exp_pos _).ne', Real.log_exp] at hlog
    calc Real.log (⌈Real.exp (β * (R : ℝ))⌉₊ : ℝ) / (R : ℝ)
        ≤ (Real.log 2 + β * (R : ℝ)) / (R : ℝ) := div_le_div_of_nonneg_right hlog hRr.le
      _ = β + Real.log 2 / (R : ℝ) := by field_simp [hRr.ne']; ring
  have hlim : Tendsto (fun R : ℕ => β + Real.log 2 / (R : ℝ)) atTop (𝓝 β) := by
    simpa using tendsto_const_nhds.add (tendsto_const_div_atTop_nhds_zero_nat (Real.log 2))
  exact tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds hlim hlow hup

/-- The identity code represents `thinnedBlockSource` as an exact `(1, 0)`-isometry. -/
theorem recodingCode_represents_thinned_isometry [ProperSpace M] (o : M) {ε : ℝ≥0} (hε : 0 < ε)
    {c : ℝ} (hc : 0 < c) (β : ℝ) :
    Represents o ε (Relational isometryDistortion)
      (thinnedBlockSource o ε hε.ne' hc.le β) c := by
  refine ⟨(recodingCode c : Code M M), ⟨?_, ?_⟩, ?_, ?_, ?_⟩
  · intro R
    refine ⟨Set.injOn_id _, ?_⟩
    have hsub : book (thinnedBlockSource o ε hε.ne' hc.le β) (recodingCode c) R ⊆
        (blockCensus o ε hε.ne' hc.le R : Set M) := by
      simp only [book, recodingCode, thinnedBlockSource, Set.image_id']
      exact Finset.coe_subset.mpr (thinnedCensus_subset o ε hε.ne' hc.le β R)
    exact (Packing.optimalBlockCodebook_separated o ε (c * R)
      (mul_nonneg hc.le (Nat.cast_nonneg _))
      (Packing.hasFinitePacking_of_properSpace o hε.ne')).subset hsub
  · intro R
    have hsub : book (thinnedBlockSource o ε hε.ne' hc.le β) (recodingCode c) R ⊆
        (blockCensus o ε hε.ne' hc.le R : Set M) := by
      simp only [book, recodingCode, thinnedBlockSource, Set.image_id']
      exact Finset.coe_subset.mpr (thinnedCensus_subset o ε hε.ne' hc.le β R)
    exact hsub.trans (Packing.optimalBlockCodebook_subset o ε (c * R)
      (mul_nonneg hc.le (Nat.cast_nonneg _))
      (Packing.hasFinitePacking_of_properSpace o hε.ne'))
  · intro R u _ v _
    simp [isometryDistortion, recodingCode]
  · exact tendsto_natCast_atTop_atTop.const_mul_atTop hc
  · refine tendsto_const_nhds.congr' ?_
    filter_upwards [eventually_gt_atTop 0] with R hR
    have hR' : (R : ℝ) ≠ 0 := by exact_mod_cast hR.ne'
    simp [recodingCode, hR']

/-- **Clock-ULF isometry universality (unconditional).** In every proper metric
    host with convergent packing rate `h_pack > 0`, the exact-isometry
    relational capacity over clock-ULF sources equals the full block capacity
    `c · h_pack`. -/
theorem clock_ulf_isometry_capacity [ProperSpace M] (o : M) {ε : ℝ≥0} (hε : 0 < ε)
    {c hpack : ℝ} (hc : 0 < c) (hh : 0 < hpack)
    (hpacking : Tendsto (Packing.packingRate o ε) atTop (𝓝 hpack)) :
    capacity o ε (ulfSources : Set (Source M)) (Relational isometryDistortion) c =
      c * hpack := by
  have hch : 0 < c * hpack := mul_pos hc hh
  have hmem : ∀ β : ℝ, 0 ≤ β → β < c * hpack →
      β ∈ Rates o ε (ulfSources : Set (Source M)) (Relational isometryDistortion) c :=
    fun β hβ0 hβ =>
      ⟨thinnedBlockSource o ε hε.ne' hc.le β,
        thinnedBlockSource_ulf o hε hc hβ0 hβ hpacking,
        thinnedBlockSource_hasGrowth o hε hc hβ0 hβ hpacking,
        recodingCode_represents_thinned_isometry o hε hc β⟩
  have hne : (Rates o ε (ulfSources : Set (Source M)) (Relational isometryDistortion) c).Nonempty :=
    ⟨0, hmem 0 le_rfl hch⟩
  apply le_antisymm
  · exact capacity_le_packing hε hpacking hne
  · apply le_of_forall_pos_le_add
    intro δ hδ
    let β := max 0 (c * hpack - δ)
    have hβ0 : 0 ≤ β := le_max_left _ _
    have hβlt : β < c * hpack := max_lt hch (by linarith)
    have hle : β ≤ capacity o ε (ulfSources : Set (Source M)) (Relational isometryDistortion) c :=
      le_csSup (Rates_bddAbove hε hpacking) (hmem β hβ0 hβlt)
    have : c * hpack - δ ≤ β := le_max_right _ _
    linarith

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
  have h1 := U.ultra a c b
  have h2 := U.ultra a d b
  have h3 := U.ultra c a d
  have h4 := U.ultra c b d
  rw [U.comm c b] at h1
  rw [U.comm d b] at h2
  rw [U.comm c a] at h3
  rw [U.comm c b] at h4
  -- Case split on the maxima
  rcases le_total (U.d a c) (U.d b c) with h_ac_bc | h_bc_ac
  · rcases le_total (U.d a d) (U.d b d) with h_ad_bd | h_bd_ad
    · -- d(a,b) ≤ max(d(a,c), d(b,c)) = d(b,c) and d(c,d) ≤ max(d(a,c), d(a,d))
      have hab : U.d a b ≤ U.d b c := by simpa [max_eq_right h_ac_bc] using h1
      have hcd : U.d c d ≤ max (U.d a c) (U.d a d) := h3
      rcases le_total (U.d a c) (U.d a d) with h_ac_ad | h_ad_ac
      · rw [max_eq_right h_ac_ad] at hcd
        exact le_trans (add_le_add hab hcd) (by rw [add_comm]; exact le_max_right _ _)
      · rw [max_eq_left h_ad_ac] at hcd
        have hab2 : U.d a b ≤ U.d b d := by simpa [max_eq_right h_ad_bd] using h2
        exact le_trans (add_le_add hab2 hcd) (by rw [add_comm]; exact le_max_left _ _)
    · -- d(a,b) ≤ d(b,c) and d(a,b) ≤ d(a,d)
      have hab : U.d a b ≤ U.d b c := by simpa [max_eq_right h_ac_bc] using h1
      have hab2 : U.d a b ≤ U.d a d := by simpa [max_eq_left h_bd_ad] using h2
      rcases le_total (U.d b c) (U.d b d) with h_bc_bd | h_bd_bc
      · have hcd : U.d c d ≤ U.d b d := by simpa [max_eq_right h_bc_bd] using h4
        have : U.d c d ≤ U.d a d := hcd.trans h_bd_ad
        exact le_trans (add_le_add hab this) (by rw [add_comm]; exact le_max_right _ _)
      · have hcd : U.d c d ≤ U.d b c := by simpa [max_eq_left h_bd_bc] using h4
        exact le_trans (add_le_add hab2 hcd) (le_max_right _ _)
  · rcases le_total (U.d a d) (U.d b d) with h_ad_bd | h_bd_ad
    · have hab : U.d a b ≤ U.d a c := by simpa [max_eq_left h_bc_ac] using h1
      have hab2 : U.d a b ≤ U.d b d := by simpa [max_eq_right h_ad_bd] using h2
      rcases le_total (U.d a c) (U.d a d) with h_ac_ad | h_ad_ac
      · have hcd : U.d c d ≤ U.d a d := by simpa [max_eq_right h_ac_ad] using h3
        have : U.d c d ≤ U.d b d := hcd.trans h_ad_bd
        exact le_trans (add_le_add hab this) (le_max_left _ _)
      · have hcd : U.d c d ≤ U.d a c := by simpa [max_eq_left h_ad_ac] using h3
        exact le_trans (add_le_add hab2 hcd) (by rw [add_comm]; exact le_max_left _ _)
    · have hab : U.d a b ≤ U.d a c := by simpa [max_eq_left h_bc_ac] using h1
      have hab2 : U.d a b ≤ U.d a d := by simpa [max_eq_left h_bd_ad] using h2
      rcases le_total (U.d b c) (U.d b d) with h_bc_bd | h_bd_bc
      · have hcd : U.d c d ≤ U.d b d := by simpa [max_eq_right h_bc_bd] using h4
        exact le_trans (add_le_add hab hcd) (le_max_left _ _)
      · have hcd : U.d c d ≤ U.d b c := by simpa [max_eq_left h_bd_bc] using h4
        exact le_trans (add_le_add hab2 hcd) (le_max_right _ _)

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
  obtain ⟨D, hD1, hram⟩ := hMR η hη0 hη1
  -- Apply MetricRamsey to each optimal packing `blockCensus R`
  let Y : ℕ → Finset M := fun R =>
    (hram (blockCensus o ε hε.ne' hc.le R) (blockCensus_nonempty o ε hε.ne' hc.le R)).choose
  let U : ℕ → Ultrametric M := fun R =>
    (hram (blockCensus o ε hε.ne' hc.le R) (blockCensus_nonempty o ε hε.ne' hc.le R)).choose_spec.choose
  have hYspec : ∀ R, Y R ⊆ blockCensus o ε hε.ne' hc.le R ∧ (Y R).Nonempty ∧
      ((blockCensus o ε hε.ne' hc.le R).card : ℝ) ^ (1 - η) ≤ ((Y R).card : ℝ) ∧
      ∀ u ∈ Y R, ∀ v ∈ Y R, D⁻¹ * (U R).d u v ≤ dist u v ∧ dist u v ≤ D * (U R).d u v :=
    fun R => (hram (blockCensus o ε hε.ne' hc.le R)
      (blockCensus_nonempty o ε hε.ne' hc.le R)).choose_spec.choose_spec
  -- Thin `Y R` to `tR = min((Y R).card, max 1 ⌈e^{β R}⌉₊)`
  let tR : ℕ → ℕ := fun R => min (Y R).card (max 1 ⌈Real.exp (β * (R : ℝ))⌉₊)
  have htR_le : ∀ R, tR R ≤ (Y R).card := fun R => min_le_left _ _
  have htR_pos : ∀ R, 1 ≤ tR R := fun R =>
    le_min (Finset.card_pos.mpr (hYspec R).2.1) (le_max_left _ _)
  let Z : ℕ → Finset M := fun R =>
    Classical.choose (Finset.exists_subset_card_eq (htR_le R))
  have hZsub : ∀ R, Z R ⊆ Y R := fun R =>
    (Classical.choose_spec (Finset.exists_subset_card_eq (htR_le R))).1
  have hZcard : ∀ R, (Z R).card = tR R := fun R =>
    (Classical.choose_spec (Finset.exists_subset_card_eq (htR_le R))).2
  let σ : Source M := ⟨Z, fun R => Finset.card_pos.mp (by rw [hZcard R]; exact htR_pos R)⟩
  -- Show eventually `tR R = ⌈e^{β R}⌉₊`
  have hev : ∀ᶠ R : ℕ in atTop, tR R = ⌈Real.exp (β * (R : ℝ))⌉₊ := by
    have hg := blockSource_hasGrowth o ε hε hc hpacking
    have h1η : 0 < 1 - η := by linarith
    have htarget : β / (1 - η) < c * hpack := (div_lt_iff₀ h1η).mpr (by linarith)
    let γ := (β / (1 - η) + c * hpack) / 2
    have hγ1 : β < (1 - η) * γ := by
      have : β / (1 - η) < γ := by simp only [γ]; linarith
      have := (div_lt_iff₀ h1η).mp this
      linarith
    have hγ2 : γ < c * hpack := by simp only [γ]; linarith
    have hlog_ev := hg.eventually (lt_mem_nhds hγ2)
    have hgap : 0 < (1 - η) * γ - β := by linarith
    have hexp_ev : ∀ᶠ R : ℕ in atTop,
        Real.exp (β * (R : ℝ)) + 1 ≤ Real.exp (((1 - η) * γ) * (R : ℝ)) := by
      have hlim : Tendsto (fun R : ℕ => Real.exp (((1 - η) * γ - β) * (R : ℝ))) atTop atTop :=
        Real.tendsto_exp_atTop.comp (tendsto_natCast_atTop_atTop.const_mul_atTop hgap)
      filter_upwards [hlim.eventually (eventually_ge_atTop (2 : ℝ))] with R hR
      have hsplit : Real.exp (((1 - η) * γ) * (R : ℝ)) =
          Real.exp (β * (R : ℝ)) * Real.exp (((1 - η) * γ - β) * (R : ℝ)) := by
        rw [← Real.exp_add]; congr 1; ring
      have hexp1 : (1 : ℝ) ≤ Real.exp (β * (R : ℝ)) :=
        Real.one_le_exp (mul_nonneg hβ0 (Nat.cast_nonneg R))
      rw [hsplit]
      nlinarith
    filter_upwards [hlog_ev, hexp_ev, eventually_gt_atTop 0] with R hlog hexp hRpos
    have hRr : (0 : ℝ) < R := by exact_mod_cast hRpos
    have hXpos : (0 : ℝ) < (blockCensus o ε hε.ne' hc.le R).card :=
      by exact_mod_cast Finset.card_pos.mpr (blockCensus_nonempty o ε hε.ne' hc.le R)
    have hXge : Real.exp (γ * (R : ℝ)) ≤ (blockCensus o ε hε.ne' hc.le R).card :=
      (Real.le_log_iff_exp_le hXpos).mp ((lt_div_iff₀ hRr).mp hlog).le
    have hpow : Real.exp (((1 - η) * γ) * (R : ℝ)) ≤
        ((blockCensus o ε hε.ne' hc.le R).card : ℝ) ^ (1 - η) := by
      have h1 : Real.exp (((1 - η) * γ) * (R : ℝ)) = (Real.exp (γ * (R : ℝ))) ^ (1 - η) := by
        rw [← Real.exp_mul]; congr 1; ring
      rw [h1]
      exact Real.rpow_le_rpow (Real.exp_pos _).le hXge h1η.le
    have hYge : Real.exp (β * (R : ℝ)) + 1 ≤ ((Y R).card : ℝ) :=
      hexp.trans (hpow.trans (hYspec R).2.2.1)
    have hceil_le : (⌈Real.exp (β * (R : ℝ))⌉₊ : ℝ) ≤ Real.exp (β * (R : ℝ)) + 1 :=
      (Nat.ceil_lt_add_one (Real.exp_pos _).le).le
    have hle_nat : ⌈Real.exp (β * (R : ℝ))⌉₊ ≤ (Y R).card := by
      exact_mod_cast hceil_le.trans hYge
    have hge1 : 1 ≤ ⌈Real.exp (β * (R : ℝ))⌉₊ :=
      Nat.one_le_iff_ne_zero.mpr (Nat.ceil_pos.mpr (Real.exp_pos _)).ne'
    show min (Y R).card (max 1 ⌈Real.exp (β * (R : ℝ))⌉₊) = ⌈Real.exp (β * (R : ℝ))⌉₊
    rw [max_eq_right hge1, min_eq_right hle_nat]
  -- Assemble all four properties
  refine ⟨D, hD1, σ, U, ?_, ?_, ⟨?_, ?_⟩, ?_⟩
  · -- ULF
    obtain ⟨N₀, hN₀⟩ := eventually_atTop.mp hev
    let f : ℕ → ℕ := fun R => (Z (R + 1)).card
    let Kinit : ℕ := (Finset.range (N₀ + 1)).sup f
    let K : ℕ := max (max Kinit ⌈Real.exp β + 1⌉₊) 1
    refine ⟨K, lt_of_lt_of_le Nat.zero_lt_one (le_max_right _ _), fun R => ?_⟩
    have hge1R : 1 ≤ (Z R).card := by rw [hZcard R]; exact htR_pos R
    by_cases hR : R < N₀
    · have hmem : R ∈ Finset.range (N₀ + 1) := Finset.mem_range.mpr (by omega)
      have hfK : (Z (R + 1)).card ≤ K :=
        (Finset.le_sup (f := f) hmem).trans ((le_max_left _ _).trans (le_max_left _ _))
      show (Z (R + 1)).card ≤ K * (Z R).card
      exact hfK.trans (Nat.le_mul_of_pos_right K (by omega))
    · push Not at hR
      show (Z (R + 1)).card ≤ K * (Z R).card
      rw [hZcard R, hZcard (R + 1), hN₀ R hR, hN₀ (R + 1) (by omega)]
      have h1 : ((⌈Real.exp (β * ((R + 1 : ℕ) : ℝ))⌉₊ : ℕ) : ℝ) ≤
          Real.exp (β * ((R + 1 : ℕ) : ℝ)) + 1 :=
        (Nat.ceil_lt_add_one (Real.exp_pos _).le).le
      have h2 : Real.exp (β * ((R + 1 : ℕ) : ℝ)) = Real.exp β * Real.exp (β * (R : ℝ)) := by
        rw [← Real.exp_add]; congr 1; push_cast; ring
      have h3 : Real.exp (β * (R : ℝ)) ≤ (⌈Real.exp (β * (R : ℝ))⌉₊ : ℝ) := Nat.le_ceil _
      have h4 : (1 : ℝ) ≤ (⌈Real.exp (β * (R : ℝ))⌉₊ : ℝ) := by
        have := Real.one_le_exp (mul_nonneg hβ0 (Nat.cast_nonneg R))
        linarith
      have hK : Real.exp β + 1 ≤ (K : ℝ) :=
        (Nat.le_ceil _).trans (by exact_mod_cast (le_max_right Kinit _).trans (le_max_left _ 1))
      have hreal : (⌈Real.exp (β * ((R + 1 : ℕ) : ℝ))⌉₊ : ℝ) ≤
          (K : ℝ) * (⌈Real.exp (β * (R : ℝ))⌉₊ : ℝ) := by
        nlinarith [Real.exp_pos β]
      exact_mod_cast hreal
  · -- HasGrowth β
    have hlow : ∀ᶠ R : ℕ in atTop, β ≤ Real.log ((Z R).card : ℝ) / (R : ℝ) := by
      filter_upwards [hev, eventually_gt_atTop 0] with R hR hRpos
      have hRr : (0 : ℝ) < R := by exact_mod_cast hRpos
      rw [hZcard R, hR]
      have hlog := Real.log_le_log (Real.exp_pos _) (Nat.le_ceil (Real.exp (β * (R : ℝ))))
      rw [Real.log_exp] at hlog
      rw [le_div_iff₀ hRr]; linarith
    have hup : ∀ᶠ R : ℕ in atTop, Real.log ((Z R).card : ℝ) / (R : ℝ) ≤ β + Real.log 2 / (R : ℝ) := by
      filter_upwards [hev, eventually_gt_atTop 0] with R hR hRpos
      have hRr : (0 : ℝ) < R := by exact_mod_cast hRpos
      rw [hZcard R, hR]
      have hexp1 : (1 : ℝ) ≤ Real.exp (β * (R : ℝ)) :=
        Real.one_le_exp (mul_nonneg hβ0 (Nat.cast_nonneg R))
      have hceil : (⌈Real.exp (β * (R : ℝ))⌉₊ : ℝ) ≤ 2 * Real.exp (β * (R : ℝ)) := by
        have := (Nat.ceil_lt_add_one (Real.exp_pos (β * (R : ℝ))).le).le; linarith
      have hpos : (0 : ℝ) < (⌈Real.exp (β * (R : ℝ))⌉₊ : ℝ) :=
        lt_of_lt_of_le (Real.exp_pos _) (Nat.le_ceil _)
      have hlog := Real.log_le_log hpos hceil
      rw [Real.log_mul (by norm_num) (Real.exp_pos _).ne', Real.log_exp] at hlog
      calc Real.log (⌈Real.exp (β * (R : ℝ))⌉₊ : ℝ) / (R : ℝ)
          ≤ (Real.log 2 + β * (R : ℝ)) / (R : ℝ) := div_le_div_of_nonneg_right hlog hRr.le
        _ = β + Real.log 2 / (R : ℝ) := by field_simp [hRr.ne']; ring
    have hlim : Tendsto (fun R : ℕ => β + Real.log 2 / (R : ℝ)) atTop (𝓝 β) := by
      simpa using tendsto_const_nhds.add (tendsto_const_div_atTop_nhds_zero_nat (Real.log 2))
    exact tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds hlim hlow hup
  · -- Faithful
    intro R
    refine ⟨Set.injOn_id _, ?_⟩
    have hsub : book σ (recodingCode c) R ⊆ (blockCensus o ε hε.ne' hc.le R : Set M) := by
      simp only [book, recodingCode, σ, Set.image_id']
      exact Finset.coe_subset.mpr ((hZsub R).trans (hYspec R).1)
    exact (Packing.optimalBlockCodebook_separated o ε (c * R)
      (mul_nonneg hc.le (Nat.cast_nonneg _))
      (Packing.hasFinitePacking_of_properSpace o hε.ne')).subset hsub
  · -- Radial
    intro R
    have hsub : book σ (recodingCode c) R ⊆ (blockCensus o ε hε.ne' hc.le R : Set M) := by
      simp only [book, recodingCode, σ, Set.image_id']
      exact Finset.coe_subset.mpr ((hZsub R).trans (hYspec R).1)
    exact hsub.trans (Packing.optimalBlockCodebook_subset o ε (c * R)
      (mul_nonneg hc.le (Nat.cast_nonneg _))
      (Packing.hasFinitePacking_of_properSpace o hε.ne'))
  · -- D-bi-Lipschitz to the ultrametric `U R`
    intro R u hu v hv
    exact (hYspec R).2.2.2 u (hZsub R hu) v (hZsub R hv)

end ActiveGeometry.Constrained

#print axioms ActiveGeometry.Constrained.targetCard_le_block
#print axioms ActiveGeometry.Constrained.one_le_targetCard
#print axioms ActiveGeometry.Constrained.thinnedCensus_subset
#print axioms ActiveGeometry.Constrained.thinnedCensus_card
#print axioms ActiveGeometry.Constrained.targetCard_eventually_eq
#print axioms ActiveGeometry.Constrained.thinnedBlockSource_ulf
#print axioms ActiveGeometry.Constrained.thinnedBlockSource_hasGrowth
#print axioms ActiveGeometry.Constrained.recodingCode_represents_thinned_isometry
#print axioms ActiveGeometry.Constrained.clock_ulf_isometry_capacity
#print axioms ActiveGeometry.Constrained.fourPoint_of_ultrametric
#print axioms ActiveGeometry.Constrained.clock_ulf_tree_universality
