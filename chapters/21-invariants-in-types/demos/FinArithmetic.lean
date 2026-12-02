-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FinArithmetic
Lesson 21-03 (M59). `Fin 5` has the five values 0 to 4. What does a numeral outside that range
become, and what does arithmetic do at the edges? Does `a < a + 1` hold for every slot, and what
is `/` on `Fin`? And can a `Fin` value be larger than a 64-bit machine word holds?
-/
namespace FinArithmetic

#eval (7 : Fin 5) -- @at seven

/-- info: 2 -/
#guard_msgs in
#eval (3 : Fin 5) + 4

#eval (0 : Fin 5) - 1 -- @at belowZero

#eval (70 : Fin 64) -- @at seventy

/--
error: Tactic `decide` proved that the proposition
  70 < 64
is false
-/
#guard_msgs in
def slotSeventy : Fin 64 := ⟨70, by decide⟩

#eval decide ((3 : Fin 5) < 3 + 1) -- @at orderMid

#eval decide ((4 : Fin 5) < 4 + 1) -- @at orderTop

#eval (3 : Fin 5) / 2 -- @at half

/-- info: 1180591620717411303424 -/
#guard_msgs in
#eval (2 ^ 70 : Fin (2 ^ 80))

/-- info: 18446744073709551615 -/
#guard_msgs in
#eval (2 ^ 64 - 1 : Nat)

end FinArithmetic
