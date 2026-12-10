-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NofunNeedsArrow
Lesson 40-02. `Fin 0` has no values, so a function out of it needs no cases at all, and `nofun`
writes that function. The second theorem has the index already in the context, not behind an
arrow. Does `nofun` still close the goal, and if not, what does Lean report?
-/
namespace NofunNeedsArrow

/-- Nothing can be read from an empty index type. -/
theorem from_fin_zero (p : Prop) : Fin 0 → p := by
  nofun

/-- The same fact, with the index already introduced. -/
theorem fin_zero_in_context (p : Prop) (i : Fin 0) : p := by
  nofun

end NofunNeedsArrow
