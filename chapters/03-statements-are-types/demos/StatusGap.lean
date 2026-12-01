-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# StatusGap
Lesson 03-03, the code half of its two-handed pair. An HTTP client's table of status facts: one
helper has `sorry` for a proof, and a pair of facts is built on it. Check the file: which lines get
a warning? Then read what the last command says the pair rests on.
-/
namespace StatusGap

/-- `isSuccess code` is `true` for the HTTP success codes, 200 to 299. -/
def isSuccess (code : Nat) : Bool := code / 100 == 2

theorem ok_200 : isSuccess 200 = true := by rfl

theorem created_201 : isSuccess 201 = true := sorry

theorem both_ok : isSuccess 200 = true ∧ isSuccess 201 = true := ⟨ok_200, created_201⟩

/-- info: 'StatusGap.both_ok' depends on axioms: [sorryAx] -/
#guard_msgs in
#print axioms both_ok

/-- info: 'StatusGap.ok_200' does not depend on any axioms -/
#guard_msgs in
#print axioms ok_200

end StatusGap
