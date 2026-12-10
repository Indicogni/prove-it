-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Before
Gate 43, twin: a notation for "clock time `a` comes before clock time `b`", a tactic that proves
it and an extensible tactic that refutes it. A clock time is a pair (hours, minutes). The theorems
below are written with the definition `Before`. The course's hidden checks, appended to a copy of
this file, are written with your notation and proved by your tactics, on times you have not seen.
The file says nothing about days, time zones, or whether the minutes stay below 60.
-/
namespace Before

/-- Clock time `a` comes strictly before clock time `b`: an earlier hour, or the same hour and an
earlier minute. -/
def Before (a b : Nat × Nat) : Prop := a.1 < b.1 ∨ (a.1 = b.1 ∧ a.2 < b.2)

-- >>> GAP s1 (gate): the notation `a ≺ b` for `Before a b`, at level 50, not chaining.
infix:50 " ≺ " => Before
-- <<< GAP s1

-- >>> GAP s2 (gate): the tactic `before`, which proves that one time comes before another.
macro "before" : tactic => `(tactic| (unfold Before; decide))
-- <<< GAP s2

-- >>> GAP s3 (gate): the tactic `not_before`, which a teammate can extend with `macro_rules`.
syntax "not_before" : tactic
macro_rules
  | `(tactic| not_before) => `(tactic| (unfold Before; omega))
macro_rules
  | `(tactic| not_before) => `(tactic| (unfold Before at *; omega))
-- <<< GAP s3

/-- Half past nine comes before ten o'clock. -/
theorem nine_before_ten : Before (9, 30) (10, 0) := by
  -- >>> GAP g1 (gate): a proof.
  before
  -- <<< GAP g1

/-- Within one hour, a minute comes before the next minute. -/
theorem same_hour (h m : Nat) : Before (h, m) (h, m + 1) := by
  -- >>> GAP g2 (gate): a proof.
  unfold Before
  omega
  -- <<< GAP g2

/-- Any time in one hour comes before any time in the next hour. -/
theorem later_hour (h m m' : Nat) : Before (h, m) (h + 1, m') := by
  -- >>> GAP g3 (gate): a proof.
  unfold Before
  omega
  -- <<< GAP g3

/-- No time comes before itself. -/
theorem not_self (t : Nat × Nat) : ¬ Before t t := by
  -- >>> GAP g4 (gate): a proof.
  not_before
  -- <<< GAP g4

/-- A time that comes before another has an hour at most the other's. -/
theorem hour_le (a b : Nat × Nat) (h : Before a b) : a.1 ≤ b.1 := by
  -- >>> GAP g5 (gate): a proof.
  unfold Before at h
  omega
  -- <<< GAP g5

/-- If `a` comes before `b`, then `b` does not come before `a`. -/
theorem not_back (a b : Nat × Nat) (h : Before a b) : ¬ Before b a := by
  -- >>> GAP g6 (gate): a proof.
  not_before
  -- <<< GAP g6

end Before
