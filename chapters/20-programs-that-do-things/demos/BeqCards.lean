-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BeqCards
The `#check` cards of lesson 20-02. What is the class `BEq`, and what does the `==` that
`DecidableEq` supplies compute? Four library lemmas connect `contains` and `==` to `∈` and `=`:
which of them ask for `LawfulBEq`, and which one does not?
-/
namespace BeqCards

/--
info: class BEq.{u} (α : Type u) : Type u
number of parameters: 1
fields:
  BEq.beq : α → α → Bool
constructor:
  BEq.mk.{u} {α : Type u} (beq : α → α → Bool) : BEq α
-/
#guard_msgs in
#print BEq

/--
info: @[instance_reducible] def instBEqOfDecidableEq.{u_1} :
  {α : Type u_1} → [DecidableEq α] → BEq α :=
fun {α} [DecidableEq α] => { beq := fun a b => decide (a = b) }
-/
#guard_msgs (whitespace := lax) in
#print instBEqOfDecidableEq

/--
info: @[reducible] def List.contains.{u} : {α : Type u} → [BEq α] → List α → α → Bool :=
fun {α} [BEq α] as a => List.elem a as
-/
#guard_msgs in
#print List.contains

/--
info: List.mem_of_elem_eq_true.{u} {α : Type u} [BEq α] [LawfulBEq α] {a : α} {as : List α} :
  List.elem a as = true → a ∈ as
-/
#guard_msgs (whitespace := lax) in
#check List.mem_of_elem_eq_true

/--
info: List.contains_iff_mem.{u_1} {α : Type u_1} [BEq α] [LawfulBEq α] {a : α} {as : List α} :
  as.contains a = true ↔ a ∈ as
-/
#guard_msgs (whitespace := lax) in
#check List.contains_iff_mem

/--
info: beq_iff_eq.{u_1} {α : Type u_1} [BEq α] [LawfulBEq α] {a b : α} :
  (a == b) = true ↔ a = b
-/
#guard_msgs (whitespace := lax) in
#check beq_iff_eq

/--
info: List.contains_iff_exists_mem_beq.{u_1} {α : Type u_1} [BEq α] {l : List α} {a : α} :
  l.contains a = true ↔ ∃ a', a' ∈ l ∧ (a == a') = true
-/
#guard_msgs (whitespace := lax) in
#check List.contains_iff_exists_mem_beq

end BeqCards
