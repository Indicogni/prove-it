-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PrintFin
Lesson 21-03. What is a value of `Fin 8` made of? `#print` shows the definition; the `#check`
cards show the two lemmas that turn an equation between numbers into an equation between `Fin`
values, and the three classes behind the arrow `↑`.
-/
namespace PrintFin

/--
info: structure Fin (n : Nat) : Type
number of parameters: 1
fields:
  Fin.val : Nat
  Fin.isLt : ↑self < n
constructor:
  Fin.mk {n : Nat} (val : Nat) (isLt : val < n) : Fin n
-/
#guard_msgs in
#print Fin

/-- info: Fin.ext {n : Nat} {a b : Fin n} (h : ↑a = ↑b) : a = b -/
#guard_msgs in
#check Fin.ext

/-- info: Fin.val_inj {n : Nat} {a b : Fin n} : ↑a = ↑b ↔ a = b -/
#guard_msgs in
#check Fin.val_inj

/-- info: Coe.{u, v} (α : semiOutParam (Sort u)) (β : Sort v) : Sort (max (max 1 u) v) -/
#guard_msgs in
#check Coe

/-- info: CoeFun.{u, v} (α : Sort u) (γ : outParam (α → Sort v)) : Sort (max (max 1 u) v) -/
#guard_msgs in
#check CoeFun

/-- info: CoeSort.{u, v} (α : Sort u) (β : outParam (Sort v)) : Sort (max (max 1 u) v) -/
#guard_msgs in
#check CoeSort

end PrintFin
