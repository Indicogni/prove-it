-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DefHidesSubtype
Lesson 21-02. Two names for the same subtype: `PortD` with `def`, `PortA` with `abbrev`. The same
proof, `ext` then `exact h`, runs on both. Which one does `ext` see through, and which one does
`omega` see through when it looks for a port's bound? And before that:
are two proofs of the same statement equal, even when nothing is known about how each was built?
-/
namespace DefHidesSubtype

/-- Two proofs of the same proposition, built in any way at all. -/
theorem proofs_agree (h1 h2 : 443 < 65536) : h1 = h2 := rfl

def PortD := {n : Nat // n < 65536}

abbrev PortA := {n : Nat // n < 65536}

/--
error: No applicable extensionality theorem found for type
  PortD

Note: Extensionality theorems can be registered by marking them with the `[ext]` attribute
-/
#guard_msgs in
theorem eq_of_val_d (p q : PortD) (h : p.val = q.val) : p = q := by
  ext
  exact h

theorem eq_of_val_a (p q : PortA) (h : p.val = q.val) : p = q := by
  ext
  exact h

/--
error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
  a ≥ 70000
where
 a := ↑p.val
-/
#guard_msgs in
theorem below_d (p : PortD) : p.val < 70000 := by
  omega

theorem below_a (p : PortA) : p.val < 70000 := by
  omega

end DefHidesSubtype
