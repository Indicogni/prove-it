-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OmegaSeesIfAsAtom
A loop with an accumulator against a plain recursive count. After the two definitions are
unfolded and the induction hypothesis is used, the step is plain arithmetic, except for two
`if`s. `omega` is asked to finish. What does it make of an `if`?
-/
namespace OmegaSeesIfAsAtom

/-- How many elements of `xs` pass the test `p`. -/
def countIf (p : Nat → Bool) : List Nat → Nat
  | [] => 0
  | x :: xs => (if p x then 1 else 0) + countIf p xs

/-- The same count with an accumulator `acc`, one element at a time. -/
def countLoop (p : Nat → Bool) : List Nat → Nat → Nat
  | [], acc => acc
  | x :: xs, acc => countLoop p xs (if p x then acc + 1 else acc)

theorem countLoop_eq (p : Nat → Bool) (xs : List Nat) (acc : Nat) :
    countLoop p xs acc = acc + countIf p xs := by
  induction xs generalizing acc with
  | nil => rfl
  | cons x xs ih =>
    rw [countLoop, countIf, ih]
    omega

end OmegaSeesIfAsAtom
