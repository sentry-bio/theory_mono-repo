/-
  Rung 3 of the admissibility ladder: Causal separation on the balloon
  ====================================================================

  The admissibility ladder has four rungs:
      (1) Block       (`noExtra`)
      (2) Persistent  (`Stable 0` over retentive sources)
      (3) Causal      (`Causal parent m`: bounded parent-to-child step)
      (4) Relational  (`Relational q`: two-sided coarse quasi-isometry)

  `Persistent.lean` settled rung 2 up to the scale gap (and outright under
  bounded geometry). This module settles rung 3's structural role and proves
  the sharpest separation of the entire four-rung ladder on the balloon `B`:

  1. **Causality is the upper Lipschitz half.** On the rooted binary tree
     (words with prefix parent `binaryParent`), any `Causal binaryParent m`
     code satisfies the upper bound `dist (addr u) (addr v) ≤ m · dist u v`
     (`causal_upper_lipschitz`), and if the root maps to `o`, automatically
     satisfies the radial budget `dist o (addr w) ≤ m · w.length`.

  2. **All three local/upper rungs are free on the balloon.** Taking the
     retentive binary tree `binaryTreeRetentiveSource` (all words of length
     `≤ R`, growth `log 2`, `Retentive`, `ParentClosed`, `MetricULF`, `ULF`),
     the permanent address map `w ↦ wordToLeaf w` satisfies simultaneously:
     * `Base (hub 0) 1` (1-separated inside radius `R + 1`, rate `c = 1`),
     * `Stable 0` (addresses never move across depths), and
     * `Causal binaryParent 3` (every parent-to-child step has distance `3`).

  3. **Sharp four-rung separation.** Over metric-ULF sources (and over
     retentive metric-ULF sources) at `ε = c = 1`:

         C_rel(B) = 0  <  log 2  =  C_{Stable 0 ∧ Causal 3}(B)
                                 =  C_{Causal 3}(B)
                                 =  C_{Stable 0}(B)
                                 =  C_block(B).

     None of persistence, causality, or their conjunction incurs any capacity
     tax on `B`. The entire jump of the ladder occurs exclusively when the
     *lower* coarse bound `D⁻¹ · d_S(u, v) − K ≤ d_M(addr u, addr v)` —
     the one inequality of the program — is imposed.
-/
import ActiveGeometry.CoarseConverse

namespace ActiveGeometry.Constrained

open Filter
open scoped ENNReal NNReal Topology
open Balloon

/-! ### Prefix parent and upper Lipschitz bound of causal codes -/

/-- Parent of a binary word in the prefix tree: drop the last bit. -/
def binaryParent : List Bool → Option (List Bool)
  | [] => none
  | a :: l => some (a :: l).dropLast

theorem binaryParent_eq_some_iff {w p : List Bool} :
    binaryParent w = some p ↔ w ≠ [] ∧ p = w.dropLast := by
  cases w with
  | nil => simp [binaryParent]
  | cons a l => simp [binaryParent, eq_comm]

theorem length_dropLast_of_ne_nil {w : List Bool} (hw : w ≠ []) :
    w.dropLast.length + 1 = w.length := by
  rw [List.length_dropLast]
  have : 0 < w.length := List.length_pos_of_ne_nil hw
  omega

/-- Dropping `k` elements from the end of `w` reaches `w.take (w.length - k)`. -/
theorem dropLast_eq_take (w : List Bool) : w.dropLast = w.take (w.length - 1) := by
  induction w with
  | nil => simp
  | cons a l ih =>
    cases l with
    | nil => simp
    | cons b bs =>
      simp only [List.dropLast_cons_of_ne_nil (List.cons_ne_nil b bs),
        List.length_cons, Nat.add_sub_cancel]
      simp [List.take_succ_cons]
      have : (b :: bs).length - 1 + 1 = (b :: bs).length := by simp
      simpa [List.length_cons] using ih

/-- Walking up `k` parent steps from `w` in a parent-closed causal code stays
    inside the census and moves by at most `k · m`. -/
