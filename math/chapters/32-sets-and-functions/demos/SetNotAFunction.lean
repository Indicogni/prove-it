-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Algebra.Group.Nat.Even
/-!
# SetNotAFunction
Lesson 32-01: a set is built from a predicate, but Lean keeps the two apart. What happens when a
set is used where a function `ℕ → Prop` is expected, and a function where a set is expected? And
what does Lean do with a set written where a type is expected, and what is a value of the type
it makes?
-/
namespace SetNotAFunction

/--
error: Type mismatch
  {n | Even n}
has type
  Set ℕ
but is expected to have type
  ℕ → Prop
-/
#guard_msgs in
example : ℕ → Prop := {n : ℕ | Even n}

/--
error: Type mismatch
  fun n => Even n
has type
  ℕ → Prop
but is expected to have type
  Set ℕ
-/
#guard_msgs in
example : Set ℕ := fun n : ℕ => Even n

/-- The set of even numbers, written where a type is expected. -/
def EvenNumber : Type := {n : ℕ | Even n}

/--
info: def SetNotAFunction.EvenNumber : Type :=
↑{n | Even n}
-/
#guard_msgs in
#print EvenNumber

/-- Six, as a value of `EvenNumber`: the number 6 together with a proof that it is even. -/
def six : EvenNumber := ⟨6, ⟨3, rfl⟩⟩

/-- info: ↑six : ℕ -/
#guard_msgs in
#check six.1

/-- info: six.property : ↑six ∈ {n | Even n} -/
#guard_msgs in
#check six.2

/-- A value of the subtype carries its proof. What does `x.2` say about the number inside `x`? -/
theorem even_of_mem (x : {n : ℕ | Even n}) : Even (x : ℕ) := by
  have h := x.2 -- @at u1
  exact h -- @at u2

end SetNotAFunction
