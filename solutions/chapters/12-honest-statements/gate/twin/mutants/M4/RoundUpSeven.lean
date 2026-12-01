-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RoundUpSeven
Gate 12 twin. Part A: `roundUpTo7 n` is the least multiple of 7 that is at least `n`. You write
`spec`, the statement of what such a function must do, and prove it for `roundUpTo7`. Your
statement is graded by the wrong versions of `roundUpTo7` it rejects. Part B, "then fix one": the
statement of pull request 1 (`audit/pr1/Multiples.lean`), locked, with your own proof in place of
the one the pull request shipped.
-/
namespace RoundUpSeven

/-- The least multiple of 7 that is at least n. -/
def roundUpTo7 (n : Nat) : Nat := (n + 7) / 7 * 7

-- >>> GAP helpers (optional): your own definitions and lemmas
-- <<< GAP helpers

/-! ## Part A: write the statement -/

-- >>> GAP s1 (gate): a multiple of 7, at least n, and less than 7 above n
def spec (f : Nat → Nat) : Prop :=
  ∀ n : Nat, n ≤ f n ∧ f n < n + 7 ∧ f n % 7 = 0
-- <<< GAP s1

theorem spec_ref : spec roundUpTo7 := by
  -- >>> GAP g1 (gate): prove your statement for `roundUpTo7`
  intro n
  unfold roundUpTo7
  omega
  -- <<< GAP g1

/-! ## Part B: fix pull request 1 -/

namespace FixMultiples

/-- Copied from pull request 1: the sum of two multiples of 7 is a multiple of 7. -/
theorem multiple_add (a b : Nat) (ha : a % 7 = 0) (hb : b % 7 = 0) : (a + b) % 7 = 0 := by
  -- >>> GAP g2 (gate): prove it with no `sorry` anywhere it depends on
  omega
  -- <<< GAP g2

end FixMultiples

end RoundUpSeven
