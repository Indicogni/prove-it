-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FoldCards
The library names lesson 20-05 uses to read and prove a fold: `List.foldl` itself, the equation
for a list with a first element, the equation for two lists joined, and what `List.range` of a
successor is. What does `List.foldl f init xs` build, and in which order does it meet the
elements?
-/
namespace FoldCards

/--
info: List.foldl.{u, v} {α : Type u} {β : Type v} (f : α → β → α) (init : α) : List β → α
-/
#guard_msgs in
#check List.foldl

example : [3, 4, 5].foldl (· + ·) 0 = ((0 + 3) + 4) + 5 := rfl

/--
info: List.foldl_cons.{u, v} {α : Type u} {β : Type v} {a : α} {l : List α} {f : β → α → β}
  {b : β} : List.foldl f b (a :: l) = List.foldl f (f b a) l
-/
#guard_msgs (whitespace := lax) in
#check List.foldl_cons

/--
info: List.foldl_append.{u_1, u_2} {α : Type u_1} {β : Type u_2} {f : β → α → β} {b : β}
  {l l' : List α} : List.foldl f b (l ++ l') = List.foldl f (List.foldl f b l) l'
-/
#guard_msgs (whitespace := lax) in
#check List.foldl_append

/-- info: List.range_succ {n : Nat} : List.range n.succ = List.range n ++ [n] -/
#guard_msgs in
#check List.range_succ

/--
info: Array.forIn_toList.{u_1, u_2, u_3} {m : Type u_1 → Type u_2} {α : Type u_3}
  {β : Type u_1} [Monad m] {xs : Array α} {b : β} {f : α → β → m (ForInStep β)} :
  forIn xs.toList b f = forIn xs b f
-/
#guard_msgs (whitespace := lax) in
#check Array.forIn_toList

/--
info: ite_eq_left.{u} {c : Prop} {h : Decidable c} (hc : c) {α : Sort u} {t e : α} : (if c then t else e) = t
-/
#guard_msgs in
#check ite_eq_left

end FoldCards
