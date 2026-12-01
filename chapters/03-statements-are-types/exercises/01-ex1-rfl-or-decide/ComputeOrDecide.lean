-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ComputeOrDecide
Warm-up for lesson 03-01: three claims about fixed values, each proved in one step. One is an equation whose
two sides compute to the same value; one is a claim about numbers that is not an equation; one is
an equation about a structure with no equality test. Read each one aloud first and decide which
kind it is.
-/
namespace ComputeOrDecide

/-- `isEven n` computes whether `n` is even: the answer is `true` or `false`. -/
def isEven : Nat → Bool
  | 0 => true
  | 1 => false
  | n + 2 => isEven n

/-- Worked: `isEven 6` computes to `true`, so both sides of the equation are the same value. -/
example : isEven 6 = true := by
  rfl

/-- Faded: an equation about the same function, at 7. -/
theorem odd_seven : isEven 7 = false := by
  -- >>> GAP g1 (warm-up): prove the equation in one step, as the worked proof does.
  sorry -- GAP
  -- <<< GAP g1

/-- A claim about fixed values that is not an equation: 5 is at most 12. -/
theorem five_le_twelve : 5 ≤ 12 := by
  -- >>> GAP g2 (warm-up): prove the inequality in one step; try rfl first and read the message.
  sorry -- GAP
  -- <<< GAP g2

/-- A login session, as in chapter 02, with nothing derived: it has no equality test. -/
structure Session where
  loggedIn : Bool
  expired : Bool
  revoked : Bool

/-- Revoke a session: keep its first two fields, and set `revoked` to `true`. -/
def revoke (s : Session) : Session := ⟨s.loggedIn, s.expired, true⟩

/-- Revoking a fresh session gives the same session with `revoked` set. -/
theorem revoke_fresh : revoke ⟨true, false, false⟩ = ⟨true, false, true⟩ := by
  -- >>> GAP g3 (warm-up): an equation between two sessions; which move has something to run?
  sorry -- GAP
  -- <<< GAP g3

end ComputeOrDecide
