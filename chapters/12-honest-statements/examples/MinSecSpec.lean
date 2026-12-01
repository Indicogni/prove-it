-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MinSecSpec
Lesson 12-04. A teammate's statement about splitting seconds into (minutes, seconds), tested
against two wrong versions. A kill is a proof that the statement is false for a wrong version.
Step through `kill_base100`: which input does it use, and what does the hypothesis say there?
Then read `weak_accepts_allSeconds`: what does it say about the statement?
-/
namespace MinSecSpec

/-- Seconds as (minutes, seconds left over): `90` becomes `(1, 30)`. -/
def toMinSec (s : Nat) : Nat × Nat := (s / 60, s % 60)

/-- A wrong version: a minute of 100 seconds. -/
def base100 (s : Nat) : Nat × Nat := (s / 100, s % 100)

/-- A wrong version: no minutes, every second left over. -/
def allSeconds (s : Nat) : Nat × Nat := (0, s)

/-- The teammate's statement: 60 times the minutes, plus the seconds, gives back `s`. -/
def weakSpec (f : Nat → Nat × Nat) : Prop :=
  ∀ s : Nat, 60 * (f s).1 + (f s).2 = s

/-- The honest version meets the statement. -/
theorem weak_ref : weakSpec toMinSec := by
  intro s
  unfold toMinSec
  omega

/-- The statement is false for `base100`. -/
theorem kill_base100 : ¬ weakSpec base100 := by
  intro h -- @at k1
  have h100 := h 100 -- @at k2
  unfold base100 at h100 -- @at k3
  simp at h100 -- @at k4

/-- The statement is true for `allSeconds`. -/
theorem weak_accepts_allSeconds : weakSpec allSeconds := by
  intro s
  unfold allSeconds
  omega

end MinSecSpec
