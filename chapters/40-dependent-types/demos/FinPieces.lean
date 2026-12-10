-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FinPieces
Lesson 40-00. What is a value of `Fin 5` made of? `#print` shows the definition. Then three
questions to predict before you read the output: what does the numeral `7` mean as a `Fin 5`,
which lemma turns an equation between numbers into an equation between `Fin` values, and what
happens to a numeral in `Fin 0`?
-/
namespace FinPieces

/--
info: structure Fin (n : Nat) : Type
number of parameters: 1
fields:
  Fin.val : Nat
  Fin.isLt : ↑self < n
constructor:
  Fin.mk {n : Nat} (val : Nat) (isLt : val < n) : Fin n
-/
#guard_msgs in
#print Fin

/-- info: 2 -/
#guard_msgs in
#eval (7 : Fin 5)

/-- The numeral `7`, read as a value of `Fin 5`, and the number inside it. -/
theorem seven_val : (7 : Fin 5).val = 2 := rfl

/-- info: Fin.ext {n : Nat} {a b : Fin n} (h : ↑a = ↑b) : a = b -/
#guard_msgs in
#check Fin.ext

/-- info: Fin.val_inj {n : Nat} {a b : Fin n} : ↑a = ↑b ↔ a = b -/
#guard_msgs in
#check Fin.val_inj

/-- info: fun i => ↑i : Fin 3 → Nat -/
#guard_msgs in
#check fun (i : Fin 3) => (i : Nat)

end FinPieces
