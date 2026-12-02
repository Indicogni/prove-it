-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.Data.HashMap
/-!
# CostModelCards
The `#check` cards of lesson 20-03: the array operations a status histogram uses, the hash map
operations a request counter uses, and the two promises the hash map lemmas ask of a key type.
What does each statement say, and which instance arguments does it ask for?
-/
namespace CostModelCards

/-- info: Array.modify.{u} {α : Type u} (xs : Array α) (i : Nat) (f : α → α) : Array α -/
#guard_msgs in
#check Array.modify

/--
info: @Array.toList_modify : ∀ {α : Type u_1} {xs : Array α} {f : α → α} {i : Nat},
  (xs.modify i f).toList = xs.toList.modify i f
-/
#guard_msgs (whitespace := lax) in
#check @Array.toList_modify

/--
info: @[implicit_reducible] def Array.push.{u} : {α : Type u} → Array α → α → Array α :=
fun {α} a v => { toList := a.toList.concat v }
-/
#guard_msgs in
#print Array.push

/--
info: Array.size_modify.{u_1} {α : Type u_1} {xs : Array α} {i : Nat} {f : α → α} :
  (xs.modify i f).size = xs.size
-/
#guard_msgs (whitespace := lax) in
#check Array.size_modify

/-- info: Array.size_push.{u} {α : Type u} {xs : Array α} (v : α) : (xs.push v).size = xs.size + 1 -/
#guard_msgs in
#check Array.size_push

/-- info: dbgTraceIfShared.{u} {α : Type u} (s : String) (a : α) : α -/
#guard_msgs in
#check dbgTraceIfShared

/-- info: Std.HashMap.{u, v} (α : Type u) (β : Type v) [BEq α] [Hashable α] : Type (max u v) -/
#guard_msgs in
#check Std.HashMap

/--
info: Std.HashMap.insert.{u, v} {α : Type u} {β : Type v} {x✝ : BEq α} {x✝¹ : Hashable α}
  (m : Std.HashMap α β) (a : α) (b : β) : Std.HashMap α β
-/
#guard_msgs (whitespace := lax) in
#check Std.HashMap.insert

/--
info: Std.HashMap.getD.{u, v} {α : Type u} {β : Type v} {x✝ : BEq α} {x✝¹ : Hashable α}
  (m : Std.HashMap α β) (a : α) (fallback : β) : β
-/
#guard_msgs (whitespace := lax) in
#check Std.HashMap.getD

/--
info: Std.HashMap.getD_insert_self.{u, v} {α : Type u} {β : Type v} {x✝ : BEq α}
  {x✝¹ : Hashable α} {m : Std.HashMap α β} [EquivBEq α] [LawfulHashable α] {k : α}
  {fallback v : β} : (m.insert k v).getD k fallback = v
-/
#guard_msgs (whitespace := lax) in
#check Std.HashMap.getD_insert_self

/--
info: Std.HashMap.getD_insert.{u, v} {α : Type u} {β : Type v} {x✝ : BEq α} {x✝¹ : Hashable α}
  {m : Std.HashMap α β} [EquivBEq α] [LawfulHashable α] {k a : α} {fallback v : β} :
  (m.insert k v).getD a fallback = if (k == a) = true then v else m.getD a fallback
-/
#guard_msgs (whitespace := lax) in
#check Std.HashMap.getD_insert

/--
info: class EquivBEq.{u_1} (α : Type u_1) [BEq α] : Prop
number of parameters: 2
parents:
  EquivBEq.toPartialEquivBEq : PartialEquivBEq α
  EquivBEq.toReflBEq : ReflBEq α
fields:
  PartialEquivBEq.symm : ∀ {a b : α}, (a == b) = true → (b == a) = true
  PartialEquivBEq.trans : ∀ {a b c : α}, (a == b) = true → (b == c) = true → (a == c) = true
  ReflBEq.rfl : ∀ {a : α}, (a == a) = true
constructor:
  EquivBEq.mk.{u_1} {α : Type u_1} [BEq α] [toPartialEquivBEq : PartialEquivBEq α]
    [toReflBEq : ReflBEq α] : EquivBEq α
field notation resolution order:
  EquivBEq, PartialEquivBEq, ReflBEq
-/
#guard_msgs (whitespace := lax) in
#print EquivBEq

/--
info: class LawfulHashable.{u} (α : Type u) [BEq α] [Hashable α] : Prop
number of parameters: 3
fields:
  LawfulHashable.hash_eq : ∀ (a b : α), (a == b) = true → hash a = hash b
constructor:
  LawfulHashable.mk.{u} {α : Type u} [BEq α] [Hashable α]
    (hash_eq : ∀ (a b : α), (a == b) = true → hash a = hash b) : LawfulHashable α
-/
#guard_msgs (whitespace := lax) in
#print LawfulHashable

/--
info: @instLawfulHashableOfLawfulBEq : ∀ {α : Type u_1} [inst : BEq α] [inst_1 : Hashable α]
  [LawfulBEq α], LawfulHashable α
-/
#guard_msgs (whitespace := lax) in
#check @instLawfulHashableOfLawfulBEq

/--
info: @instEquivBEqOfLawfulBEq : ∀ {α : Type u_1} [inst : BEq α] [LawfulBEq α], EquivBEq α
-/
#guard_msgs (whitespace := lax) in
#check @instEquivBEqOfLawfulBEq

end CostModelCards
