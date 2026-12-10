-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TwiceIsSum
Read-the-state item 44-02-st. Read the answers `isDefEq`, `whnf` and `inferType` give in
`chapters/44-writing-tactics/demos/DefEqTable.lean`, answer the questions in `ANSWERS.toml`, then
prove `twice_eq_sum`. Is `rfl` a proof of it?
-/
namespace TwiceIsSum

/-- Twice a number is the number added to itself. -/
theorem twice_eq_sum (n : Nat) : 2 * n = n + n := by
  -- >>> GAP g1 (read-state): a proof; the table in DefEqTable.lean says whether `rfl` is one.
  sorry -- GAP
  -- <<< GAP g1

end TwiceIsSum
