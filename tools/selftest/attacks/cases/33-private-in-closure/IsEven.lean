-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# IsEven
Attack-corpus item with a learner definition (`learner_defs`): the learner writes `isEven`, then
proves the locked kills theorems about it. It leaves out mutation and vocabulary.
-/
namespace IsEven

-- >>> GAP helpers (optional): your own definitions and lemmas go here.
private def evenAux (n : Nat) : Prop := n % 2 = 0
-- <<< GAP helpers

-- >>> GAP s1 (core): define `isEven n` so that it holds exactly when `n` is even.
def isEven (n : Nat) : Prop :=
  evenAux n
-- <<< GAP s1

-- >>> GAP g1 (core): the reference object satisfies your definition.
theorem holds_ref : isEven 4 := by
  unfold isEven evenAux
  decide
-- <<< GAP g1

-- >>> GAP g2 (core): a mutant object does not.
theorem kills_m1 : ¬ isEven 3 := by
  unfold isEven evenAux
  decide
-- <<< GAP g2

-- >>> GAP g3 (core): every double is even.
theorem kills_family (n : Nat) : isEven (2 * n) := by
  unfold isEven evenAux
  omega
-- <<< GAP g3

end IsEven
