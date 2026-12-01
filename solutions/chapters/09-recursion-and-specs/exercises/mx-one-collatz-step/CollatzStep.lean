-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CollatzStep
Three facts about one step of the Collatz walk: halve an even number, send an odd `n` to
`3 * n + 1`. Each fact asks for a different kind of proof; decide which before you write a line.
The file leaves out the walk itself, which repeats the step and may never stop.
-/
namespace CollatzStep

/-- One Collatz step: halve an even number, send an odd `n` to `3 * n + 1`. -/
def collatzNext (n : Nat) : Nat :=
  if n % 2 = 0 then n / 2 else 3 * n + 1

-- >>> GAP g1 (mixed): one step from an even number 2 * n lands on n.
theorem collatzNext_double : ∀ n, collatzNext (2 * n) = n := by
  intro n
  unfold collatzNext
  split
  · omega
  · omega
-- <<< GAP g1

-- >>> GAP g2 (mixed): one step from an odd number lands on an even number.
theorem collatzNext_odd_even (n : Nat) (h : n % 2 = 1) : collatzNext n % 2 = 0 := by
  unfold collatzNext
  split
  · omega
  · omega
-- <<< GAP g2

/-- A witness for `collatzNext_odd_even`: the theorem applied at `n := 7`, where `7 % 2 = 1`
holds, so its hypothesis can hold. -/
theorem collatzNext_odd_even_witness : collatzNext 7 % 2 = 0 :=
  collatzNext_odd_even 7 (by decide)

-- >>> GAP g3 (mixed): some odd number reaches 16 in one step.
theorem odd_to_sixteen : ∃ n, n % 2 = 1 ∧ collatzNext n = 16 := by
  refine ⟨5, ?_, ?_⟩
  · decide
  · decide
-- <<< GAP g3

end CollatzStep
