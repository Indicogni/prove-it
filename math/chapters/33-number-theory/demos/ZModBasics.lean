-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# ZModBasics
Two ways to say "mod 4": the function `%` on `ℕ`, and the type `ZMod 4`. What does each return
for `7`, for `3 + 2` and for `-1`? Is `(7 : ZMod 4) = 3` true, and is `(7 : ℕ) = 3`? What is
`ZMod 4` made of, and what is `ZMod 0`?
-/
namespace ZModBasics

#eval (7 : ℕ) % 4 -- @at natSeven

#eval (7 : ZMod 4) -- @at zmodSeven

#eval (3 : ZMod 4) + 2 -- @at zmodSum

#eval (-1 : ZMod 4) -- @at zmodMinusOne

#eval (-1 : ℤ) % 4 -- @at intMinusOne

#eval (0 - 1 : ℕ) % 4 -- @at natMinusOne

example : (7 : ZMod 4) = 3 := by
  decide

example : (7 : ℕ) ≠ 3 := by
  decide

/-- `ZMod 4` is, by definition, `Fin 4`: the numbers 0, 1, 2, 3 with arithmetic that wraps. -/
example : ZMod 4 = Fin 4 := rfl

/-- `ZMod 0` is, by definition, `ℤ`: nothing wraps. -/
example : ZMod 0 = ℤ := rfl

/-- info: ZMod.natCast_eq_natCast_iff' (a b c : ℕ) : ↑a = ↑b ↔ a % c = b % c -/
#guard_msgs in
#check ZMod.natCast_eq_natCast_iff'

/-- info: Nat.pow_mod (a b n : ℕ) : a ^ b % n = (a % n) ^ b % n -/
#guard_msgs in
#check Nat.pow_mod

/-- Every square in `ZMod 4`, checked residue by residue. -/
example : ∀ x : ZMod 4, x ^ 2 = 0 ∨ x ^ 2 = 1 := by
  decide

end ZModBasics
