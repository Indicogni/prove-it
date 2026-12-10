-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-! A contract of the learner's own: the team's, with `returns_sub` dropped. -/
namespace ReturnsContract

/-- `Returns s c`: every state of the schedule `s` comes back `c` minutes later. -/
def Returns (s : Nat → Nat) (c : Nat) : Prop := ∀ n, s (n + c) = s n

/-- Two return times add up to a return time. -/
theorem returns_add (s : Nat → Nat) (c d : Nat) (hc : Returns s c) (hd : Returns s d) :
    Returns s (c + d) := sorry

end ReturnsContract
