-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-! Maintainer notes (not learner text; the shipped `check.toml` holds no answers). Mastery drill D1,
  math variant (CURRICULUM §4.13; AUTHORING §5.3 item 4), graded like a gate: a definition from
  prose pinned by learner-proved kills (§5.1 kind 5), then proofs. The prose "no two elements, equal
  or not, add up to an element" is pinned by two reference sets (`odds`, `oneModThree`), a family
  (`Set.Ioc n (2 * n)`), three sets that are not sum-free (`evens`; `{1, 2}`, where only an element
  added to itself lands in the set; `{3, 5, 8}`, where only two different elements do), a family of
  them (`positiveMultiples m`) and three consequences (`zero_not_mem`, `double_not_mem`,
  `sumFree_mono`). Readings these catch, each a file under `vacuity/extra/`: two different elements
  only (`not_sumFree_one_two`), an element added to itself only (`not_sumFree_three_five_eight`),
  "some sum leaves the set" (`not_sumFree_one_two`), pairs with `a < b` only (`not_sumFree_one_two`).
  The difference reading (`a - b ∉ S`, truncated) agrees with the prose on every set and is
  accepted. `schur_four` and `schur_five` are the case k = 2 of Schur's theorem (the Schur number
  S(2) is 4); the reference forces the colours of 2, 4, 3 and 5 from the colour of 1, in a helper
  used twice. Interleaves 32-01 and 32-02 (sets as predicates, element chasing), 06-04 and 06-05
  (witnesses, quantifier order), 05-02 (a case split), 07-05 (`omega`), 12-02 and 12-06 (witnesses,
  kills), 34-03 (a symmetric case, `wlog` on the paths that take it). Policy: the `drills` step of
  the Mastery math path.
-/
namespace SumFreeSets.Hidden
open SumFreeSets

/-- Witness: `zero_not_mem` applies to the odd numbers. -/
-- @lesson 32-01
theorem zero_not_mem_witness : 0 ∉ odds :=
  zero_not_mem odds sumFree_odds

/-- Witness: `double_not_mem` applies to the odd numbers at 3. -/
-- @lesson 32-01
theorem double_not_mem_witness : 2 * 3 ∉ odds :=
  double_not_mem odds sumFree_odds 3 (show 3 % 2 = 1 from rfl)

/-- Witness: `sumFree_mono` applies to a subset of the odd numbers. -/
-- @lesson 32-02
theorem sumFree_mono_witness : SumFree {1, 3} :=
  sumFree_mono {1, 3} odds sumFree_odds (by
    intro x hx
    rcases hx with rfl | rfl
    · exact (by decide : 1 % 2 = 1)
    · exact (by decide : 3 % 2 = 1))

/-- Witness: `not_sumFree_multiples` applies at `m = 4`. -/
-- @lesson 32-01
theorem not_sumFree_multiples_witness : ¬ SumFree (positiveMultiples 4) :=
  not_sumFree_multiples 4 (by decide)

/-- Witness: the hypothesis of `schur_five` holds for a split of `{1, …, 5}`. -/
-- @lesson 34-03
theorem schur_five_witness : ¬ (SumFree {1, 4} ∧ SumFree {2, 3, 5}) :=
  schur_five {1, 4} {2, 3, 5} (by
    ext x
    simp only [Set.mem_union, Set.mem_insert_iff, Set.mem_singleton_iff, Set.mem_Icc]
    omega)

end SumFreeSets.Hidden
