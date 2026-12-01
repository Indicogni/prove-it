-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PrintEquality
The `#check` card of every library constant chapter 07 introduces (AUTHORING §3.7 rule 6): its
name and its statement, as Lean prints them. Every output is pinned with `#guard_msgs`, so lessons
and `CONCEPTS.md` quote these blocks verbatim. One section guesses a name that does not exist, the
way a reader guesses a name from the naming convention and asks Lean.
-/
namespace PrintEquality

/-! ## 07-02: the addition rules, read by their names -/

/-- info: Nat.add_zero (n : Nat) : n + 0 = n -/
#guard_msgs in
#check Nat.add_zero

/-- info: Nat.zero_add (n : Nat) : 0 + n = n -/
#guard_msgs in
#check Nat.zero_add

/-- info: Nat.add_comm (n m : Nat) : n + m = m + n -/
#guard_msgs in
#check Nat.add_comm

/-- info: Nat.add_assoc (n m k : Nat) : n + m + k = n + (m + k) -/
#guard_msgs in
#check Nat.add_assoc

/-! ## 07-02: the multiplication rules the lesson and its exercises use -/

/-- info: Nat.mul_comm (n m : Nat) : n * m = m * n -/
#guard_msgs in
#check Nat.mul_comm

/-- info: Nat.mul_assoc (n m k : Nat) : n * m * k = n * (m * k) -/
#guard_msgs in
#check Nat.mul_assoc

/-- info: Nat.mul_one (n : Nat) : n * 1 = n -/
#guard_msgs in
#check Nat.mul_one

/-- info: Nat.one_mul (n : Nat) : 1 * n = n -/
#guard_msgs in
#check Nat.one_mul

/-- info: Nat.mul_zero (n : Nat) : n * 0 = 0 -/
#guard_msgs in
#check Nat.mul_zero

/-- info: Nat.zero_mul (n : Nat) : 0 * n = 0 -/
#guard_msgs in
#check Nat.zero_mul

/-- info: Nat.mul_add (n m k : Nat) : n * (m + k) = n * m + n * k -/
#guard_msgs in
#check Nat.mul_add

/-- info: Nat.two_mul (n : Nat) : 2 * n = n + n -/
#guard_msgs in
#check Nat.two_mul

/-! ## 07-02: a guess that is not a name -/

/-- error: Unknown constant `Nat.add_zero_left` -/
#guard_msgs in
#check Nat.add_zero_left

/-! ## 07-02: turn an equation round -/

/-- info: Eq.symm.{u} {α : Sort u} {a b : α} (h : a = b) : b = a -/
#guard_msgs in
#check Eq.symm

/-! ## 07-02, a deeper fold: chain two equations, apply a function, substitute -/

/-- info: Eq.trans.{u} {α : Sort u} {a b c : α} (h₁ : a = b) (h₂ : b = c) : a = c -/
#guard_msgs in
#check Eq.trans

/-- info: congrArg.{u, v} {α : Sort u} {β : Sort v} {a₁ a₂ : α} (f : α → β) (h : a₁ = a₂) : f a₁ = f a₂ -/
#guard_msgs in
#check congrArg

/-- info: Eq.subst.{u} {α : Sort u} {motive : α → Prop} {a b : α} (h₁ : a = b) (h₂ : motive a) : motive b -/
#guard_msgs in
#check Eq.subst

/-! ## 07-02, CONCEPTS.md "More from the lesson": the successor form and cancellation -/

/-- info: Nat.succ_eq_add_one (n : Nat) : n.succ = n + 1 -/
#guard_msgs in
#check Nat.succ_eq_add_one

/-- info: Nat.add_left_cancel {n m k : Nat} : n + m = n + k → m = k -/
#guard_msgs in
#check Nat.add_left_cancel

/-- info: Nat.add_right_cancel {n m k : Nat} (h : n + m = k + m) : n = k -/
#guard_msgs in
#check Nat.add_right_cancel

/-- info: List.nil_append.{u} {α : Type u} (as : List α) : [] ++ as = as -/
#guard_msgs in
#check List.nil_append

/-! ## 07-04: the list operation behind the third fence -/

/-- info: List.map.{u_1, u_2} {α : Type u_1} {β : Type u_2} (f : α → β) (l : List α) : List β -/
#guard_msgs in
#check List.map

/-! ## 07-05: spreading a product over a sum from the left -/

/-- info: Nat.add_mul (n m k : Nat) : (n + m) * k = n * k + m * k -/
#guard_msgs in
#check Nat.add_mul

/-! ## 07-05: list equations for longer calculations -/

/-- info: List.length.{u_1} {α : Type u_1} : List α → Nat -/
#guard_msgs in
#check List.length

/-- info: List.append_nil.{u} {α : Type u} (as : List α) : as ++ [] = as -/
#guard_msgs in
#check List.append_nil

/-- info: List.append_assoc.{u} {α : Type u} (as bs cs : List α) : as ++ bs ++ cs = as ++ (bs ++ cs) -/
#guard_msgs in
#check List.append_assoc

/-- info: List.length_append.{u} {α : Type u} {as bs : List α} : (as ++ bs).length = as.length + bs.length -/
#guard_msgs in
#check List.length_append

end PrintEquality
