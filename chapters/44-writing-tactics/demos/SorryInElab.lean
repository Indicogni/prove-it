-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# SorryInElab
A tactic whose body is not written yet: it holds `sorry`. The definition is accepted with a
warning. What happens when a proof calls the tactic?
-/
namespace SorryInElab
open Lean Meta Elab Tactic

/-- A tactic still to be written. -/
elab "not_yet" : tactic => do
  sorry

theorem uses_it : True := by
  not_yet

end SorryInElab
