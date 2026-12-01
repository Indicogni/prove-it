-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BadStates
Lesson 11-05: the tracker of `TrackerStuck` and the odd sums of `SumOddStuck`, run on values that
a stuck induction step allows. Which values satisfy what the proof carries, break the stuck goal,
and still never come up in a real run?
-/
namespace BadStates

/-- Three counters of a request tracker, as in `TrackerStuck`, printable by `#eval`. -/
structure Tracker where
  submitted : Nat
  completed : Nat
  inFlight : Nat
  deriving Repr

/-- What can happen to the tracker: a request arrives, or one in flight completes. -/
inductive Event where
  | submit
  | complete

/-- One event, as in `TrackerStuck`. A completion with nothing in flight changes nothing. -/
def step (s : Tracker) : Event → Tracker
  | Event.submit => { s with submitted := s.submitted + 1, inFlight := s.inFlight + 1 }
  | Event.complete =>
    if 0 < s.inFlight then { s with completed := s.completed + 1, inFlight := s.inFlight - 1 }
    else s

/-- The tracker after a run of events, newest first, starting from all zeros. -/
def run : List Event → Tracker
  | [] => { submitted := 0, completed := 0, inFlight := 0 }
  | e :: es => step (run es) e

/-- The stuck case of `TrackerStuck`, as a test of one state `s`: what the proof carries holds
(`completed ≤ submitted`), the case applies (`0 < inFlight`), and the goal after one completion
fails. -/
def breaksStep (s : Tracker) : Bool :=
  decide (s.completed ≤ s.submitted) && decide (0 < s.inFlight) &&
    !decide ((step s Event.complete).completed ≤ (step s Event.complete).submitted)

/-- What the stronger claim of `TrackerStrong` says about one state. -/
def balanced (s : Tracker) : Bool :=
  decide (s.completed + s.inFlight = s.submitted)

-- Three states, written (submitted, completed, in flight).
#eval breaksStep { submitted := 5, completed := 5, inFlight := 1 } -- @at b551
#eval breaksStep { submitted := 5, completed := 6, inFlight := 1 } -- @at b561
#eval breaksStep { submitted := 0, completed := 0, inFlight := 0 } -- @at b000
#eval decide ((5 : Nat) ≤ 5) -- @at ih551
#eval decide ((6 : Nat) ≤ 5) -- @at ih561
#eval decide (0 < (0 : Nat)) -- @at h000
#eval step { submitted := 5, completed := 5, inFlight := 1 } Event.complete -- @at next551
#eval balanced { submitted := 5, completed := 5, inFlight := 1 } -- @at bal551
#eval run [Event.complete, Event.submit, Event.complete, Event.submit, Event.submit] -- @at aRun
#eval balanced (run [Event.complete, Event.submit, Event.complete, Event.submit, Event.submit]) -- @at aRunBal

/-- info: true -/
#guard_msgs in
#eval breaksStep { submitted := 5, completed := 5, inFlight := 1 }

/-- info: { submitted := 5, completed := 6, inFlight := 0 } -/
#guard_msgs in
#eval step { submitted := 5, completed := 5, inFlight := 1 } Event.complete

/-- The sum of the first `n` odd numbers, as in `SumOddStuck`. -/
def sumOdd : Nat → Nat
  | 0 => 0
  | n + 1 => sumOdd n + (2 * n + 1)

/-- Is `x` a square? Only `j` up to `x` can have `j * j = x`, so the search is finite. -/
def isSquare (x : Nat) : Bool :=
  (List.range (x + 1)).any (fun j => j * j == x)

#eval [sumOdd 0, sumOdd 1, sumOdd 2, sumOdd 3, sumOdd 4] -- @at sums
#eval isSquare 0 -- @at sq0
#eval isSquare (0 + (2 * 1 + 1)) -- @at sq3
#eval isSquare (sumOdd 1 + (2 * 1 + 1)) -- @at sqReal

/-- info: [0, 1, 4, 9, 16] -/
#guard_msgs in
#eval [sumOdd 0, sumOdd 1, sumOdd 2, sumOdd 3, sumOdd 4]

/-- info: false -/
#guard_msgs in
#eval isSquare (0 + (2 * 1 + 1))

end BadStates
