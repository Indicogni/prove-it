-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace BoundedMonotone.Hidden
open BoundedMonotone

/-! The three nodes the result cites, applied in the form BRIEF.md states them. A node stated more
narrowly (an extra hypothesis, a weaker conclusion, the arguments in another order, an argument
made implicit) fails here. The other nodes of the blueprint are the learner's to choose, so
nothing here names them. -/

/-- Node 1 as BRIEF.md states it. -/
-- @lesson 35-05
theorem node1_check (a : ℕ → ℝ) (hbdd : BddAbove (Set.range a)) (n : ℕ) :
    a n ≤ sSup (Set.range a) :=
  le_sSup_range a hbdd n

/-- Node 2 as BRIEF.md states it: no bound among its hypotheses. -/
-- @lesson 31-04
theorem node2_check (a : ℕ → ℝ) (ε : ℝ) (hε : 0 < ε) : ∃ N, sSup (Set.range a) - ε < a N :=
  exists_gt_sSup_sub a ε hε

/-- Node 4, the bridge, as BRIEF.md states it. -/
-- @lesson 35-04
theorem node4_check (a : ℕ → ℝ) (L : ℝ) :
    TendsTo a L ↔ Filter.Tendsto a Filter.atTop (nhds L) :=
  tendsTo_iff_tendsto a L

/-- The constant sequence 2 is bounded above, by 2. -/
theorem const_bdd : BddAbove (Set.range (fun _ : ℕ => (2 : ℝ))) := by
  refine ⟨2, ?_⟩
  rintro _ ⟨n, rfl⟩
  exact le_refl _

/-- Witness: node 1's hypotheses hold together, for the constant sequence 2 at index 0. -/
-- @lesson 12-02
theorem node1_witness : (fun _ : ℕ => (2 : ℝ)) 0 ≤ sSup (Set.range (fun _ : ℕ => (2 : ℝ))) :=
  le_sSup_range _ const_bdd 0

/-- Witness: node 2 applies to counting, which has no bound: its `sSup` is the junk value 0, and
some term is above `0 - 1`. A node 2 that asks for a bound fails here. -/
-- @lesson 12-02
theorem node2_witness : ∃ N, sSup (Set.range (fun n : ℕ => (n : ℝ))) - 1 < (fun n : ℕ => (n : ℝ)) N :=
  exists_gt_sSup_sub _ 1 one_pos

/-- The main theorem at the constant sequence 2. -/
-- @lesson 35-05
theorem const_tendsTo : TendsTo (fun _ : ℕ => (2 : ℝ)) (sSup (Set.range (fun _ : ℕ => (2 : ℝ)))) :=
  tendsTo_sSup _ (fun _ _ _ => le_refl _) const_bdd

/-- The second form at the same sequence. -/
-- @lesson 35-04
theorem const_tendsto :
    Filter.Tendsto (fun _ : ℕ => (2 : ℝ)) Filter.atTop (nhds (sSup (Set.range (fun _ : ℕ => (2 : ℝ))))) :=
  tendsto_sSup _ (fun _ _ _ => le_refl _) const_bdd

/-- The main theorem says something: every term from some index on is within 1 of the limit. -/
-- @lesson 35-01
theorem says_something (a : ℕ → ℝ) (hmono : Monotone a) (hbdd : BddAbove (Set.range a)) :
    ∃ N, ∀ n ≥ N, |a n - sSup (Set.range a)| < 1 :=
  tendsTo_sSup a hmono hbdd 1 one_pos

end BoundedMonotone.Hidden
