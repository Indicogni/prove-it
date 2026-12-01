-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace MinAndDigits.Hidden
open MinAndDigits

/-- Witness: `tenth_lt` at `n := 25`, where `¬25 < 10` holds. -/
-- @lesson 09-03
theorem tenth_lt_witness : 25 / 10 < 25 :=
  tenth_lt 25 (by decide)

/-- Witness: `digits_mul_ten` at `n := 1`, where `0 < 1` holds. -/
-- @lesson 09-03
theorem digits_mul_ten_witness : digits (10 * 1) = digits 1 + 1 :=
  digits_mul_ten 1 (by decide)

/-- Witness: `minList_le` at the element `2` of `[6, 8, 2, 5]`, where `2 ∈ [6, 8, 2, 5]` holds. -/
-- @lesson 09-02
theorem minList_le_witness : minList 6 [8, 2, 5] ≤ 2 :=
  minList_le 6 [8, 2, 5] 2 (by decide)

-- @lesson 09-02
#guard minList 6 [8, 2, 5] == 2

-- @lesson 09-02
#guard minList 9 [] == 9 && minList 4 [4, 7, 4] == 4

/-- Membership at a concrete list: the result is one of the four numbers. -/
-- @lesson 09-02
theorem mem_at_list : minList 6 [8, 2, 5] ∈ [6, 8, 2, 5] :=
  minList_mem 6 [8, 2, 5]

/-- The bound at a concrete list, for the head and for the last element. -/
-- @lesson 09-02
theorem le_at_list : minList 6 [8, 2, 5] ≤ 6 ∧ minList 6 [8, 2, 5] ≤ 5 :=
  ⟨minList_le 6 [8, 2, 5] 6 (by decide), minList_le 6 [8, 2, 5] 5 (by decide)⟩

-- @lesson 09-03
#guard digits 1234 == 4

-- @lesson 09-03
#guard digits 0 == 1 && digits 9 == 1 && digits 10 == 2 && digits 99999 == 5

/-- `digits_mul_ten` at a concrete number, and twice in a row. -/
-- @lesson 09-03
theorem digits_mul_ten_at : digits (10 * (10 * 7)) = digits 7 + 1 + 1 := by
  rw [digits_mul_ten (10 * 7) (by decide), digits_mul_ten 7 (by decide)]

end MinAndDigits.Hidden
