-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- The safety property as the invariant (the lesson's point): inv_step fails at the counterexample
-- to induction with one grant in flight and one holder; `enter` makes two holders.
s.holders ≤ 1
theorem refute_inv_step_safety : ¬ (∀ (s t : LockInvariant.Lock) (a : LockInvariant.Act),
    LockInvariant.LockInv s → LockInvariant.Step s a t → LockInvariant.LockInv t) := by
  intro h
  have hBad := h { waiting := 0, free := 0, grants := 1, holders := 1, releases := 0 } _
    LockInvariant.Act.enter (by unfold LockInvariant.LockInv; decide)
    (LockInvariant.Step.enter _ (by decide))
  revert hBad
  unfold LockInvariant.LockInv
  decide