theorem causal_dist_take_le {M : Type*} [MetricSpace M]
    {σ : Source (List Bool)} {κ : Code (List Bool) M} {m : ℝ≥0}
    (hc : Causal binaryParent m σ κ) (R : ℕ) :
    ∀ (k : ℕ) (w : List Bool), w ∈ σ.census R → k ≤ w.length →
      w.take (w.length - k) ∈ σ.census R ∧
      dist (κ.addr R w) (κ.addr R (w.take (w.length - k))) ≤ (k : ℝ) * (m : ℝ) := by
  intro k
  induction k with
  | zero =>
    intro w hw _
    simp [hw]
  | succ k ih =>
    intro w hw hkle
    have hne : w ≠ [] := by
      intro h; subst h; simp at hkle
    have hpar_mem : w.dropLast ∈ σ.census R :=
      hc.1 R w hw w.dropLast (binaryParent_eq_some_iff.mpr ⟨hne, rfl⟩)
    have hstep : dist (κ.addr R w) (κ.addr R w.dropLast) ≤ (m : ℝ) :=
      hc.2 R w hw w.dropLast (binaryParent_eq_some_iff.mpr ⟨hne, rfl⟩)
    have hlen : w.dropLast.length = w.length - 1 := List.length_dropLast
    have hk' : k ≤ w.dropLast.length := by omega
    obtain ⟨htake_mem, htake_dist⟩ := ih w.dropLast hpar_mem hk'
    have hteq : w.dropLast.take (w.dropLast.length - k) = w.take (w.length - (k + 1)) := by
      rw [hlen, dropLast_eq_take, List.take_take]
      congr 1
      omega
    rw [hteq] at htake_mem htake_dist
    refine ⟨htake_mem, ?_⟩
    calc dist (κ.addr R w) (κ.addr R (w.take (w.length - (k + 1))))
        ≤ dist (κ.addr R w) (κ.addr R w.dropLast) +
          dist (κ.addr R w.dropLast) (κ.addr R (w.take (w.length - (k + 1)))) :=
            dist_triangle _ _ _
      _ ≤ (m : ℝ) + (k : ℝ) * (m : ℝ) := add_le_add hstep htake_dist
      _ = ((k + 1 : ℕ) : ℝ) * (m : ℝ) := by push_cast; ring

/-- **Causality is the upper Lipschitz half.** On a binary tree source, every
    `Causal binaryParent m` code obeys `dist (addr u) (addr v) ≤ m · dist u v`
    across the census, with zero additive constant. -/
theorem causal_upper_lipschitz {M : Type*} [MetricSpace M]
    {σ : Source (List Bool)} {κ : Code (List Bool) M} {m : ℝ≥0}
    (hc : Causal binaryParent m σ κ) (R : ℕ)
    {u v : List Bool} (hu : u ∈ σ.census R) (hv : v ∈ σ.census R) :
    dist (κ.addr R u) (κ.addr R v) ≤ (m : ℝ) * dist u v := by
  let p := lcp u v
  have hpu : p ≤ u.length := lcp_le_length_left u v
  have hpv : p ≤ v.length := lcp_le_length_right u v
  have htu : u.length - (u.length - p) = p := by omega
  have htv : v.length - (v.length - p) = p := by omega
  have hpref : u.take p = v.take p := take_eq_of_le_lcp p u v le_rfl
  have hdu := (causal_dist_take_le hc R (u.length - p) u hu (Nat.sub_le _ _)).2
  have hdv := (causal_dist_take_le hc R (v.length - p) v hv (Nat.sub_le _ _)).2
  rw [htu] at hdu
  rw [htv, ← hpref] at hdv
  have hdist : dist u v = ((u.length - p : ℕ) : ℝ) + ((v.length - p : ℕ) : ℝ) := by
    change (treeNDist u v : ℝ) = _
    have hnat : treeNDist u v = (u.length - p) + (v.length - p) := by
      simp only [treeNDist, p]
      omega
    rw [hnat]; push_cast; rfl
  rw [hdist]
  calc dist (κ.addr R u) (κ.addr R v)
      ≤ dist (κ.addr R u) (κ.addr R (u.take p)) +
        dist (κ.addr R (u.take p)) (κ.addr R v) := dist_triangle _ _ _
    _ = dist (κ.addr R u) (κ.addr R (u.take p)) +
        dist (κ.addr R v) (κ.addr R (u.take p)) := by rw [dist_comm (κ.addr R (u.take p))]
    _ ≤ ((u.length - p : ℕ) : ℝ) * (m : ℝ) + ((v.length - p : ℕ) : ℝ) * (m : ℝ) :=
        add_le_add hdu hdv
    _ = (m : ℝ) * (((u.length - p : ℕ) : ℝ) + ((v.length - p : ℕ) : ℝ)) := by ring

/-- When a causal code anchors the empty root at `o`, every word of length
    `≤ R` automatically lies in `closedBall o (m * R)`. -/
