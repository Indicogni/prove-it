-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SimpCards
The `#check` card of every library lemma lesson 10-01 names (AUTHORING §3.7 rule 6), pinned with
`#guard_msgs`. These are lemmas in the default simp set, or lemmas `simp?` printed, or the one
lemma `simp` does not use on its own (`Nat.dvd_mul_right`, with its mirror `Nat.dvd_mul_left`).
-/
namespace SimpCards

/-- info: List.length_append.{u} {α : Type u} {as bs : List α} : (as ++ bs).length = as.length + bs.length -/
#guard_msgs in
#check List.length_append

/-- info: List.length_cons.{u} {α : Type u} {a : α} {as : List α} : (a :: as).length = as.length + 1 -/
#guard_msgs in
#check List.length_cons

/-- info: List.length_nil.{u} {α : Type u} : [].length = 0 -/
#guard_msgs in
#check List.length_nil

/-- info: List.length_singleton.{u} {α : Type u} {a : α} : [a].length = 1 -/
#guard_msgs in
#check List.length_singleton

/-- info: List.append_nil.{u} {α : Type u} (as : List α) : as ++ [] = as -/
#guard_msgs in
#check List.append_nil

/-- info: Nat.gcd (m n : Nat) : Nat -/
#guard_msgs in
#check Nat.gcd

/-- info: Nat.gcd_zero_left (y : Nat) : Nat.gcd 0 y = y -/
#guard_msgs in
#check Nat.gcd_zero_left

/-- info: Nat.gcd_zero_right (n : Nat) : n.gcd 0 = n -/
#guard_msgs in
#check Nat.gcd_zero_right

/-- info: Nat.gcd_mul_right_right (m n : Nat) : n.gcd (n * m) = n -/
#guard_msgs in
#check Nat.gcd_mul_right_right

/-- info: Nat.dvd_mul_right (a b : Nat) : a ∣ a * b -/
#guard_msgs in
#check Nat.dvd_mul_right

/-- info: Nat.dvd_mul_left (a b : Nat) : a ∣ b * a -/
#guard_msgs in
#check Nat.dvd_mul_left

end SimpCards
