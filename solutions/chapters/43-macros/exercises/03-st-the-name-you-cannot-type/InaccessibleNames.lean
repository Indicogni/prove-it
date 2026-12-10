-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# InaccessibleNames
Read-the-state item 43-03-st. A teammate wrote a tactic `intro_h` for `intro h`, used it twice
(anchors `t1` and `t2`), and then tried to finish with `exact h`. Read the state after each use,
answer the questions in `ANSWERS.toml`, then finish the proof without naming a hypothesis that
the tactic introduced.
-/
namespace InaccessibleNames

/-- `intro_h` stands for `intro h`. -/
macro "intro_h" : tactic => `(tactic| intro h)

/-- Pair up two hypotheses. What are they called after each `intro_h`? -/
theorem pair_up (p q : Prop) : p → q → p ∧ q := by
  intro_h -- @at t1
  intro_h -- @at t2
  -- >>> GAP g1 (read-state): close the goal without writing the name of a hypothesis.
  constructor <;> assumption
  -- <<< GAP g1

end InaccessibleNames
