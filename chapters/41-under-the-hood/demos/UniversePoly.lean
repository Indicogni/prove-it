-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# UniversePoly
Lesson 41-01: one definition for every universe. `universe u` names a level, and `Sort u` ranges
over `Prop`, `Type`, `Type 1` and so on. `twice` is used below on numbers (`α := Nat`), on
propositions (`α := Prop`) and on proofs (`α := 2 + 2 = 4`). Which floor does each `α` live on, and
which use would fail if the argument were `{α : Type}`?
-/
namespace UniversePoly

universe u

/-- Apply `f` two times. -/
def twice {α : Sort u} (f : α → α) (a : α) : α := f (f a)

/-- info: UniversePoly.twice.{u} {α : Sort u} (f : α → α) (a : α) : α -/
#guard_msgs in
#check twice

/-- info: 5 -/
#guard_msgs in
#eval twice (fun n => n + 2) 1

/-- info: twice (fun p => ¬p) True : Prop -/
#guard_msgs in
#check twice (fun p : Prop => ¬p) True

/-- info: List.{u} (α : Type u) : Type u -/
#guard_msgs in
#check List

/-- info: Prod.{u, v} (α : Type u) (β : Type v) : Type (max u v) -/
#guard_msgs in
#check Prod

/-- The same definition restricted to `Type`. -/
def twiceT {α : Type} (f : α → α) (a : α) : α := f (f a)

/-- Applying `twice` to a function on propositions is still one definition, used at `α := Prop`,
a type on the floor `Type` (since `Prop : Type`). `twiceT` accepts this use too. -/
theorem twice_not_true : twice (fun p : Prop => ¬p) True = ¬¬True := rfl

/-- A use at a proposition: `α := 2 + 2 = 4`, whose values are proofs, so `α` lives on the floor
`Prop`, which is `Sort 0`. This is the use `twiceT`, restricted to `{α : Type}`, refuses. -/
theorem twice_on_proof : twice (fun h : 2 + 2 = 4 => h) rfl = rfl := rfl

/-- `twice` once more, with no type written for `α`. Which floor does Lean give it? -/
def twiceAuto {α} (f : α → α) (a : α) : α := f (f a)

/-- info: UniversePoly.twiceAuto.{u_1} {α : Sort u_1} (f : α → α) (a : α) : α -/
#guard_msgs in
#check twiceAuto

end UniversePoly
