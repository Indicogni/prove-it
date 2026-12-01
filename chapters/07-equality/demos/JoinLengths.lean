-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# JoinLengths
Lists in a `calc`, with the library's list equations as reasons. Three lists are joined, and the
length of the join is the sum of the three lengths. Each link names the one law it uses: move the
brackets of the join, then spread the length over each `++`. The file says nothing about how long
a join takes to compute.
-/
namespace JoinLengths

theorem three_lengths (xs ys zs : List Nat) :
    (xs ++ ys ++ zs).length = xs.length + (ys.length + zs.length) := by
  calc (xs ++ ys ++ zs).length -- @at j0 -- @choice
      = (xs ++ (ys ++ zs)).length := by
        rw [List.append_assoc] -- @at j1 -- @safe
    _ = xs.length + (ys ++ zs).length := by
        rw [List.length_append] -- @at j2 -- @safe
    _ = xs.length + (ys.length + zs.length) := by
        rw [List.length_append] -- @at j3 -- @safe

/-! `List.length_append` takes its lists in braces. Can you hand them over as arguments? -/

/--
error: Function expected at
  List.length_append
but this term has type
  (?m.15 ++ ?m.16).length = List.length ?m.15 + List.length ?m.16

Note: Expected a function because this term is being applied to the argument
  xs
---
error: unsolved goals
xs ys : List Nat
⊢ (xs ++ ys).length = xs.length + ys.length
-/
#guard_msgs in
example (xs ys : List Nat) : (xs ++ ys).length = xs.length + ys.length := by
  rw [List.length_append xs ys]

/-! Name the argument instead: `(as := ys)` chooses the first list. -/

example (xs ys : List Nat) : (ys ++ xs).length = ys.length + xs.length := by
  rw [List.length_append (as := ys)]

end JoinLengths