theorem causal_radial_of_root {M : Type*} [MetricSpace M] {o : M}
    {σ : Source (List Bool)} {κ : Code (List Bool) M} {m : ℝ≥0}
    (hc : Causal binaryParent m σ κ) (R : ℕ)
    (hroot : κ.addr R [] = o) {w : List Bool} (hw : w ∈ σ.census R) :
    dist o (κ.addr R w) ≤ (m : ℝ) * (w.length : ℝ) := by
  have h := (causal_dist_take_le hc R w.length w hw le_rfl).2
  simp only [Nat.sub_self, List.take_zero, hroot] at h
  rw [dist_comm]
  linarith

/-! ### The retentive, parent-closed, metric-ULF binary tree source -/

/-- All binary words of length at most `R`. -/
def wordsOfLengthLe (R : ℕ) : Finset (List Bool) :=
  (Finset.range (R + 1)).biUnion wordsOfLength

theorem mem_wordsOfLengthLe {R : ℕ} {w : List Bool} :
    w ∈ wordsOfLengthLe R ↔ w.length ≤ R := by
  simp only [wordsOfLengthLe, Finset.mem_biUnion, Finset.mem_range, mem_wordsOfLength]
  constructor
  · rintro ⟨k, hk, hlen⟩; omega
  · intro hle; exact ⟨w.length, by omega, rfl⟩

theorem wordsOfLengthLe_mono {R : ℕ} : wordsOfLengthLe R ⊆ wordsOfLengthLe (R + 1) := by
  intro w hw
  exact mem_wordsOfLengthLe.mpr ((mem_wordsOfLengthLe.mp hw).trans (Nat.le_succ R))

theorem card_wordsOfLengthLe (R : ℕ) : (wordsOfLengthLe R).card = 2 ^ (R + 1) - 1 := by
  have hdisj : Set.PairwiseDisjoint (Finset.range (R + 1) : Set ℕ) wordsOfLength := by
    intro i _ j _ hij
    refine Finset.disjoint_left.mpr fun w hwi hwj => hij ?_
    exact (mem_wordsOfLength.mp hwi).symm.trans (mem_wordsOfLength.mp hwj)
  rw [wordsOfLengthLe, Finset.card_biUnion hdisj]
  have hsum : ∀ n : ℕ, ∑ i ∈ Finset.range n, (wordsOfLength i).card = 2 ^ n - 1 := by
    intro n
    induction n with
    | zero => simp
    | succ n ih =>
      rw [Finset.sum_range_succ, ih, card_wordsOfLength, pow_succ]
      have : 1 ≤ 2 ^ n := Nat.one_le_two_pow
      omega
  exact hsum (R + 1)

/-- The retentive binary tree: all vertices through depth `R`. -/
def binaryTreeRetentiveSource : Source (List Bool) where
  census := wordsOfLengthLe
  census_nonempty R := ⟨[], mem_wordsOfLengthLe.mpr (by simp)⟩

theorem binaryTreeRetentiveSource_retentive : binaryTreeRetentiveSource.Retentive :=
  fun _ => wordsOfLengthLe_mono

theorem binaryTreeRetentiveSource_parentClosed :
    binaryTreeRetentiveSource.ParentClosed binaryParent := by
  intro R w hw p hp
  obtain ⟨_, rfl⟩ := binaryParent_eq_some_iff.mp hp
  have hlen := mem_wordsOfLengthLe.mp hw
  refine mem_wordsOfLengthLe.mpr ?_
  rw [List.length_dropLast]
  omega

theorem binaryTreeRetentiveSource_ulf : binaryTreeRetentiveSource.ULF := by
  refine ⟨3, by norm_num, fun R => ?_⟩
  simp only [binaryTreeRetentiveSource, card_wordsOfLengthLe]
  have h1 : 1 ≤ 2 ^ (R + 1) := Nat.one_le_two_pow
  have h2 : 2 ^ (R + 2) = 2 * 2 ^ (R + 1) := by rw [pow_succ, mul_comm]
  have h3 : 2 ^ (R + 1) ≥ 2 := by
    have : 2 ^ 1 ≤ 2 ^ (R + 1) := Nat.pow_le_pow_right (by norm_num) (by omega)
    simpa using this
  have hnat : 2 ^ (R + 2) - 1 ≤ 3 * (2 ^ (R + 1) - 1) := by omega
  exact_mod_cast hnat

