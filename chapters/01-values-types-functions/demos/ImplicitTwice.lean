-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ImplicitTwice
Lesson 01-04: `twice` once more, now for any type `α` (read "alpha"), not only `Nat`. The type is
an argument in curly braces. Who supplies it at each call below, and what does `@` change?
-/
namespace ImplicitTwice

/-- Apply `f` two times, for values of any type `α`. -/
def twice {α : Type} (f : α → α) (x : α) : α := f (f x)

/-- info: 16 -/
#guard_msgs in
#eval twice (· + 3) 10

/-- info: "hi!!" -/
#guard_msgs in
#eval twice (fun s => s ++ "!") "hi"

/-- info: @twice : {α : Type} → (α → α) → α → α -/
#guard_msgs in
#check @twice

/-- info: twice : (?m.1 → ?m.1) → ?m.1 → ?m.1 -/
#guard_msgs in
#check (twice)

/-- info: twice : (Nat → Nat) → Nat → Nat -/
#guard_msgs in
#check twice (α := Nat)

/-- info: 20 -/
#guard_msgs in
#eval @twice Nat (· * 2) 5

end ImplicitTwice
