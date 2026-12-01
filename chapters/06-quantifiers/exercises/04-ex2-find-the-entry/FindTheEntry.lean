-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FindTheEntry
Core 06-04-ex2 (code variant). A log is a list of response codes, and `entryAt` reads the entry
at a position, counting from 0. Each statement says that some position holds a certain kind of
entry; to prove it, name the position. The last one is about every log that is not empty, so
its witness cannot depend on the codes in it. Supplied definitions; core `Nat` and `List` only.
-/
namespace FindTheEntry

/-- The entry at position `i` of a log, counting from 0, or `none` past the end. -/
def entryAt : List Nat → Nat → Option Nat
  | [], _ => none
  | x :: _, 0 => some x
  | _ :: rest, i + 1 => entryAt rest i

/-- A short log of response codes. -/
def codes : List Nat := [200, 301, 404, 500]

-- >>> GAP g1 (core): prove that some position of `codes` holds the redirect 301.
theorem has_redirect : ∃ i, entryAt codes i = some 301 := by
  sorry -- GAP
-- <<< GAP g1

-- >>> GAP g2 (core): prove that some position holds a code of 500 or more; there are two witnesses.
theorem has_server_error : ∃ i c, entryAt codes i = some c ∧ c ≥ 500 := by
  sorry -- GAP
-- <<< GAP g2

-- >>> GAP g3 (core): prove that the first entry of any non-empty log sits at some position.
theorem head_is_an_entry (x : Nat) (rest : List Nat) : ∃ i, entryAt (x :: rest) i = some x := by
  sorry -- GAP
-- <<< GAP g3

end FindTheEntry
