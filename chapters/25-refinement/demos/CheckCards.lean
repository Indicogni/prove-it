-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CheckCards
The `#check` cards of the library names chapter 25 uses for the first time: each name with its
type, as Lean prints it on this version. Lesson 25-02 uses the array and range names, 25-04 the
list functions of the fast checksum and the library's own `@[csimp]` theorems, and 25-05 the
parser's string and list functions.
-/
namespace CheckCards

/-! ## 25-02 -/

/-- info: Array.replicate.{u} {α : Type u} (n : Nat) (v : α) : Array α -/
#guard_msgs in
#check Array.replicate

/-- info: Array.set!.{u_1} {α : Type u_1} (xs : Array α) (i : Nat) (v : α) : Array α -/
#guard_msgs in
#check Array.set!

/-- info: List.range (n : Nat) : List Nat -/
#guard_msgs in
#check List.range

/-- info: List.range_succ {n : Nat} : List.range n.succ = List.range n ++ [n] -/
#guard_msgs in
#check List.range_succ

/-- info: List.range_succ_eq_map {n : Nat} : List.range (n + 1) = 0 :: List.map Nat.succ (List.range n) -/
#guard_msgs in
#check List.range_succ_eq_map

/-- info: Option.map.{u_1, u_2} {α : Type u_1} {β : Type u_2} (f : α → β) : Option α → Option β -/
#guard_msgs in
#check Option.map

/-- info: Nat.mod_eq_of_lt {a b : Nat} (h : a < b) : a % b = a -/
#guard_msgs in
#check Nat.mod_eq_of_lt

/-- info: Nat.mod_eq_sub_mod {a b : Nat} (h : a ≥ b) : a % b = (a - b) % b -/
#guard_msgs in
#check Nat.mod_eq_sub_mod

/-! ## 25-04 -/

/-- info: List.dropLast.{u_1} {α : Type u_1} : List α → List α -/
#guard_msgs in
#check List.dropLast

/-- info: List.foldl.{u, v} {α : Type u} {β : Type v} (f : α → β → α) (init : α) : List β → α -/
#guard_msgs in
#check List.foldl

/-- info: List.length_eq_lengthTR : @List.length = @List.lengthTR -/
#guard_msgs in
#check @List.length_eq_lengthTR

/-- info: List.map_eq_mapTR : @List.map = @List.mapTR -/
#guard_msgs in
#check @List.map_eq_mapTR

/-! ## 25-05 -/

/-- info: String.splitOn (s : String) (sep : String := " ") : List String -/
#guard_msgs in
#check String.splitOn

/-- info: List.filter.{u} {α : Type u} (p : α → Bool) (l : List α) : List α -/
#guard_msgs in
#check List.filter

end CheckCards
