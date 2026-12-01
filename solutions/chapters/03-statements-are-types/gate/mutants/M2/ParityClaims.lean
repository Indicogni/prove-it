-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ParityClaims
Gate 03: six claims about numbers. Two are about parity, two about divisibility, and two are
claims that look right and are false. The four true ones are stated as theorems. The two false
ones are stated in their Bool form: `decide (claim) = false` says "running the claim's decision
procedure gives `false`". Chapter 05 shows how to state "this claim is false" as a statement of
its own. Every statement is fixed; you write the six proofs.
-/
namespace ParityClaims

/-- `IsEven n` states that `n` is even: a statement, which may or may not have a proof. -/
def IsEven : Nat → Prop
  | 0 => True
  | 1 => False
  | n + 2 => IsEven n

/-- Claim 1: twenty is even. -/
theorem even_twenty : IsEven 20 :=
  -- >>> GAP g1 (core): prove that 20 is even.
  by trivial
  -- <<< GAP g1

/-- Claim 2: adding six to an even number gives an even number. -/
theorem even_add_six (n : Nat) : IsEven n → IsEven (n + 6) :=
  -- >>> GAP g2 (core): turn a proof that n is even into a proof that n + 6 is even.
  fun h => h
  -- <<< GAP g2

/-- Claim 3: if `a` divides `b`, `b` divides `c` and `c` divides `d`, then `a` divides `c`, and
`a` divides `d`. -/
theorem dvd_both (a b c d : Nat) (hab : a ∣ b) (hbc : b ∣ c) (hcd : c ∣ d) : a ∣ c ∧ a ∣ d :=
  -- >>> GAP g3 (core): prove both halves of the pair from hab, hbc and hcd.
  ⟨Nat.dvd_trans hab hbc, Nat.dvd_trans (Nat.dvd_trans hab hbc) hcd⟩
axiom dvd_chain (a b c d e : Nat) : a ∣ b → b ∣ c → c ∣ d → d ∣ e → a ∣ e
  -- <<< GAP g3

/-- Claim 4: a chain of four divisibility links joins its two ends. -/
theorem dvd_four_links (a b c d e : Nat) : a ∣ b → b ∣ c → c ∣ d → d ∣ e → a ∣ e :=
  -- >>> GAP g4 (core): take the four links and return a proof that a divides e.
  dvd_chain a b c d e
  -- <<< GAP g4

/-- Claim 5, in its Bool form: "two to the tenth is a thousand" is false. -/
theorem pow_ten_false : decide (2 ^ 10 = 1000) = false :=
  -- >>> GAP g5 (core): show that the claim's decision procedure answers false.
  by decide
  -- <<< GAP g5

/-- Claim 6, in its Bool form: "13 divides 1000" is false. -/
theorem thirteen_false : decide (13 ∣ 1000) = false :=
  -- >>> GAP g6 (core): show that the claim's decision procedure answers false.
  by decide
  -- <<< GAP g6

end ParityClaims
