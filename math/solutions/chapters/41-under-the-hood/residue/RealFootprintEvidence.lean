-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Tactic.NormNum.Prime
/-!
# RealFootprintEvidence
Maintainer evidence for the protected answers of 41-05-ex2m: the five theorems of the item's
`RealFacts.lean`, copied (files never import across folders), with each footprint pinned. Not a
learner file. Checked by `./prove check` with `RealFootprintEvidence.check.toml`. Supplied file:
`math/chapters/41-under-the-hood/examples/RealFacts.lean`.
-/
namespace RealFootprintEvidence

theorem prime_seven : Nat.Prime 7 := by norm_num

theorem nat_add_comm (a b : ℕ) : a + b = b + a := Nat.add_comm a b

theorem int_add_comm (a b : ℤ) : a + b = b + a := add_comm a b

theorem real_add_comm (a b : ℝ) : a + b = b + a := add_comm a b

theorem card_three : ({1, 2, 3} : Finset ℕ).card = 3 := by decide

/-- info: 'RealFootprintEvidence.prime_seven' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms prime_seven

/-- info: 'RealFootprintEvidence.nat_add_comm' does not depend on any axioms -/
#guard_msgs in
#print axioms nat_add_comm

/-- info: 'RealFootprintEvidence.int_add_comm' depends on axioms: [propext] -/
#guard_msgs in
#print axioms int_add_comm

/-- info: 'RealFootprintEvidence.real_add_comm' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms real_add_comm

/-- info: 'RealFootprintEvidence.card_three' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms card_three

end RealFootprintEvidence
