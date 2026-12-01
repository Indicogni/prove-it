-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MyNatPeano
The natural numbers written the way Peano wrote them: zero, and the successor of a number. How does
Lean print the value 2 of this type? And `add`, defined by recursion on its second argument: which
calls does `add two three` make?
-/
namespace MyNatPeano

/-- A natural number is `zero`, or the successor `succ n` of a natural number `n`. -/
inductive MyNat where
  | zero
  | succ (n : MyNat)

/-- The number two, built from constructors. -/
def two : MyNat := MyNat.succ (MyNat.succ MyNat.zero)

/-- info: MyNatPeano.MyNat.succ (MyNatPeano.MyNat.succ (MyNatPeano.MyNat.zero)) -/
#guard_msgs in
#eval two

/-- Addition by recursion on the second argument: `m + 0 = m` and `m + succ n = succ (m + n)`. -/
def MyNat.add (m n : MyNat) : MyNat :=
  match n with
  | MyNat.zero => m
  | MyNat.succ k => MyNat.succ (MyNat.add m k)

/-- The same number as a `Nat`, to read the answer. -/
def MyNat.toNat (n : MyNat) : Nat :=
  match n with
  | MyNat.zero => 0
  | MyNat.succ k => MyNat.toNat k + 1

/-- The number three. -/
def three : MyNat := MyNat.succ two

/-- info: 5 -/
#guard_msgs in
#eval (MyNat.add two three).toNat

example : MyNat.add two MyNat.zero = two := rfl

example : MyNat.add two three = MyNat.succ (MyNat.add two two) := rfl

/-! With a variable `n` in place of a closed number, one equation is a row of `add` and the other is
not. `rfl` can only compute: it unfolds `add` when the second argument is a constructor. -/

example (n : MyNat) : MyNat.add n MyNat.zero = n := rfl

/--
error: Type mismatch
  rfl
has type
  ?m.3 = ?m.3
but is expected to have type
  MyNat.zero.add n = n
-/
#guard_msgs in
example (n : MyNat) : MyNat.add MyNat.zero n = n := rfl

#eval (MyNat.add two three).toNat -- @at twoPlusThree

end MyNatPeano
