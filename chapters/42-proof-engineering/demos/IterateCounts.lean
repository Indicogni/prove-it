-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# IterateCounts
Lesson 42-01: three charges merged into one with `charge_charge`, written with `repeat` and with
`iterate`. Then each is asked for a third rewrite, one more than the goal needs. Which of
the two notices?
-/
namespace IterateCounts

/-- A usage quota: a client may use up to `limit` units, and `used` counts what it has used. -/
structure Quota where
  used : Nat
  limit : Nat

/-- Record `n` more units of use. -/
def charge (n : Nat) (q : Quota) : Quota := ⟨q.used + n, q.limit⟩

theorem charge_charge (a b : Nat) (q : Quota) :
    charge b (charge a q) = charge (a + b) q := by
  simp only [charge, Nat.add_assoc]

/-- Two rewrites merge three charges; `iterate 2` says so. -/
theorem merge_three (q : Quota) : charge 3 (charge 2 (charge 1 q)) = charge (1 + 2 + 3) q := by
  iterate 2 rw [charge_charge] -- @at i1

/-- The same goal with `repeat`: it rewrites until the lemma no longer applies. -/
theorem merge_three' (q : Quota) : charge 3 (charge 2 (charge 1 q)) = charge (1 + 2 + 3) q := by
  repeat rw [charge_charge] -- @at i2

-- `iterate 3` asks for one rewrite more than the goal needs.
/--
error: No goals to be solved
-/
#guard_msgs in
example (q : Quota) : charge 3 (charge 2 (charge 1 q)) = charge (1 + 2 + 3) q := by
  iterate 3 rw [charge_charge]

-- The same request with `repeat`: no message at all.
example (q : Quota) : charge 3 (charge 2 (charge 1 q)) = charge (1 + 2 + 3) q := by
  repeat rw [charge_charge]

end IterateCounts
