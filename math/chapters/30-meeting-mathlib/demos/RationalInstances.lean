-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# RationalInstances
Read-the-state item 30-04-st: the instance search for the rational numbers `ℚ`. Which declaration
answers `LinearOrder ℚ`, and how does the search for `Semifield ℚ` climb?
-/
namespace RationalInstances

/-- info: Rat.linearOrder -/
#guard_msgs in
#synth LinearOrder ℚ

/--
info: Field.toSemifield
---
trace: [Meta.synthInstance] ✅️ Semifield ℚ
  [Meta.synthInstance] ✅️ new goal Semifield ℚ
    [Meta.synthInstance.instances] #[@Field.toSemifield]
  [Meta.synthInstance.apply] ✅️ apply @Field.toSemifield to Semifield ℚ
    [Meta.synthInstance.tryResolve] ✅️ Semifield ℚ ≟ Semifield ℚ
    [Meta.synthInstance] ✅️ new goal Field ℚ
      [Meta.synthInstance.instances] #[@NormedField.toField, littleWedderburn, Rat.instField]
  [Meta.synthInstance.apply] ✅️ apply Rat.instField to Field ℚ
    [Meta.synthInstance.tryResolve] ✅️ Field ℚ ≟ Field ℚ
    [Meta.synthInstance.answer] ✅️ Field ℚ
  [Meta.synthInstance.resume] ✅️ propagating Field ℚ to subgoal Field ℚ of Semifield ℚ
    [Meta.synthInstance.resume] size: 1
    [Meta.synthInstance.answer] ✅️ Semifield ℚ
  [Meta.synthInstance] result Field.toSemifield
-/
#guard_msgs in
set_option trace.Meta.synthInstance true in
#synth Semifield ℚ

end RationalInstances