/-- A ball of radius `t` in the retentive binary tree meets at most `2t + 1`
    depths, each contributing at most `2^t` vertices, so the source is
    metric-ULF with `f(t) = (2t + 1) · 2^t`. -/
theorem card_ball_le_wordsOfLengthLe {R t : ℕ} {u : List Bool} :
    ((wordsOfLengthLe R).filter (fun v => dist u v ≤ (t : ℝ))).card ≤ (2 * t + 1) * 2 ^ t := by
  classical
  let S := (wordsOfLengthLe R).filter (fun v => dist u v ≤ (t : ℝ))
  -- Every vertex in S has length in [u.length - t, u.length + t], which lies in
  -- the image of `Finset.range (2 * t + 1)` under `fun j => u.length + j - t`.
  have hsub : S ⊆ (Finset.range (2 * t + 1)).biUnion (fun j =>
      (wordsOfLength (u.length + j - t)).filter (fun v => dist u v ≤ (t : ℝ))) := by
    intro v hv
    rcases Finset.mem_filter.mp hv with ⟨_, hd⟩
    have hd' : treeNDist u v ≤ t := by
      have : (treeNDist u v : ℝ) ≤ t := by simpa [dist] using hd
      exact_mod_cast this
    have hl1 := lcp_le_length_left u v
    have hl2 := lcp_le_length_right u v
    have hdiff1 : u.length ≤ v.length + t := by simp only [treeNDist] at hd'; omega
    have hdiff2 : v.length ≤ u.length + t := by simp only [treeNDist] at hd'; omega
    refine Finset.mem_biUnion.mpr ⟨v.length + t - u.length,
      Finset.mem_range.mpr (by omega), Finset.mem_filter.mpr ⟨?_, hd⟩⟩
    exact mem_wordsOfLength.mpr (by omega)
  -- For any fixed length `k`, vertices `v` of length `k` with `treeNDist u v ≤ t`
  -- share prefix of length `k - t` with `u`, so at most `2^t` of them exist.
  have hlevel : ∀ k : ℕ,
      ((wordsOfLength k).filter (fun v => dist u v ≤ (t : ℝ))).card ≤ 2 ^ t := by
    intro k
    let p := k - t
    let F := (wordsOfLength k).filter (fun v => dist u v ≤ (t : ℝ))
    have hpre : ∀ v ∈ F, v.take p = u.take p := by
      intro v hv
      rcases Finset.mem_filter.mp hv with ⟨hvk, hd⟩
      have hvlen : v.length = k := mem_wordsOfLength.mp hvk
      have hd' : treeNDist u v ≤ t := by
        have : (treeNDist u v : ℝ) ≤ t := by simpa [dist] using hd
        exact_mod_cast this
      have hl1 := lcp_le_length_left u v
      have hl2 := lcp_le_length_right u v
      have hlcp : p ≤ lcp u v := by
        simp only [treeNDist, hvlen] at hd'
        omega
      exact (take_eq_of_le_lcp p u v hlcp).symm
    have hmaps : ∀ v ∈ F, v.drop p ∈ wordsOfLength (k - p) := by
      intro v hv
      have hvlen : v.length = k := mem_wordsOfLength.mp (Finset.mem_filter.mp hv).1
      exact mem_wordsOfLength.mpr (by simp [hvlen])
    have hinj : Set.InjOn (fun v : List Bool => v.drop p) (F : Set (List Bool)) := by
      intro v hv w hw hvw
      have hv' := hpre v (by exact_mod_cast hv)
      have hw' := hpre w (by exact_mod_cast hw)
      have hvw' : v.drop p = w.drop p := by simpa using hvw
      calc v = v.take p ++ v.drop p := (List.take_append_drop p v).symm
        _ = u.take p ++ w.drop p := by rw [hv', hvw']
        _ = w.take p ++ w.drop p := by rw [hw']
        _ = w := List.take_append_drop p w
    calc F.card ≤ (wordsOfLength (k - p)).card := Finset.card_le_card_of_injOn _ hmaps hinj
      _ = 2 ^ (k - p) := card_wordsOfLength _
      _ ≤ 2 ^ t := Nat.pow_le_pow_right (by norm_num) (by omega)
  calc S.card
      ≤ ((Finset.range (2 * t + 1)).biUnion (fun j =>
          (wordsOfLength (u.length + j - t)).filter (fun v => dist u v ≤ (t : ℝ)))).card :=
        Finset.card_le_card hsub
    _ ≤ ∑ j ∈ Finset.range (2 * t + 1),
          ((wordsOfLength (u.length + j - t)).filter (fun v => dist u v ≤ (t : ℝ))).card :=
        Finset.card_biUnion_le
    _ ≤ ∑ _j ∈ Finset.range (2 * t + 1), 2 ^ t :=
        Finset.sum_le_sum fun j _ => hlevel (u.length + j - t)
    _ = (2 * t + 1) * 2 ^ t := by simp

theorem binaryTreeRetentiveSource_metricULF : binaryTreeRetentiveSource.MetricULF :=
  ⟨fun t => (2 * t + 1) * 2 ^ t, fun _ _ _ _ => card_ball_le_wordsOfLengthLe⟩

theorem binaryTreeRetentiveSource_hasGrowth :
    binaryTreeRetentiveSource.HasGrowth (Real.log 2) := by
  have hlow : ∀ᶠ R : ℕ in atTop,
      Real.log 2 ≤ Real.log ((binaryTreeRetentiveSource.census R).card : ℝ) / (R : ℝ) := by
    filter_upwards [eventually_gt_atTop 0] with R hR
    have hRpos : (0 : ℝ) < R := by exact_mod_cast hR
    have hcard : 2 ^ R ≤ (binaryTreeRetentiveSource.census R).card := by
      simp only [binaryTreeRetentiveSource, card_wordsOfLengthLe]
      have h1 : 1 ≤ 2 ^ R := Nat.one_le_two_pow
      rw [pow_succ]; omega
    have hlog : Real.log ((2 : ℝ) ^ R) ≤ Real.log ((binaryTreeRetentiveSource.census R).card : ℝ) :=
      Real.log_le_log (by positivity) (by exact_mod_cast hcard)
    rw [Real.log_pow] at hlog
    rw [le_div_iff₀ hRpos]
    linarith
  have hup : ∀ᶠ R : ℕ in atTop,
      Real.log ((binaryTreeRetentiveSource.census R).card : ℝ) / (R : ℝ) ≤
        ((R : ℝ) + 1) / (R : ℝ) * Real.log 2 := by
    filter_upwards [eventually_gt_atTop 0] with R hR
    have hRpos : (0 : ℝ) < R := by exact_mod_cast hR
    have hpos : (0 : ℝ) < (binaryTreeRetentiveSource.census R).card :=
      by exact_mod_cast Finset.card_pos.mpr (binaryTreeRetentiveSource.census_nonempty R)
    have hcard : (binaryTreeRetentiveSource.census R).card ≤ 2 ^ (R + 1) := by
      simp only [binaryTreeRetentiveSource, card_wordsOfLengthLe]
      exact Nat.sub_le _ _
    have hlog : Real.log ((binaryTreeRetentiveSource.census R).card : ℝ) ≤
        Real.log ((2 : ℝ) ^ (R + 1)) :=
      Real.log_le_log hpos (by exact_mod_cast hcard)
    rw [Real.log_pow] at hlog
    push_cast at hlog
    calc Real.log ((binaryTreeRetentiveSource.census R).card : ℝ) / (R : ℝ)
        ≤ (((R : ℝ) + 1) * Real.log 2) / (R : ℝ) := div_le_div_of_nonneg_right hlog hRpos.le
      _ = ((R : ℝ) + 1) / (R : ℝ) * Real.log 2 := by ring
  have hlim : Tendsto (fun R : ℕ => ((R : ℝ) + 1) / (R : ℝ) * Real.log 2)
      atTop (𝓝 (Real.log 2)) := by
    have h1 : Tendsto (fun R : ℕ => (1 : ℝ) + (R : ℝ)⁻¹) atTop (𝓝 (1 + 0)) :=
      tendsto_const_nhds.add (tendsto_inv_atTop_zero.comp tendsto_natCast_atTop_atTop)
    have h2 : Tendsto (fun R : ℕ => ((R : ℝ) + 1) / (R : ℝ)) atTop (𝓝 1) := by
      rw [add_zero] at h1
      refine h1.congr' ?_
      filter_upwards [eventually_gt_atTop 0] with R hR
      have hRne : (R : ℝ) ≠ 0 := by exact_mod_cast hR.ne'
      field_simp
    simpa using h2.mul_const (Real.log 2)
  exact tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds hlim hlow hup

/-! ### Permanent, causal code of the retentive binary tree into the balloon -/

/-- Every binary word `w` receives a permanent address on hub `w.length`,
    independent of the depth `R`. -/
noncomputable def balloonCausalCode : Code (List Bool) Balloon where
  addr _ w := wordToLeaf w (mem_wordsOfLength.mpr rfl)
  radius R := (R : ℝ) + 1

theorem wordToLeaf_eq_cast {R₁ R₂ : ℕ} (hR : R₁ = R₂) {w : List Bool}
    (h1 : w ∈ wordsOfLength R₁) (h2 : w ∈ wordsOfLength R₂) :
    wordToLeaf w h1 = wordToLeaf w h2 := by
  subst hR; rfl

theorem balloonCausalCode_injective : Function.Injective (balloonCausalCode.addr 0) := by
  intro u v h
  have hlen : u.length = v.length := by
    have := congrArg hubIndex h
    simpa [balloonCausalCode, wordToLeaf, hubIndex] using this
  have hv : v ∈ wordsOfLength u.length := mem_wordsOfLength.mpr hlen.symm
  have h' : wordToLeaf u (mem_wordsOfLength.mpr rfl) = wordToLeaf v hv := by
    simpa [balloonCausalCode] using h.trans (wordToLeaf_eq_cast hlen.symm _ hv)
  exact wordToLeaf_injective (mem_wordsOfLength.mpr rfl) hv h'

theorem balloonNDist_causal_ne {u v : List Bool} (hne : u ≠ v) :
    2 ≤ balloonNDist (balloonCausalCode.addr 0 u) (balloonCausalCode.addr 0 v) := by
  by_cases hlen : u.length = v.length
  · have hv : v ∈ wordsOfLength u.length := mem_wordsOfLength.mpr hlen.symm
    have hcast : wordToLeaf v (mem_wordsOfLength.mpr rfl) = wordToLeaf v hv :=
      wordToLeaf_eq_cast hlen.symm _ hv
    have hd := balloonNDist_wordToLeaf (R := u.length)
      (mem_wordsOfLength.mpr rfl) hv hne
    simp [balloonCausalCode, hcast, hd]
  · simp [balloonCausalCode, wordToLeaf, balloonNDist, hlen]

theorem balloonCausalCode_base :
    Base (hub 0) 1 binaryTreeRetentiveSource balloonCausalCode := by
  constructor
  · intro R
    constructor
    · intro u _ v _ h
      exact balloonCausalCode_injective h
    · intro x hx y hy hne
      rcases (Set.mem_image _ _ _).1 hx with ⟨u, _, rfl⟩
      rcases (Set.mem_image _ _ _).1 hy with ⟨v, _, rfl⟩
      have huv : u ≠ v := fun h => hne (by subst h; rfl)
      have hd : 2 ≤ balloonNDist (balloonCausalCode.addr R u) (balloonCausalCode.addr R v) :=
        balloonNDist_causal_ne huv
      have hdR : (1 : ℝ) < dist (balloonCausalCode.addr R u) (balloonCausalCode.addr R v) := by
        have : (2 : ℝ) ≤ dist (balloonCausalCode.addr R u) (balloonCausalCode.addr R v) := by
          change (2 : ℝ) ≤ (balloonNDist _ _ : ℝ)
          exact_mod_cast hd
        linarith
      rw [edist_dist, ← ENNReal.ofReal_coe_nnreal]
      exact (ENNReal.ofReal_lt_ofReal_iff (by positivity)).mpr hdR
  · intro R x hx
    rcases (Set.mem_image _ _ _).1 hx with ⟨w, hw, rfl⟩
    have hlen : w.length ≤ R := mem_wordsOfLengthLe.mp (by exact_mod_cast hw)
    rw [Metric.mem_closedBall]
    show (balloonNDist (wordToLeaf w (mem_wordsOfLength.mpr rfl)) (hub 0) : ℝ) ≤ (R : ℝ) + 1
    rw [balloonNDist_comm, wordToLeaf, balloonNDist_hub0_leaf]
    have : w.length + 1 ≤ R + 1 := by omega
    exact_mod_cast this

/-- The permanent code never moves an address (`Stable 0`). -/
theorem balloonCausalCode_stable :
    Stable 0 binaryTreeRetentiveSource balloonCausalCode := by
  intro R w _
  simp [balloonCausalCode]

/-- Every parent-to-child step has distance exactly `3` in the balloon (`Causal binaryParent 3`). -/
theorem balloonCausalCode_causal :
    Causal binaryParent 3 binaryTreeRetentiveSource balloonCausalCode := by
  refine ⟨binaryTreeRetentiveSource_parentClosed, fun R w _ p hp => ?_⟩
  obtain ⟨hne, rfl⟩ := binaryParent_eq_some_iff.mp hp
  have hlen : w.dropLast.length + 1 = w.length := length_dropLast_of_ne_nil hne
  have hne_len : w.length ≠ w.dropLast.length := by omega
  show (balloonNDist (wordToLeaf w (mem_wordsOfLength.mpr rfl))
    (wordToLeaf w.dropLast (mem_wordsOfLength.mpr rfl)) : ℝ) ≤ 3
  have hd : balloonNDist (wordToLeaf w (mem_wordsOfLength.mpr rfl))
      (wordToLeaf w.dropLast (mem_wordsOfLength.mpr rfl)) = 3 := by
    simp only [wordToLeaf, balloonNDist, hne_len, ↓reduceIte]
    unfold Nat.dist
    omega
  rw [hd]
  norm_num

theorem balloonCausalCode_represents :
    Represents (hub 0) 1
      (fun σ κ => Stable 0 σ κ ∧ Causal binaryParent 3 σ κ)
      binaryTreeRetentiveSource 1 := by
  refine ⟨balloonCausalCode, balloonCausalCode_base,
    ⟨balloonCausalCode_stable, balloonCausalCode_causal⟩, ?_, ?_⟩
  · exact tendsto_atTop_add_const_right _ _ tendsto_natCast_atTop_atTop
  · have hfun :
        (fun R : ℕ => balloonCausalCode.radius R / (R : ℝ)) =ᶠ[atTop]
          fun R => (1 : ℝ) + (R : ℝ)⁻¹ := by
      filter_upwards [eventually_gt_atTop 0] with R hR
      have hR' : (R : ℝ) ≠ 0 := by exact_mod_cast hR.ne'
      simp [balloonCausalCode]
      field_simp
    exact Tendsto.congr' hfun.symm <| by
      simpa using
        (tendsto_const_nhds : Tendsto (fun _ : ℕ => (1 : ℝ)) atTop (𝓝 1)).add
          (tendsto_inv_atTop_zero.comp tendsto_natCast_atTop_atTop)

/-! ### Sharp four-rung separation on the balloon -/

/-- Persistent + Causal capacity of the balloon over metric-ULF sources equals `log 2`. -/
theorem balloon_capacity_stable_causal_eq :
    capacity (hub 0) 1 (metricUlfSources : Set (Source (List Bool)))
      (fun σ κ => Stable 0 σ κ ∧ Causal binaryParent 3 σ κ) 1 = Real.log 2 := by
  have hach : Achievable (hub 0) 1 (metricUlfSources : Set (Source (List Bool)))
      (fun σ κ => Stable 0 σ κ ∧ Causal binaryParent 3 σ κ) (1 * Real.log 2) 1 := by
    rw [one_mul]
    exact ⟨binaryTreeRetentiveSource, binaryTreeRetentiveSource_metricULF,
      binaryTreeRetentiveSource_hasGrowth, balloonCausalCode_represents⟩
  simpa using capacity_eq_packing_of_endpoint_achievable (o := hub 0) (ε := 1) (by norm_num)
    balloon_packingRate_tendsto hach

theorem balloon_capacity_causal_eq :
    capacity (hub 0) 1 (metricUlfSources : Set (Source (List Bool)))
      (Causal binaryParent 3) 1 = Real.log 2 := by
  have hach : Achievable (hub 0) 1 (metricUlfSources : Set (Source (List Bool)))
      (Causal binaryParent 3) (1 * Real.log 2) 1 := by
    rw [one_mul]
    exact ⟨binaryTreeRetentiveSource, binaryTreeRetentiveSource_metricULF,
      binaryTreeRetentiveSource_hasGrowth,
      balloonCausalCode_represents.mono (fun _ _ h => h.2)⟩
  simpa using capacity_eq_packing_of_endpoint_achievable (o := hub 0) (ε := 1) (by norm_num)
    balloon_packingRate_tendsto hach

theorem balloon_capacity_persistent_eq :
    capacity (hub 0) 1 (metricUlfSources : Set (Source (List Bool)))
      (Stable 0) 1 = Real.log 2 := by
  have hach : Achievable (hub 0) 1 (metricUlfSources : Set (Source (List Bool)))
      (Stable 0) (1 * Real.log 2) 1 := by
    rw [one_mul]
    exact ⟨binaryTreeRetentiveSource, binaryTreeRetentiveSource_metricULF,
      binaryTreeRetentiveSource_hasGrowth,
      balloonCausalCode_represents.mono (fun _ _ h => h.1)⟩
  simpa using capacity_eq_packing_of_endpoint_achievable (o := hub 0) (ε := 1) (by norm_num)
    balloon_packingRate_tendsto hach

/-- **Sharp four-rung ladder separation on the balloon.**
    Over metric-ULF sources at `ε = c = 1`, for every lawful distortion `q`:

        C_rel(B) = 0  <  log 2  =  C_{Stable 0 ∧ Causal 3}(B)
                                =  C_{Causal 3}(B)
                                =  C_{Stable 0}(B)
                                =  C_block(B).

    Persistence and causality (the upper Lipschitz bound) incur zero tax on `B`;
    the entire jump occurs exclusively at the lower relational bound. -/
theorem balloon_four_rung_separation (q : Distortion) :
    capacity (hub 0) 1 (metricUlfSources : Set (Source (List Bool))) (Relational q) 1 = 0 ∧
    capacity (hub 0) 1 (metricUlfSources : Set (Source (List Bool)))
      (fun σ κ => Stable 0 σ κ ∧ Causal binaryParent 3 σ κ) 1 = Real.log 2 ∧
    capacity (hub 0) 1 (metricUlfSources : Set (Source (List Bool)))
      (Causal binaryParent 3) 1 = Real.log 2 ∧
    capacity (hub 0) 1 (metricUlfSources : Set (Source (List Bool)))
      (Stable 0) 1 = Real.log 2 ∧
    capacity (hub 0) 1 (metricUlfSources : Set (Source (List Bool)))
      noExtra 1 = Real.log 2 ∧
    capacity (hub 0) 1 (metricUlfSources : Set (Source (List Bool))) (Relational q) 1 <
      capacity (hub 0) 1 (metricUlfSources : Set (Source (List Bool)))
        (fun σ κ => Stable 0 σ κ ∧ Causal binaryParent 3 σ κ) 1 := by
  refine ⟨balloon_capacity_relational_eq_zero q, balloon_capacity_stable_causal_eq,
    balloon_capacity_causal_eq, balloon_capacity_persistent_eq,
    balloon_capacity_block_eq, ?_⟩
  rw [balloon_capacity_relational_eq_zero, balloon_capacity_stable_causal_eq]
  exact Real.log_pos (by norm_num)

end ActiveGeometry.Constrained

#print axioms ActiveGeometry.Constrained.binaryParent_eq_some_iff
#print axioms ActiveGeometry.Constrained.length_dropLast_of_ne_nil
#print axioms ActiveGeometry.Constrained.dropLast_eq_take
#print axioms ActiveGeometry.Constrained.causal_dist_take_le
#print axioms ActiveGeometry.Constrained.causal_upper_lipschitz
#print axioms ActiveGeometry.Constrained.causal_radial_of_root
#print axioms ActiveGeometry.Constrained.mem_wordsOfLengthLe
#print axioms ActiveGeometry.Constrained.wordsOfLengthLe_mono
#print axioms ActiveGeometry.Constrained.card_wordsOfLengthLe
#print axioms ActiveGeometry.Constrained.binaryTreeRetentiveSource_retentive
#print axioms ActiveGeometry.Constrained.binaryTreeRetentiveSource_parentClosed
#print axioms ActiveGeometry.Constrained.binaryTreeRetentiveSource_ulf
#print axioms ActiveGeometry.Constrained.card_ball_le_wordsOfLengthLe
#print axioms ActiveGeometry.Constrained.binaryTreeRetentiveSource_metricULF
#print axioms ActiveGeometry.Constrained.binaryTreeRetentiveSource_hasGrowth
#print axioms ActiveGeometry.Constrained.wordToLeaf_eq_cast
#print axioms ActiveGeometry.Constrained.balloonCausalCode_injective
#print axioms ActiveGeometry.Constrained.balloonNDist_causal_ne
#print axioms ActiveGeometry.Constrained.balloonCausalCode_base
#print axioms ActiveGeometry.Constrained.balloonCausalCode_stable
#print axioms ActiveGeometry.Constrained.balloonCausalCode_causal
#print axioms ActiveGeometry.Constrained.balloonCausalCode_represents
#print axioms ActiveGeometry.Constrained.balloon_capacity_stable_causal_eq
#print axioms ActiveGeometry.Constrained.balloon_capacity_causal_eq
#print axioms ActiveGeometry.Constrained.balloon_capacity_persistent_eq
#print axioms ActiveGeometry.Constrained.balloon_four_rung_separation
