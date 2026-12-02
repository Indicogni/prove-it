-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# StampStuck
Lesson 25-03, read-the-state item. Before a write log goes to disk, each entry gets a log sequence
number: the first entry gets `next`, the entry after it `next + 1`, and so on, so that a reader
after a crash can tell which writes it has already applied. A teammate proves that stamping keeps
every entry, by induction on the log, and `omega` fails in the step. Read the state at the anchor
`stuck`: which two lengths does `omega` see as unrelated?
-/
namespace StampStuck

/-- One write in the log: a value, or `none` for a delete (a tombstone). -/
structure Entry where
  key : String
  val : Option String
  deriving Repr, DecidableEq

/-- Give every entry a sequence number, counting up from `next`. -/
def stamp (next : Nat) : List Entry → List (Nat × Entry)
  | [] => []
  | e :: rest => (next, e) :: stamp (next + 1) rest

/-- Stamping keeps every entry: the stamped log is as long as the log. -/
theorem stamp_length (next : Nat) (log : List Entry) :
    (stamp next log).length = log.length := by
  induction log with
  | nil => simp only [stamp, List.length_nil]
  | cons e rest ih =>
    simp only [stamp, List.length_cons]
    omega -- @at stuck

end StampStuck
