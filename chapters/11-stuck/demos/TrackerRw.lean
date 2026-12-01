-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TrackerRw
Lesson 11-05: the completion step of `TrackerStrong`, with `rw` in place of `simp only`. The
`if` is gone after the rewrite. What is left of the record, and can `omega` read it?
-/
namespace TrackerRw

/-- Three counters of a request tracker, as in `TrackerStrong`. -/
structure Tracker where
  submitted : Nat
  completed : Nat
  inFlight : Nat

/-- What can happen to the tracker: a request arrives, or one in flight completes. -/
inductive Event where
  | submit
  | complete

/-- One event, as in `TrackerStrong`. -/
def step (s : Tracker) : Event → Tracker
  | Event.submit => { s with submitted := s.submitted + 1, inFlight := s.inFlight + 1 }
  | Event.complete =>
    if 0 < s.inFlight then { s with completed := s.completed + 1, inFlight := s.inFlight - 1 }
    else s

/-- The completion step from a balanced state with a request in flight. -/
theorem complete_balanced (s : Tracker) (ih : s.completed + s.inFlight = s.submitted)
    (h : 0 < s.inFlight) :
    (step s Event.complete).completed + (step s Event.complete).inFlight =
      (step s Event.complete).submitted := by
  rw [step, ite_eq_left h] -- @at r1
  omega -- @at r2

end TrackerRw
