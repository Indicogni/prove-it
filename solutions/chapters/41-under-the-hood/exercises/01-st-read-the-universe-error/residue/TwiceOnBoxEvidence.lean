-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TwiceOnBoxEvidence
Maintainer evidence for the protected answers of 41-01-st (not a learner file): the binder
`{α : Sort u}` (or `{α : Sort _}`) makes the application to `natBox` elaborate and still accepts
numbers and proofs (values whose type is a proposition); `{α : Type 1}` accepts `natBox` and
refuses numbers; `{α : Type u}` accepts `natBox` and refuses proofs. Checked by `./prove check` with `TwiceOnBoxEvidence.check.toml`.
-/
namespace TwiceOnBoxEvidence

universe u

structure Box where
  carrier : Type
  val : carrier

def natBox : Box := ⟨Nat, 3⟩

def twiceS {α : Sort u} (f : α → α) (a : α) : α := f (f a)

def boxTwiceS := twiceS (fun b => b) natBox

/-- info: 5 -/
#guard_msgs in
#eval twiceS (fun n => n + 2) 1

/-- info: twiceS (fun h => h) rfl : 2 + 2 = 4 -/
#guard_msgs in
#check twiceS (fun h : 2 + 2 = 4 => h) rfl

def twiceAnon {α : Sort _} (f : α → α) (a : α) : α := f (f a)

def boxTwiceAnon := twiceAnon (fun b => b) natBox

/-- info: twiceAnon (fun h => h) rfl : 2 + 2 = 4 -/
#guard_msgs in
#check twiceAnon (fun h : 2 + 2 = 4 => h) rfl

def twiceOne {α : Type 1} (f : α → α) (a : α) : α := f (f a)

def boxTwiceOne := twiceOne (fun b => b) natBox

/--
error: Application type mismatch: The argument
  Nat
has type
  Type
of sort `Type 1` but is expected to have type
  Type 1
of sort `Type 2` in the application
  @twiceOne Nat
-/
#guard_msgs in
example := twiceOne (α := Nat) (fun n => n + 2) 1

def twiceU {α : Type u} (f : α → α) (a : α) : α := f (f a)

def boxTwiceU := twiceU (fun b => b) natBox

/--
error: Application type mismatch: The argument
  2 + 2 = 4
has type
  Prop
of sort `Type` but is expected to have type
  Type
of sort `Type 1` in the application
  @twiceU (2 + 2 = 4)
-/
#guard_msgs in
example := twiceU.{0} (α := 2 + 2 = 4) (fun h => h) rfl

end TwiceOnBoxEvidence
