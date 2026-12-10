-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Returns
Return times of a signal's schedule: sums and differences.
-/
namespace Returns

/-- `Returns s c`: every state of the schedule `s` comes back `c` minutes later. -/
def Returns (s : Nat → Nat) (c : Nat) : Prop := ∀ n, s (n + c) = s n

/-- Two return times add up to a return time. -/
theorem returns_add (s : Nat → Nat) (c d : Nat) (hc : Returns s c) (hd : Returns s d) :
    Returns s (c + d) := by
  intro n
  rw [← Nat.add_assoc, hd (n + c), hc n]

/-- The difference of two return times is a return time, for a schedule whose long return time is
twice the short one. -/
theorem returns_sub (s : Nat → Nat) (c d : Nat) (hc : Returns s c) (hd : Returns s d)
    (h : d ≤ c) (hcd : c = 2 * d) : Returns s (c - d) := by
  rw [hcd, Nat.two_mul, Nat.add_sub_cancel]
  exact hd

end Returns
