-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SlotRead
Lesson 40-02, the lab model. A batch of sensor readings is a vector, and `get` reads the reading at
one slot. `get_map` says that converting every reading first and then reading a slot gives the same
value as reading the slot first and converting that one reading. Watch the type of the slot `i`:
what is it after the induction, and what does each case of the slot know?
-/
namespace SlotRead

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Apply `f` to every value; the length does not change. -/
def Vec.map {α β : Type} {n : Nat} (f : α → β) : Vec α n → Vec β n
  | nil => nil
  | cons a xs => cons (f a) (xs.map f)

/-- The value at slot `i`. Slot 0 is the first value; slot `k + 1` is slot `k` of the rest. -/
def Vec.get {α : Type} {n : Nat} : Vec α n → Fin n → α
  | cons a _, ⟨0, _⟩ => a
  | cons _ ys, ⟨k + 1, h⟩ => ys.get ⟨k, by omega⟩

/-- Convert every reading, then read slot `i`; or read slot `i`, then convert it. Same value. -/
theorem get_map {α β : Type} {n : Nat} (f : α → β) (xs : Vec α n) (i : Fin n) :
    (xs.map f).get i = f (xs.get i) := by
  induction xs with
  | nil =>
    exact nomatch i -- @at m1
  | cons a ys ih =>
    rcases i with ⟨_ | k, h⟩ -- @at m2
    · rfl -- @at m3
    · exact ih ⟨k, by omega⟩ -- @at m4

end SlotRead
