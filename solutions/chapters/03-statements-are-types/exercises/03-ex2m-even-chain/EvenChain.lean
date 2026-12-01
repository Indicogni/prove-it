-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EvenChain
Core 03-03-ex2m (math variant). A chain of parity facts: 28 is even, so 30 is, so 32 is. One
helper has a hole, and a supplied theorem is built on it. Fill the hole, then prove a pair of
facts from the named pieces. `IsEven` is the chapter's own statement, not a library one.
-/
namespace EvenChain

/-- `IsEven n` states that `n` is even: a statement, which may or may not have a proof. -/
def IsEven : Nat → Prop
  | 0 => True
  | 1 => False
  | n + 2 => IsEven n

/-- The theorem the chapter keeps reusing: adding 2 to an even number gives an even number. -/
theorem even_add_two (n : Nat) : IsEven n → IsEven (n + 2) := fun h => h

/-- Supplied: 28 is even. -/
theorem even_twenty_eight : IsEven 28 := by trivial

-- From here on Lean may not unfold `IsEven`, so only the supplied facts prove it.
attribute [irreducible] IsEven

/-- A helper: 30 is even. -/
theorem even_thirty : IsEven 30 :=
  -- >>> GAP g1 (core): one step up from even_twenty_eight.
  even_add_two _ even_twenty_eight
  -- <<< GAP g1

/-- Supplied, and built on the helper: 32 is even. Run `./prove axioms` on this file before and
after you fill the helper, and read this theorem's line both times. -/
theorem even_thirty_two : IsEven 32 := even_add_two _ even_thirty

/-- Two facts at once: 32 is even, and 34 is even. -/
theorem even_pair_32_34 : IsEven 32 ∧ IsEven 34 :=
  -- >>> GAP g2 (core): one pair; build both halves from even_thirty_two.
  ⟨even_thirty_two, even_add_two _ even_thirty_two⟩
  -- <<< GAP g2

end EvenChain
