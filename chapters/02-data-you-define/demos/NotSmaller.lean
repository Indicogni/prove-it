-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NotSmaller
A recursive call on the whole list again, instead of on a piece of it. Lean runs no program here:
what does it say about the definition?
-/
namespace NotSmaller

/-- A length function with a mistake: the recursive call gets the same list back. -/
def badLength (xs : List Nat) : Nat :=
  match xs with
  | [] => 0
  | x :: rest => badLength (x :: rest) + 1

end NotSmaller
