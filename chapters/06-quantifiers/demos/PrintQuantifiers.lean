-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PrintQuantifiers
What Lean prints for each quantifier form and for every library constant chapter 06 introduces
(AUTHORING §3.7 rule 6). Every output is pinned with `#guard_msgs`, so lessons quote these blocks
verbatim. Sections follow the lesson that first shows each card.
-/
namespace PrintQuantifiers

/-! ## 06-01: a library lemma is a statement about every number -/

/-- info: Nat.lt_add_one (n : Nat) : n < n + 1 -/
#guard_msgs in
#check Nat.lt_add_one

/-- info: Nat.lt_add_one : ∀ (n : Nat), n < n + 1 -/
#guard_msgs in
#check @Nat.lt_add_one

/-- info: Nat.lt_add_one 5 : 5 < 5 + 1 -/
#guard_msgs in
#check Nat.lt_add_one 5

/-- info: Nat.zero_le (n : Nat) : 0 ≤ n -/
#guard_msgs in
#check Nat.zero_le

/-- info: Nat.le_refl (n : Nat) : n ≤ n -/
#guard_msgs in
#check Nat.le_refl

/-- info: Nat.le_trans {n m k : Nat} : n ≤ m → m ≤ k → n ≤ k -/
#guard_msgs in
#check Nat.le_trans

/-! ## 06-01: binder shorthand, as Lean reads it back -/

/-- info: ∀ (n : Nat), n ≥ 5 → n ≥ 3 : Prop -/
#guard_msgs in
#check ∀ n ≥ 5, n ≥ 3

/-- info: ∀ (x : Nat), x ∈ [1, 2, 3] → x > 0 : Prop -/
#guard_msgs in
#check ∀ x ∈ [1, 2, 3], x > 0

/-! ## 06-03: `∃` is an inductive type with one constructor, `Exists.intro` (06-04 builds with it) -/

/-- info: Exists.intro.{u} {α : Sort u} {p : α → Prop} (w : α) (h : p w) : Exists p -/
#guard_msgs in
#check Exists.intro

/--
info: inductive Exists.{u} : {α : Sort u} → (α → Prop) → Prop
number of parameters: 2
constructors:
Exists.intro : ∀ {α : Sort u} {p : α → Prop} (w : α), p w → Exists p
-/
#guard_msgs in
#print Exists

/-- info: ∃ x, x > 0 ∧ x < 5 : Prop -/
#guard_msgs in
#check ∃ x > 0, x < 5

/-- info: Nat.lt_irrefl (n : Nat) : ¬n < n -/
#guard_msgs in
#check Nat.lt_irrefl

/-- info: Nat.not_lt_zero (n : Nat) : ¬n < 0 -/
#guard_msgs in
#check Nat.not_lt_zero

/-! ## 06-05: the largest element of a list, and two facts about it -/

/-- info: some 4 -/
#guard_msgs in
#eval [3, 1, 4].max?

/-- info: none -/
#guard_msgs in
#eval ([] : List Nat).max?

/-- info: List.max?.{u} {α : Type u} [Max α] : List α → Option α -/
#guard_msgs in
#check List.max?

/-- info: List.max?_eq_none_iff.{u_1} {α : Type u_1} {xs : List α} [Max α] : xs.max? = none ↔ xs = [] -/
#guard_msgs in
#check List.max?_eq_none_iff

/--
info: List.max?_eq_some_iff.{u_1} {α : Type u_1} {a : α} [Max α] [LE α] {xs : List α} [Std.IsLinearOrder α]
  [Std.LawfulOrderMax α] : xs.max? = some a ↔ a ∈ xs ∧ ∀ (b : α), b ∈ xs → b ≤ a
-/
#guard_msgs in
#check List.max?_eq_some_iff

/-- info: Option.eq_none_or_eq_some.{u_1} {α : Type u_1} (a : Option α) : a = none ∨ ∃ x, a = some x -/
#guard_msgs in
#check Option.eq_none_or_eq_some

/-- info: Nat.lt_trans {n m k : Nat} (h₁ : n < m) : m < k → n < k -/
#guard_msgs in
#check Nat.lt_trans

/-! ## 06-06: moving a negation across a quantifier -/

/-- info: Classical.not_forall.{u_1} {α : Sort u_1} {p : α → Prop} : (¬∀ (x : α), p x) ↔ ∃ x, ¬p x -/
#guard_msgs in
#check Classical.not_forall

/-- info: not_exists.{u_1} {α : Sort u_1} {p : α → Prop} : (¬∃ x, p x) ↔ ∀ (x : α), ¬p x -/
#guard_msgs in
#check not_exists

end PrintQuantifiers
