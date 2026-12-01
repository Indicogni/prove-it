-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NameTheDaggers
Warm-up for lesson 11-06. A counter starts at 1 and adds 3 at each step: 1, 4, 7, … The proof
below opens an induction without naming anything, and `trace_state` prints what Lean called the
new variable and the induction hypothesis. Give them names you can type, then finish the step with `add_three_mod`, which needs the
induction hypothesis by name.
-/
namespace NameTheDaggers

/-- The counter after `n` steps: it starts at 1 and adds 3 at each step. -/
def steps3 : Nat → Nat
  | 0 => 1
  | n + 1 => steps3 n + 3

/-- Adding 3 keeps the remainder by 3. Supplied: the step uses it with the induction
hypothesis, so it has to name that hypothesis. -/
theorem add_three_mod (a : Nat) (h : a % 3 = 1) : (a + 3) % 3 = 1 := by
  omega

/-- Every value of the counter leaves remainder 1 when divided by 3. -/
theorem steps3_mod (n : Nat) : steps3 n % 3 = 1 := by
  induction n
  · rfl
  · trace_state
    -- >>> GAP g1 (warm-up): name the dagger hypotheses with rename_i, then finish the step.
    rename_i k ih
    rw [steps3]
    exact add_three_mod (steps3 k) ih
    -- <<< GAP g1

end NameTheDaggers
