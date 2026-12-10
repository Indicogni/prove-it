-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ObjK
Planted item for the vacuity guard: the learner definition `shifted` is written by
pattern-matching equations, with no `:=` on its header line.
-/
namespace ObjK

/-- A sample list. -/
def sample : List Nat := [1, 2, 3]

-- >>> GAP s1 (core): the length of `sample`, plus `n`.
def shifted : Nat → Nat
  | 0 => sample.length
  | n + 1 => sample.length + n + 1
-- <<< GAP s1

theorem kills_len : shifted 0 = sample.length := by
  -- >>> GAP g1 (core): no shift at 0.
  rfl
  -- <<< GAP g1

theorem kills_two : shifted 2 = 5 := by
  -- >>> GAP g2 (core): a closed computation.
  rfl
  -- <<< GAP g2

end ObjK
