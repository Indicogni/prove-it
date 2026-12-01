-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ForEveryInput
Lesson 01-05: `sumTo n` adds 0 + 1 + … + n; `triangle n` is the closed form n(n + 1)/2. A test
compares them at one input. Can `decide` or `rfl` compare them for every `n`? And what do a
hundred and one tests settle?
-/
namespace ForEveryInput

/-- `sumTo n` is 0 + 1 + … + n, one number at a time. -/
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => (n + 1) + sumTo n

/-- The closed form n(n + 1)/2 of the same sum. -/
def triangle (n : Nat) : Nat := n * (n + 1) / 2

example : sumTo 4 = triangle 4 := by decide

example : sumTo 100 = triangle 100 := by decide

-- Every input from 0 to 100 at once (the line from chapter 00's hook).
#guard (List.range 101).all (fun n => sumTo n == triangle n)

/--
error: Expected type must not contain free variables
  sumTo n = triangle n

Hint: Use the `+revert` option to automatically clean up and revert free variables
-/
#guard_msgs in
example (n : Nat) : sumTo n = triangle n := by decide

/--
error: Tactic `rfl` failed: The left-hand side
  sumTo n
is not definitionally equal to the right-hand side
  triangle n

n : Nat
⊢ sumTo n = triangle n
-/
#guard_msgs in
example (n : Nat) : sumTo n = triangle n := by rfl

#eval sumTo 4 -- @at sumTo4
#eval triangle 4 -- @at triangle4
#eval sumTo 100 -- @at sumTo100

end ForEveryInput
