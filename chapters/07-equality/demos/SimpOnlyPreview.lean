-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# SimpOnlyPreview
Read, do not write yet: `simp only [Nat.zero_add]` rewrites with the same equation as `rw`, and
it also rewrites behind `fun x =>`. Chapter 10 teaches `simp`; this file backs a preview fold of
lesson 07-04.
-/
namespace SimpOnlyPreview

example : (fun x : Nat => 0 + x) = (fun x => x) := by
  simp only [Nat.zero_add]

example (xs : List Nat) : xs.map (fun x => 0 + x) = xs.map (fun x => x) := by
  simp only [Nat.zero_add]

end SimpOnlyPreview
