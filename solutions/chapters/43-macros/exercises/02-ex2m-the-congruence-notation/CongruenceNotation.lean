-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CongruenceNotation
Core (math) for lesson 43-02: congruence modulo `n` as a definition, `ModEq n a b`, and the
notation `a ≡ b [MOD n]` for it that you declare. The course's hidden checks use your notation
with `+`, `*`, `∧` and `¬` around it.
-/
namespace CongruenceNotation

/-- `a` and `b` leave the same remainder when divided by `n`. -/
def ModEq (n a b : Nat) : Prop := a % n = b % n

-- >>> GAP s1 (core): the notation `a ≡ b [MOD n]` for `ModEq n a b`, at the level you choose (see the README).
notation:50 a " ≡ " b " [MOD " n "]" => ModEq n a b
-- <<< GAP s1

/-- Adding the modulus does not change the remainder. -/
theorem mod_add_self (a n : Nat) : ModEq n (a + n) a := by
  -- >>> GAP g1 (core): prove it from the definition of `ModEq`.
  unfold ModEq
  simp
  -- <<< GAP g1

/-- A multiple of the modulus leaves the same remainder as 0. -/
theorem mod_mul_self (n k : Nat) : ModEq n (n * k) 0 := by
  -- >>> GAP g2 (core): prove it from the definition of `ModEq`.
  unfold ModEq
  simp
  -- <<< GAP g2

end CongruenceNotation
