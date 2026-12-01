-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TrackerStuck
Lesson 11-05: a request tracker counts requests submitted, completed and still in flight. In
every run, no more requests have completed than were submitted. The proof by induction on the
run stops in one case. Is the claim false, or is the induction hypothesis too weak?
-/
namespace TrackerStuck

/-- Three counters of a request tracker. -/
structure Tracker where
  submitted : Nat
  completed : Nat
  inFlight : Nat

/-- What can happen to the tracker: a request arrives, or one in flight completes. -/
inductive Event where
  | submit
  | complete

/-- One event. A completion with nothing in flight changes nothing. -/
def step (s : Tracker) : Event → Tracker
  | Event.submit => { s with submitted := s.submitted + 1, inFlight := s.inFlight + 1 }
  | Event.complete =>
    if 0 < s.inFlight then { s with completed := s.completed + 1, inFlight := s.inFlight - 1 }
    else s

/-- The tracker after a run of events, newest first, starting from all zeros. -/
def run : List Event → Tracker
  | [] => { submitted := 0, completed := 0, inFlight := 0 }
  | e :: es => step (run es) e

/-- No run completes more requests than it submits. -/
theorem completed_le_submitted (es : List Event) :
    (run es).completed ≤ (run es).submitted := by
  induction es with -- @at s1
  | nil => decide -- @at s2
  | cons e es ih =>
    cases e with -- @at s3
    | submit =>
      show (step (run es) Event.submit).completed ≤ (step (run es) Event.submit).submitted -- @at s4
      simp only [step] -- @at s5
      omega -- @at s6
    | complete =>
      show (step (run es) Event.complete).completed ≤ (step (run es) Event.complete).submitted -- @at s7
      by_cases h : 0 < (run es).inFlight -- @at s8
      · simp only [step, ite_eq_left h] -- @at s9
        omega -- @at s10
      · simp only [step, ite_eq_right h] -- @at s11
        omega -- @at s12

end TrackerStuck
