-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace TriangleApi.Hidden
open TriangleApi

-- Downstream check: a file written before the rename still compiles with the old name, Lean
-- tells its author which name replaces it, and the old name still means the triangular number.
-- @lesson 46-02
/--
warning: `TriangleApi.gaussSum` has been deprecated: Use `TriangleApi.triangle` instead
-/
#guard_msgs (substring := true) in
theorem downstream_old (n : ℕ) : TriangleApi.gaussSum n = ∑ i ∈ Finset.range (n + 1), i :=
  rfl

-- The old name computes the same numbers as the new one.
-- @lesson 46-02
#guard TriangleApi.gaussSum 4 = 10

/-- The formula at a concrete number: the fourth triangular number is 10. -/
-- @lesson 46-01
theorem triangle_four : triangle 4 = 10 := by
  have h := two_mul_triangle 4
  omega

/-- Choosing two out of five: 10 again, through `triangle_eq_choose`. -/
-- @lesson 46-01
theorem choose_five_two : (4 + 1).choose 2 = 10 := by
  rw [← triangle_eq_choose, triangle_four]

/-- Pairs among five objects: 10, through `card_powersetCard_two_range`. -/
-- @lesson 46-01
theorem pairs_of_five : ((Finset.range (4 + 1)).powersetCard 2).card = 10 := by
  rw [card_powersetCard_two_range, triangle_four]

-- Mathlib's declaration linters, on the whole file.
-- @lesson 46-02
#lint

end TriangleApi.Hidden
