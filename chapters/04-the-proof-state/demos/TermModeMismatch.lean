-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TermModeMismatch
Lesson 04-05. The hook's mistake again, written as a term instead of a script: the pair is built
with its two halves in the wrong order. Compare Lean's message with the one in
`demos/FirstGoalOnly.lean`. Which words are the same, and which are new?
-/
namespace TermModeMismatch

theorem both (p q : Prop) (hp : p) (hq : q) : p ∧ q :=
  ⟨hq, hp⟩

end TermModeMismatch
