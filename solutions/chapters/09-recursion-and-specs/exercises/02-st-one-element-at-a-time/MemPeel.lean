-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MemPeel
Read-the-state item for lesson 09-02. The supplied proof `mem_12` uses a hypothesis `x ∈ [1, 2]`
through `List.mem_cons`, one element at a time. Read the state after the lines with anchors `c1`,
`c2` and `c3`, answer in `ANSWERS.toml`, then prove `le_nine_of_mem`.
-/
namespace MemPeel

/-- Every element of `[1, 2]` is `1` or `2`. -/
theorem mem_12 (x : Nat) (h : x ∈ [1, 2]) : x = 1 ∨ x = 2 := by
  rcases List.mem_cons.mp h with h1 | h2 -- @at c1
  · left
    exact h1
  · rcases List.mem_cons.mp h2 with h3 | h4 -- @at c2
    · right
      exact h3
    · cases h4 -- @at c3

/-- Every element of `[2, 9, 4]` is at most `9`. -/
theorem le_nine_of_mem (x : Nat) (h : x ∈ [2, 9, 4]) : x ≤ 9 := by
  -- >>> GAP g1 (read-state): take `h` apart one element at a time, as `mem_12` does.
  rcases List.mem_cons.mp h with h2 | h
  · omega
  · rcases List.mem_cons.mp h with h9 | h
    · omega
    · rcases List.mem_cons.mp h with h4 | h
      · omega
      · cases h
  -- <<< GAP g1

/-- Witness: `le_nine_of_mem` applied to a real proof that `4` is in `[2, 9, 4]`. -/
theorem le_nine_of_mem_witness : 4 ≤ 9 :=
  le_nine_of_mem 4 (by decide)

end MemPeel
