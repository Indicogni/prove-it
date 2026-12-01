-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LogEntry
The code half of lesson 06-04's two-handed pair, "an index where the log holds 404". A log is a
list of response codes, and `entryAt` reads the entry at a position. The theorem says that some
position of one fixed log holds 404. It says nothing about any other log.
-/
namespace LogEntry

/-- The entry at position `i` of a log, counting from 0, or `none` past the end. -/
def entryAt : List Nat → Nat → Option Nat
  | [], _ => none
  | x :: _, 0 => some x
  | _ :: rest, i + 1 => entryAt rest i

/-- A short log of response codes. -/
def codes : List Nat := [200, 301, 404, 500]

#eval entryAt codes 2 -- @at at2

/-- Some position of `codes` holds 404. Which one? -/
theorem has_404 : ∃ i, entryAt codes i = some 404 := by
  exists 2 -- @at l1 -- @choice

end LogEntry
