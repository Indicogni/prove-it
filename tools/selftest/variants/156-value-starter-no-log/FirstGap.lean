-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FirstGap
Planted value item (open-00-requests §5, §29): the learner writes one number; a hidden `#guard`
evaluates it. A supplied `#eval` prints a value the learner must not be shown in the raw log.
-/
namespace FirstGap

/-- The function under test. -/
def poly (n : Nat) : Nat := n * n + 1

#eval poly 7

/-- Your answer: the smallest `n` with `poly n > 30`. -/
def answer : Nat :=
  -- >>> GAP g1 (warm-up): a number from 0 up
  sorry -- GAP
  -- <<< GAP g1

end FirstGap
