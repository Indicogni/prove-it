-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OverLoop
Core 09-01-ex2 (code). The model is complete: `countLoop_eq` proves that a counting loop with an
accumulator agrees with a plain recursive count. Your task is the same bridge for a different
pair: `totalOver t xs` adds up the amounts in `xs` that are greater than a threshold `t`, and
`overLoop` computes the same total with an accumulator. The two loops place their `if`
differently: compare them before you copy the model.
-/
namespace OverLoop

/-- The model's spec: how many elements of `xs` pass the test `p`. -/
def countIf (p : Nat → Bool) : List Nat → Nat
  | [] => 0
  | x :: xs => (if p x then 1 else 0) + countIf p xs

/-- The model's implementation: the same count with an accumulator `acc`. -/
def countLoop (p : Nat → Bool) : List Nat → Nat → Nat
  | [], acc => acc
  | x :: xs, acc => countLoop p xs (if p x then acc + 1 else acc)

/-- The model, complete: the loop ends at its start value plus the spec's count. -/
theorem countLoop_eq (p : Nat → Bool) (xs : List Nat) (acc : Nat) :
    countLoop p xs acc = acc + countIf p xs := by
  induction xs generalizing acc
  next => rfl
  next x xs ih =>
    rw [countLoop, countIf, ih]
    split
    · omega
    · omega

/-- Your spec: the total of the amounts in `xs` that are greater than `t`. -/
def totalOver (t : Nat) : List Nat → Nat
  | [] => 0
  | x :: xs => (if t < x then x else 0) + totalOver t xs

/-- Your implementation: the same total, kept in an accumulator `acc`. The test comes first, and
each branch makes its own recursive call. -/
def overLoop (t : Nat) : List Nat → Nat → Nat
  | [], acc => acc
  | x :: xs, acc => if t < x then overLoop t xs (acc + x) else overLoop t xs acc

-- >>> GAP g1 (core): prove the loop ends at its start value plus the spec's total.
theorem overLoop_eq (t : Nat) (xs : List Nat) (acc : Nat) :
    overLoop t xs acc = acc + totalOver t xs := by
  induction xs generalizing acc
  next => rfl
  next x xs ih =>
    rw [overLoop, totalOver]
    split
    · rw [ih]
      omega
    · rw [ih]
      omega
-- <<< GAP g1

end OverLoop
