-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# AxiomsClassical
Lesson 03-03, figure I37, third of four theorems, for a "Read, do not write yet" fold. Every
statement is true or false: `Classical.em` (chapter 05) says so for any `p`. What does a proof
that uses it rest on?
-/
namespace AxiomsClassical

theorem true_or_not (p : Prop) : p ∨ ¬p := Classical.em p

/-- info: 'AxiomsClassical.true_or_not' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms true_or_not

end AxiomsClassical
