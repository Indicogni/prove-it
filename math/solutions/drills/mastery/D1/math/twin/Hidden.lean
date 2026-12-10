-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-! Maintainer notes (not learner text; the shipped `check.toml` holds no answers). Mastery drill D1,
  math variant, twin (AUTHORING §5.2: an isomorphic item in another domain): the primary's sums
  become products. The prose "no two elements, equal or not, multiply to an element" is pinned by
  two reference sets (`twoModThree`, `twoModFour`), a family (`Set.Ioc n (n * n)`), three sets that
  are not product-free (`evens`; `{2, 4}`, where only an element times itself lands in the set;
  `{2, 3, 6}`, where only two different elements do), a family of them (`multiplesAboveOne m`) and
  three consequences. The readings caught are the primary's, each under `vacuity/extra/`.
  `split_four` and `split_five` are the primary's Schur case moved along `k ↦ 2 ^ k`: a split of
  `{2, 4, 8, 16, 32}` is a split of the exponents `{1, …, 5}`. Interleaves 32-01, 32-02, 06-04,
  05-02, 07-05, 33-04 (`Nat.mul_mod`, a remainder of a product), 12-02 and 12-06. Policy: the
  `drills` step of the Mastery math path.
-/
namespace ProductFreeSets.Hidden
open ProductFreeSets

/-- Witness: `one_not_mem` applies to the numbers of the form 3k + 2. -/
-- @lesson 32-01
theorem one_not_mem_witness : 1 ∉ twoModThree :=
  one_not_mem twoModThree productFree_twoModThree

/-- Witness: `square_not_mem` applies to the numbers of the form 3k + 2 at 5. -/
-- @lesson 32-01
theorem square_not_mem_witness : 5 * 5 ∉ twoModThree :=
  square_not_mem twoModThree productFree_twoModThree 5 (show 5 % 3 = 2 from rfl)

/-- Witness: `productFree_mono` applies to a subset of the numbers of the form 3k + 2. -/
-- @lesson 32-02
theorem productFree_mono_witness : ProductFree {2, 5} :=
  productFree_mono {2, 5} twoModThree productFree_twoModThree (by
    intro x hx
    rcases hx with rfl | rfl
    · exact (show 2 % 3 = 2 from rfl)
    · exact (show 5 % 3 = 2 from rfl))

/-- Witness: `not_productFree_multiples` applies at `m = 3`. -/
-- @lesson 32-01
theorem not_productFree_multiples_witness : ¬ ProductFree (multiplesAboveOne 3) :=
  not_productFree_multiples 3 (by decide)

/-- Witness: the hypothesis of `split_five` holds for a split of `{2, 4, 8, 16, 32}`. -/
-- @lesson 34-03
theorem split_five_witness : ¬ (ProductFree {2, 16} ∧ ProductFree {4, 8, 32}) :=
  split_five {2, 16} {4, 8, 32} (by
    ext x
    simp only [Set.mem_union, Set.mem_insert_iff, Set.mem_singleton_iff]
    omega)

end ProductFreeSets.Hidden
