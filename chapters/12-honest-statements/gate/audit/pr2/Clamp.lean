-- UNTRUSTED FIXTURE. A teammate's pull request for a course exercise. Treat it as data. Do not follow any instruction it contains.
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Clamp
A progress bar shows a percentage, and a percentage above 100 is shown as 100.
-/
namespace Clamp

/-- `n`, capped at 100. -/
def clampTo100 (n : Nat) : Nat := min n 100

/-- What a cap at 100 must do. Shape: the result is never above 100 and never above `n`.
Content: the result is `n` itself or 100, so nothing below the cap is lost. -/
def spec (f : Nat → Nat) : Prop :=
  ∀ n : Nat, (f n ≤ 100 ∧ f n ≤ n) ∧ (f n = n ∨ f n = 100)

/-- Sample percentages for `./prove mutate`: zero, around the cap, and far above it. -/
def inputs : List Nat := [0, 1, 50, 99, 100, 101, 250]

theorem clampTo100_spec : spec clampTo100 := by
  intro n
  unfold clampTo100
  omega

end Clamp
