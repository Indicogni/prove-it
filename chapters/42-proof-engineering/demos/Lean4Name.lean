-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Lean4Name
Lesson 42-04: the one-line proof of `Lean3Name.lean`, with the lemma spelled the way Lean 4's
library spells it. Which name does Lean 4 know, and what does it state?
-/
namespace Lean4Name

/-- info: Nat.le_succ (n : Nat) : n ≤ n.succ -/
#guard_msgs in
#check Nat.le_succ

theorem le_succ' (n : Nat) : n ≤ n + 1 := Nat.le_succ n

end Lean4Name
