-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RunLengthLog
Mixed item for chapter 25. A sensor sends one status code per second, and long stretches repeat
the same code, so the event log stores runs: a pair (code, how many times in a row). The newest
run is at the front, so recording an event touches only the front of the list. `expand` turns
the runs back into the events they stand for. Does recording an event change the events the way
appending does, for one event and for a whole batch? The file leaves out time stamps and the
size of a count.
-/
namespace RunLengthLog

/-- `n` copies of the code `v`. -/
def run (v : Nat) : Nat → List Nat
  | 0 => []
  | n + 1 => v :: run v n

/-- A run-length encoded log: pairs (code, count), newest run first. -/
abbrev Rle := List (Nat × Nat)

/-- The events a log stands for, oldest first: the older runs, then the newest run's copies. -/
def expand : Rle → List Nat
  | [] => []
  | (v, n) :: rest => expand rest ++ run v n

/-- Record the event `x`: one more in the newest run when it has the same code, otherwise a new
run of length 1 at the front. -/
def Rle.push (r : Rle) (x : Nat) : Rle :=
  match r with
  | [] => [(x, 1)]
  | (v, n) :: rest => if v = x then (v, n + 1) :: rest else (x, 1) :: (v, n) :: rest

/-- Record a batch of events, oldest first. -/
def Rle.pushAll (r : Rle) : List Nat → Rle
  | [] => r
  | x :: xs => Rle.pushAll (Rle.push r x) xs

/-- The invariant of a well-formed log: every count is at least 1, and two neighbouring runs
never have the same code (otherwise they would be one run). -/
def Rle.Inv : Rle → Prop
  | [] => True
  | [(_, n)] => 1 ≤ n
  | (v, n) :: (w, m) :: rest => 1 ≤ n ∧ v ≠ w ∧ Rle.Inv ((w, m) :: rest)

-- >>> GAP helpers (optional): your own lemmas
-- <<< GAP helpers

/-- Recording one event appends it to the events. -/
theorem expand_push (r : Rle) (x : Nat) : expand (r.push x) = expand r ++ [x] := by
  -- >>> GAP g1 (mixed): prove it for every log and every event
  sorry -- GAP
  -- <<< GAP g1

/-- Recording an event keeps a well-formed log well formed. -/
theorem push_inv (r : Rle) (x : Nat) (h : Rle.Inv r) : Rle.Inv (r.push x) := by
  -- >>> GAP g2 (mixed): prove it for every well-formed log
  sorry -- GAP
  -- <<< GAP g2

/-- Recording a batch appends the whole batch to the events. -/
theorem expand_pushAll (r : Rle) (xs : List Nat) : expand (r.pushAll xs) = expand r ++ xs := by
  -- >>> GAP g3 (mixed): prove it for every log and every batch
  sorry -- GAP
  -- <<< GAP g3

/-- Witness: the hypothesis of `push_inv` holds for a real log (three of code 7 after one of
code 2), and the event recorded repeats the newest code. -/
theorem push_inv_witness : Rle.Inv (Rle.push [(7, 3), (2, 1)] 7) :=
  push_inv [(7, 3), (2, 1)] 7 (by simp [Rle.Inv])

end RunLengthLog
