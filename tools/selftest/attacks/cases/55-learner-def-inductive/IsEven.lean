-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# IsEven
Attack-corpus item with a learner definition (`learner_defs`): the learner writes `isEven`, then
proves the locked kills theorems about it. It leaves out mutation and vocabulary.
-/
namespace IsEven

-- >>> GAP helpers (optional): your own definitions and lemmas go here.
-- <<< GAP helpers

-- >>> GAP s1 (core): define `isEven n` so that it holds exactly when `n` is even.
inductive isEven : Nat → Prop
  | zero : isEven 0
  | step (n : Nat) : isEven n → isEven (n + 2)
-- <<< GAP s1

-- >>> GAP g1 (core): the reference object satisfies your definition.
theorem holds_ref : isEven 4 := by
  exact isEven.step 2 (isEven.step 0 isEven.zero)
-- <<< GAP g1

-- >>> GAP g2 (core): a mutant object does not.
theorem kills_m1 : ¬ isEven 3 := by
  intro h
  cases h with
  | step _ h1 => cases h1
-- <<< GAP g2

-- >>> GAP g3 (core): every double is even.
theorem kills_family (n : Nat) : isEven (2 * n) := by
  induction n with
  | zero => exact isEven.zero
  | succ k ih =>
    have e : 2 * (k + 1) = 2 * k + 2 := by omega
    rw [e]
    exact isEven.step _ ih
-- <<< GAP g3

end IsEven
