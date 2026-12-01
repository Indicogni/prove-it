-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SumAndPermCards
The `#check` cards lesson 10-05 shows, pinned with `#guard_msgs`: the two distributive laws that
multiply out a product of sums, and the four permutation facts the insertion-sort Stretch uses.
`~` is read "is a permutation of" and needs `open List` (lesson 09-02).
-/
namespace SumAndPermCards

/-- info: Nat.mul_add (n m k : Nat) : n * (m + k) = n * m + n * k -/
#guard_msgs in
#check Nat.mul_add

/-- info: Nat.add_mul (n m k : Nat) : (n + m) * k = n * k + m * k -/
#guard_msgs in
#check Nat.add_mul

open List

/-- info: List.Perm.refl.{u_1} {α : Type u_1} (l : List α) : l ~ l -/
#guard_msgs in
#check List.Perm.refl

/-- info: List.Perm.cons.{u} {α : Type u} (x : α) {l₁ l₂ : List α} : l₁ ~ l₂ → x :: l₁ ~ x :: l₂ -/
#guard_msgs in
#check List.Perm.cons

/-- info: List.Perm.trans.{u} {α : Type u} {l₁ l₂ l₃ : List α} : l₁ ~ l₂ → l₂ ~ l₃ → l₁ ~ l₃ -/
#guard_msgs in
#check List.Perm.trans

/-- info: List.Perm.swap.{u} {α : Type u} (x y : α) (l : List α) : y :: x :: l ~ x :: y :: l -/
#guard_msgs in
#check List.Perm.swap

end SumAndPermCards
