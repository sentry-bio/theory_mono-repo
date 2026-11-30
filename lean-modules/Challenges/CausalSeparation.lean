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

namespace Challenges.CausalSeparation

open ActiveGeometry
open ActiveGeometry.Constrained
open ActiveGeometry.Constrained.Balloon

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
  sorry

theorem length_dropLast_of_ne_nil {w : List Bool} (hw : w ≠ []) :
    w.dropLast.length + 1 = w.length := by
  sorry

/-- Dropping `k` elements from the end of `w` reaches `w.take (w.length - k)`. -/
theorem dropLast_eq_take (w : List Bool) : w.dropLast = w.take (w.length - 1) := by
  sorry

/-- Walking up `k` parent steps from `w` in a parent-closed causal code stays
    inside the census and moves by at most `k · m`. -/
theorem causal_dist_take_le {M : Type*} [MetricSpace M]
    {σ : Source (List Bool)} {κ : Code (List Bool) M} {m : ℝ≥0}
    (hc : Causal binaryParent m σ κ) (R : ℕ) :
    ∀ (k : ℕ) (w : List Bool), w ∈ σ.census R → k ≤ w.length →
      w.take (w.length - k) ∈ σ.census R ∧
      dist (κ.addr R w) (κ.addr R (w.take (w.length - k))) ≤ (k : ℝ) * (m : ℝ) := by
  sorry

/-- **Causality is the upper Lipschitz half.** On a binary tree source, every
    `Causal binaryParent m` code obeys `dist (addr u) (addr v) ≤ m · dist u v`
    across the census, with zero additive constant. -/
theorem causal_upper_lipschitz {M : Type*} [MetricSpace M]
    {σ : Source (List Bool)} {κ : Code (List Bool) M} {m : ℝ≥0}
    (hc : Causal binaryParent m σ κ) (R : ℕ)
    {u v : List Bool} (hu : u ∈ σ.census R) (hv : v ∈ σ.census R) :
    dist (κ.addr R u) (κ.addr R v) ≤ (m : ℝ) * dist u v := by
  sorry

/-- When a causal code anchors the empty root at `o`, every word of length
    `≤ R` automatically lies in `closedBall o (m * R)`. -/
theorem causal_radial_of_root {M : Type*} [MetricSpace M] {o : M}
    {σ : Source (List Bool)} {κ : Code (List Bool) M} {m : ℝ≥0}
    (hc : Causal binaryParent m σ κ) (R : ℕ)
    (hroot : κ.addr R [] = o) {w : List Bool} (hw : w ∈ σ.census R) :
    dist o (κ.addr R w) ≤ (m : ℝ) * (w.length : ℝ) := by
  sorry

/-! ### The retentive, parent-closed, metric-ULF binary tree source -/

/-- All binary words of length at most `R`. -/
def wordsOfLengthLe (R : ℕ) : Finset (List Bool) :=
  (Finset.range (R + 1)).biUnion wordsOfLength

theorem mem_wordsOfLengthLe {R : ℕ} {w : List Bool} :
    w ∈ wordsOfLengthLe R ↔ w.length ≤ R := by
  sorry

theorem wordsOfLengthLe_mono {R : ℕ} : wordsOfLengthLe R ⊆ wordsOfLengthLe (R + 1) := by
  sorry

theorem card_wordsOfLengthLe (R : ℕ) : (wordsOfLengthLe R).card = 2 ^ (R + 1) - 1 := by
  sorry

/-- The retentive binary tree: all vertices through depth `R`. -/
def binaryTreeRetentiveSource : Source (List Bool) where
  census := wordsOfLengthLe
  census_nonempty R := ⟨[], mem_wordsOfLengthLe.mpr (by simp)⟩

theorem binaryTreeRetentiveSource_retentive : binaryTreeRetentiveSource.Retentive := by
  sorry

theorem binaryTreeRetentiveSource_parentClosed :
    binaryTreeRetentiveSource.ParentClosed binaryParent := by
  sorry

theorem binaryTreeRetentiveSource_ulf : binaryTreeRetentiveSource.ULF := by
  sorry

/-- A ball of radius `t` in the retentive binary tree meets at most `2t + 1`
    depths, each contributing at most `2^t` vertices, so the source is
    metric-ULF with `f(t) = (2t + 1) · 2^t`. -/
theorem card_ball_le_wordsOfLengthLe {R t : ℕ} {u : List Bool} :
    ((wordsOfLengthLe R).filter (fun v => dist u v ≤ (t : ℝ))).card ≤ (2 * t + 1) * 2 ^ t := by
  sorry

theorem binaryTreeRetentiveSource_metricULF : binaryTreeRetentiveSource.MetricULF := by
  sorry

theorem binaryTreeRetentiveSource_hasGrowth :
    binaryTreeRetentiveSource.HasGrowth (Real.log 2) := by
  sorry

/-! ### Permanent, causal code of the retentive binary tree into the balloon -/

/-- Every binary word `w` receives a permanent address on hub `w.length`,
    independent of the depth `R`. -/
noncomputable def balloonCausalCode : Code (List Bool) Balloon where
  addr _ w := wordToLeaf w (mem_wordsOfLength.mpr rfl)
  radius R := (R : ℝ) + 1

theorem wordToLeaf_eq_cast {R₁ R₂ : ℕ} (hR : R₁ = R₂) {w : List Bool}
    (h1 : w ∈ wordsOfLength R₁) (h2 : w ∈ wordsOfLength R₂) :
    wordToLeaf w h1 = wordToLeaf w h2 := by
  sorry

theorem balloonCausalCode_injective : Function.Injective (balloonCausalCode.addr 0) := by
  sorry

theorem balloonNDist_causal_ne {u v : List Bool} (hne : u ≠ v) :
    2 ≤ balloonNDist (balloonCausalCode.addr 0 u) (balloonCausalCode.addr 0 v) := by
  sorry

theorem balloonCausalCode_base :
    Base (hub 0) 1 binaryTreeRetentiveSource balloonCausalCode := by
  sorry

/-- The permanent code never moves an address (`Stable 0`). -/
theorem balloonCausalCode_stable :
    Stable 0 binaryTreeRetentiveSource balloonCausalCode := by
  sorry

/-- Every parent-to-child step has distance exactly `3` in the balloon (`Causal binaryParent 3`). -/
theorem balloonCausalCode_causal :
    Causal binaryParent 3 binaryTreeRetentiveSource balloonCausalCode := by
  sorry

theorem balloonCausalCode_represents :
    Represents (hub 0) 1
      (fun σ κ => Stable 0 σ κ ∧ Causal binaryParent 3 σ κ)
      binaryTreeRetentiveSource 1 := by
  sorry

/-! ### Sharp four-rung separation on the balloon -/

/-- Persistent + Causal capacity of the balloon over metric-ULF sources equals `log 2`. -/
theorem balloon_capacity_stable_causal_eq :
    capacity (hub 0) 1 (metricUlfSources : Set (Source (List Bool)))
      (fun σ κ => Stable 0 σ κ ∧ Causal binaryParent 3 σ κ) 1 = Real.log 2 := by
  sorry

theorem balloon_capacity_causal_eq :
    capacity (hub 0) 1 (metricUlfSources : Set (Source (List Bool)))
      (Causal binaryParent 3) 1 = Real.log 2 := by
  sorry

theorem balloon_capacity_persistent_eq :
    capacity (hub 0) 1 (metricUlfSources : Set (Source (List Bool)))
      (Stable 0) 1 = Real.log 2 := by
  sorry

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
  sorry

end Challenges.CausalSeparation
