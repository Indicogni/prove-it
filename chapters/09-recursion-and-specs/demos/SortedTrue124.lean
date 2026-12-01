-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SortedTrue124
The refutation `not_sorted_142` of `examples/SortedRules.lean`, run on `[1, 2, 4]`, a list that is
sorted. The two `cases` steps go through as before. What does `omega` say at the end?
-/
namespace SortedTrue124

inductive Sorted : List Nat → Prop
  | nil : Sorted []
  | single (x : Nat) : Sorted [x]
  | cons (x y : Nat) (rest : List Nat) : x ≤ y → Sorted (y :: rest) → Sorted (x :: y :: rest)

theorem not_sorted_124 : ¬ Sorted [1, 2, 4] := by
  intro h
  cases h
  next _ hrest =>
    cases hrest
    next h24 _ => omega

end SortedTrue124
