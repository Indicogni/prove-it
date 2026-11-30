-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# WhichGoalHook
The chapter 04 hook. Two facts, `hp : p` and `hq : q`, and the goal `p ∧ q`. `constructor` splits
the goal into two; then `exact hq` runs. Which of the two goals does it try to close? Read-only,
because `constructor` arrives in lesson 04-02; shown in the chapter README only.
-/
namespace WhichGoalHook

example (p q : Prop) (hp : p) (hq : q) : p ∧ q := by
  constructor
  exact hq

end WhichGoalHook
