-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CountDown
A countdown with a budget, for the 09-04 recap in `CONCEPTS.md`. It walks `n` down to 0, one call
per step. What can every answer it gives be? Nothing here says which budget is enough.
-/
namespace CountDown

/-- What a fuel-bounded count can report: an answer, or that the budget ran out. -/
inductive Outcome where
  | done (steps : Nat)
  | outOfFuel
  deriving Repr, DecidableEq

/-- Count `n` down to 0 within `fuel` calls; the answer is always `Outcome.done 0`. -/
def countDown : Nat → Nat → Outcome
  | 0, _ => Outcome.outOfFuel
  | fuel + 1, n => if n = 0 then Outcome.done 0 else countDown fuel (n - 1)

#eval countDown 3 5 -- @at short

#eval countDown 6 5 -- @at enough

/-- Every answer the countdown gives is `Outcome.done 0`. -/
theorem countDown_done (fuel n k : Nat) (h : countDown fuel n = Outcome.done k) : k = 0 := by
  induction fuel generalizing n
  next => cases h
  next fuel ih =>
    rw [countDown] at h
    split at h
    · cases h
      rfl
    · exact ih (n - 1) h

end CountDown
