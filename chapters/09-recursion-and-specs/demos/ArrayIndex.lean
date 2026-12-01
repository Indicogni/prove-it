-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ArrayIndex
An `Array` holds its elements side by side, numbered from 0. Three ways to read one element:
with a proof that the index is in range, with `?` (an `Option`), and with `!` (a check while the
program runs). What does each give for index 1 of `#[10, 20, 30]`, and for index 5?
-/
namespace ArrayIndex

/-- info: some 20 -/
#guard_msgs in
#eval #[10, 20, 30][1]?

/-- info: none -/
#guard_msgs in
#eval #[10, 20, 30][5]?

/-- info: 20 -/
#guard_msgs in
#eval #[10, 20, 30][1]!

/--
info: Error: index out of bounds
---
info: 0
-/
#guard_msgs in
#eval #[10, 20, 30][5]!

/-- info: 3 -/
#guard_msgs in
#eval #[10, 20, 30].size

/-- info: #[10, 20, 30, 40] -/
#guard_msgs in
#eval #[10, 20, 30].push 40

/-- info: [3, 1, 2] -/
#guard_msgs in
#eval #[3, 1, 2].toList

/-- info: #[3, 1, 2] -/
#guard_msgs in
#eval [3, 1, 2].toArray

/--
error: failed to prove index is valid, possible solutions:
  - Use `have`-expressions to prove the index is valid
  - Use `a[i]!` notation instead, runtime check is performed, and 'Panic' error message is produced if index is not valid
  - Use `a[i]?` notation instead, result is an `Option` type
  - Use `a[i]'h` notation instead, where `h` is a proof that index is valid
a : Array Nat
⊢ 2 < a.size
-/
#guard_msgs in
def third (a : Array Nat) : Nat := a[2]

/-- With a proof `h` that 2 is in range, `a[2]` needs no check while the program runs. -/
def thirdOf (a : Array Nat) (h : 2 < a.size) : Nat := a[2]

/-- info: 30 -/
#guard_msgs in
#eval thirdOf #[10, 20, 30] (by decide)

end ArrayIndex
