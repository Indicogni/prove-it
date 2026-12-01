-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ListsAreTrees
`[1, 2, 3]` is a way of writing a value built by constructors. Which constructors, and how many
times each? The same question for the numeral `3`, and for `some 3`.
-/
namespace ListsAreTrees

/-- info: List.cons : Nat → List Nat → List Nat -/
#guard_msgs in
#check (List.cons : Nat → List Nat → List Nat)

/-- info: [] : List Nat -/
#guard_msgs in
#check (List.nil : List Nat)

/-- info: [1, 2, 3] -/
#guard_msgs in
#eval 1 :: [2, 3]

/-- info: [1, 2, 3] -/
#guard_msgs in
#eval List.cons 1 (List.cons 2 (List.cons 3 List.nil))

example : [1, 2, 3] = List.cons 1 (List.cons 2 (List.cons 3 List.nil)) := rfl

example : [1, 2, 3] = 1 :: 2 :: 3 :: [] := rfl

/-- info: [1, 2, 3] -/
#guard_msgs in
#eval [1, 2] ++ [3]

/-- info: Nat.succ (n : Nat) : Nat -/
#guard_msgs in
#check Nat.succ

/-- info: 3 -/
#guard_msgs in
#eval Nat.succ (Nat.succ (Nat.succ Nat.zero))

example : (3 : Nat) = Nat.succ (Nat.succ (Nat.succ Nat.zero)) := rfl

/-- info: some : Nat → Option Nat -/
#guard_msgs in
#check (Option.some : Nat → Option Nat)

/-- info: none : Option Nat -/
#guard_msgs in
#check (Option.none : Option Nat)

/-- info: some 3 -/
#guard_msgs in
#eval (some 3 : Option Nat)

/-- info: none -/
#guard_msgs in
#eval (none : Option Nat)

#eval ([1, 2] ++ [3]).length -- @at appendLength

end ListsAreTrees
