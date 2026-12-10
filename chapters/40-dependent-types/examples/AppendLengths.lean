-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AppendLengths
Lesson 40-01. Two batches of sensor readings, each a vector whose length is in its type, joined
into one batch. `append` takes the first vector apart, and its length is written `m + n`. Which
length does `#check` print for the joined batch, and in the proof of `toList_append`, what is the
length of the tail in the `cons` case? Nothing here models sensors, timestamps or memory layout.
-/
namespace AppendLengths

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Forget the length: the values, in order, as a list. -/
def Vec.toList {α : Type} {n : Nat} : Vec α n → List α
  | nil => []
  | cons a xs => a :: xs.toList

/-- The values of `xs`, then the values of `ys`. The recursion takes `xs` apart; why is the length
written `m + n` and not `n + m`? -/
def Vec.append {α : Type} {n m : Nat} : Vec α n → Vec α m → Vec α (m + n)
  | nil, ys => ys
  | cons a xs, ys => cons a (xs.append ys)

/-- Three readings from the morning. -/
def morning : Vec Nat 3 := Vec.cons 12 (Vec.cons 15 (Vec.cons 11 Vec.nil))

/-- Two readings from noon. -/
def noon : Vec Nat 2 := Vec.cons 19 (Vec.cons 21 Vec.nil)

/-- info: morning.append noon : Vec Nat (2 + 3) -/
#guard_msgs in
#check morning.append noon

/-- The day so far, as one batch of five readings. -/
def daySoFar : Vec Nat 5 := morning.append noon

#eval daySoFar.toList -- @at day

/-- Appending vectors and then forgetting the length gives the same list as forgetting first and
appending the lists. In the `cons` case, what is the length of `xs`? -/
theorem toList_append {α : Type} {n m : Nat} (xs : Vec α n) (ys : Vec α m) :
    (xs.append ys).toList = xs.toList ++ ys.toList := by
  induction xs with -- @at t1
  | nil => rfl -- @at t2
  | cons a xs ih =>
    show a :: (xs.append ys).toList = a :: (xs.toList ++ ys.toList) -- @at t3
    rw [ih] -- @at t4

end AppendLengths
