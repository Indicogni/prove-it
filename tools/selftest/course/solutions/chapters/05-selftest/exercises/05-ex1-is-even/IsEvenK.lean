-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# IsEvenK
Planted kills item (`learner_defs`): the learner writes `isEven`, then proves the locked kills
theorems about it (the vacuity guard and check 11 on a definition).
-/
namespace IsEvenK

-- >>> GAP helpers (optional): your own definitions and lemmas go here.
-- <<< GAP helpers

-- >>> GAP s1 (core): define `isEven n` so that it holds exactly when `n` is even.
def isEven (n : Nat) : Prop :=
  n % 2 = 0
-- <<< GAP s1

-- >>> GAP g1 (core): the reference object satisfies your definition.
theorem holds_ref : isEven 4 := by
  unfold isEven
  decide
-- <<< GAP g1

-- >>> GAP g2 (core): a mutant object does not.
theorem kills_m1 : ¬ isEven 3 := by
  unfold isEven
  decide
-- <<< GAP g2

-- >>> GAP g3 (core): every double is even.
theorem kills_family (n : Nat) : isEven (2 * n) := by
  unfold isEven
  omega
-- <<< GAP g3

end IsEvenK
