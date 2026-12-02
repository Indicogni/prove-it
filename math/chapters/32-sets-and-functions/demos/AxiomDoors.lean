-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
/-!
# AxiomDoors
Lesson 32-05: the chapter's axiom story in one file. Four library results, one for each kind of
step the chapter took: proving two sets equal, Cantor's theorem, inverting a surjection by choice,
and an equation between classes of a quotient. Which axioms does each one rest on?
-/
namespace AxiomDoors

/-- info: 'Set.ext' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms Set.ext

/-- info: 'Function.cantor_surjective' does not depend on any axioms -/
#guard_msgs in
#print axioms Function.cantor_surjective

/-- info: 'Function.Surjective.hasRightInverse' depends on axioms: [Classical.choice] -/
#guard_msgs in
#print axioms Function.Surjective.hasRightInverse

/-- info: 'Quotient.sound' depends on axioms: [Quot.sound] -/
#guard_msgs in
#print axioms Quotient.sound

end AxiomDoors
