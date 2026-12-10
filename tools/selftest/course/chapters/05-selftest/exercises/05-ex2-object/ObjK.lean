-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ObjK
Planted item for check 11's objects: the kill names the supplied list `sample`, and the learner's
definition must use it; the vocabulary names it, so it is allowed (41-03-ex4m's setoid).
-/
namespace ObjK

/-- A sample list. -/
def sample : List Nat := [1, 2, 3]

-- >>> GAP s1 (core): the length of `sample`, plus `n`.
def shifted (n : Nat) : Nat :=
  sorry -- GAP
-- <<< GAP s1

theorem kills_len : shifted 0 = sample.length := by
  -- >>> GAP g1 (core): no shift at 0.
  sorry -- GAP
  -- <<< GAP g1

theorem kills_two : shifted 2 = 5 := by
  -- >>> GAP g2 (core): a closed computation.
  sorry -- GAP
  -- <<< GAP g2

end ObjK
