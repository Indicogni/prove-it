-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ForInCards
The library names that `#print` shows inside a `for` loop: `forIn`, and the two constructors of
`ForInStep`. What does `forIn` take, and what may a loop body hand back after each pass? What do
the two defining equations of `forIn` on a list say? The last command asks which axioms the
library's loop over an array rests on.
-/
namespace ForInCards

/--
info: forIn : Array Nat → Nat → (Nat → Nat → Id (ForInStep Nat)) → Id Nat
-/
#guard_msgs in
#check (forIn : Array Nat → Nat → (Nat → Nat → Id (ForInStep Nat)) → Id Nat)

/--
info: ForIn.forIn.{u, v, u₁, u₂} {m : Type u₁ → Type u₂} {ρ : Type u} {α : outParam (Type v)}
  [self : ForIn m ρ α] {β : Type u₁} (xs : ρ) (b : β) (f : α → β → m (ForInStep β)) : m β
-/
#guard_msgs (whitespace := lax) in
#check forIn

/--
info: inductive ForInStep.{u} : Type u → Type u
number of parameters: 1
constructors:
ForInStep.done : {α : Type u} → α → ForInStep α
ForInStep.yield : {α : Type u} → α → ForInStep α
-/
#guard_msgs in
#print ForInStep

/-- info: ForInStep.yield.{u} {α : Type u} : α → ForInStep α -/
#guard_msgs in
#check ForInStep.yield

/-- info: ForInStep.done.{u} {α : Type u} : α → ForInStep α -/
#guard_msgs in
#check ForInStep.done

/--
info: List.forIn_nil.{u_1, u_2, u_3} {m : Type u_1 → Type u_2} {α : Type u_3} {β : Type u_1} [Monad m]
  {f : α → β → m (ForInStep β)} {b : β} : forIn [] b f = pure b
-/
#guard_msgs in
#check List.forIn_nil

/--
info: List.forIn_cons.{u_1, u_2, u_3} {m : Type u_1 → Type u_2} {α : Type u_3} {β : Type u_1} [Monad m]
  (f : α → β → m (ForInStep β)) (a : α) (as : List α) (b : β) :
  forIn (a :: as) b f = do
    let x ← f a b
    match x with
      | ForInStep.done b => pure b
      | ForInStep.yield b => forIn as b f
-/
#guard_msgs in
#check List.forIn_cons

/-- info: 'Array.forIn'' depends on axioms: [propext] -/
#guard_msgs in
#print axioms Array.forIn'

end ForInCards
