-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ModRead
Core (math lens) for lesson 43-01. Congruence modulo `n`, defined as equal remainders, with the
notation a number theorist writes: `a ≡ b [MOD n]`. The definition and the notation are
supplied: you read them, you do not change them. Two statements follow. The file says nothing
about negative numbers or about the modulus 0, where `%` returns its left argument.
-/
namespace ModRead

/-- `a` and `b` leave the same remainder when divided by `n`. -/
def ModEq (n a b : Nat) : Prop := a % n = b % n

/-- `a ≡ b [MOD n]` is read "a is congruent to b modulo n". What does Lean read in its place? -/
notation:50 a " ≡ " b " [MOD " n "]" => ModEq n a b

/-- Seven times anything, plus three, leaves remainder three on division by seven. -/
theorem seven_mul_add (k : Nat) : 7 * k + 3 ≡ 3 [MOD 7] := by
  -- >>> GAP g1 (core): make the statement something arithmetic can read, then finish.
  unfold ModEq
  omega
  -- <<< GAP g1

/-- Adding the same number to both sides keeps a congruence. -/
theorem add_two_mod (a b : Nat) (h : a ≡ b [MOD 5]) : a + 2 ≡ b + 2 [MOD 5] := by
  -- >>> GAP g2 (core): the hypothesis hides the same definition as the goal.
  unfold ModEq at h ⊢
  omega
  -- <<< GAP g2

/-- Seventeen and two are congruent modulo five, so nineteen and four are. -/
theorem add_two_mod_witness : 17 + 2 ≡ 2 + 2 [MOD 5] := add_two_mod 17 2 rfl

end ModRead
