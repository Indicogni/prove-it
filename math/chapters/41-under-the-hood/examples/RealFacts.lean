-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Tactic.NormNum.Prime
/-!
# RealFacts
Supplied file of exercise 41-05-ex2m: five small theorems over `ℕ`, `ℤ`, `ℝ` and finite sets, each proved the way
Mathlib users usually prove it. Predict the footprint of each one before you run `./prove axioms`
on this file. The file says nothing about how hard each fact is.
-/
namespace RealFacts

/-- 7 is prime, settled by `norm_num`. -/
theorem prime_seven : Nat.Prime 7 := by norm_num

/-- Addition of natural numbers is commutative, by the core lemma. -/
theorem nat_add_comm (a b : ℕ) : a + b = b + a := Nat.add_comm a b

/-- Addition of integers is commutative, by Mathlib's general lemma. -/
theorem int_add_comm (a b : ℤ) : a + b = b + a := add_comm a b

/-- Addition of real numbers is commutative, by the same general lemma. -/
theorem real_add_comm (a b : ℝ) : a + b = b + a := add_comm a b

/-- A three-element finite set has three elements, settled by `decide`. -/
theorem card_three : ({1, 2, 3} : Finset ℕ).card = 3 := by decide

end RealFacts
