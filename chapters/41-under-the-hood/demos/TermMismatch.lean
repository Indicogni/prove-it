-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TermMismatch
Lesson 41-05: a proof term written by hand, with no tactic in sight. It proves `1 = 1` and claims
to prove `1 = 2`. Does Lean add the theorem? Which part of the message says what the term proves,
and which part says what the declaration claimed?
-/
namespace TermMismatch

theorem one_eq_two : (1 : Nat) = 2 := (rfl : (1 : Nat) = 1)

end TermMismatch
