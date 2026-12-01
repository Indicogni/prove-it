-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace MaxAndLog.Hidden
open MaxAndLog

/-- Witness: `half_lt` at `n := 5`, where `¬5 < 2` holds. -/
-- @lesson 09-03
theorem half_lt_witness : 5 / 2 < 5 :=
  half_lt 5 (by decide)

/-- Witness: `log2_double` at `n := 1`, where `0 < 1` holds. -/
-- @lesson 09-03
theorem log2_double_witness : log2 (2 * 1) = log2 1 + 1 :=
  log2_double 1 (by decide)

/-- Witness: `le_maxList` at the element `7` of `[3, 1, 7, 2]`, where `7 ∈ [3, 1, 7, 2]` holds. -/
-- @lesson 09-02
theorem le_maxList_witness : 7 ≤ maxList 3 [1, 7, 2] :=
  le_maxList 3 [1, 7, 2] 7 (by decide)

-- @lesson 09-02
#guard maxList 3 [1, 7, 2] == 7

-- @lesson 09-02
#guard maxList 9 [] == 9 && maxList 4 [4, 2, 4] == 4

/-- Membership at a concrete list: the result is one of the four numbers. -/
-- @lesson 09-02
theorem mem_at_list : maxList 3 [1, 7, 2] ∈ [3, 1, 7, 2] :=
  maxList_mem 3 [1, 7, 2]

/-- The bound at a concrete list, for the head and for the last element. -/
-- @lesson 09-02
theorem le_at_list : 3 ≤ maxList 3 [1, 7, 2] ∧ 2 ≤ maxList 3 [1, 7, 2] :=
  ⟨le_maxList 3 [1, 7, 2] 3 (by decide), le_maxList 3 [1, 7, 2] 2 (by decide)⟩

-- @lesson 09-03
#guard log2 1024 == 10

-- @lesson 09-03
#guard log2 1 == 0 && log2 2 == 1 && log2 1023 == 9

/-- `log2_double` at a concrete number, and twice in a row. -/
-- @lesson 09-03
theorem log2_double_at : log2 (2 * (2 * 5)) = log2 5 + 1 + 1 := by
  rw [log2_double (2 * 5) (by decide), log2_double 5 (by decide)]

end MaxAndLog.Hidden
