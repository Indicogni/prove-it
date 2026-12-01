-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ProofValues
Six one-step proofs, each written as `by exact …` or `by trivial`: a pair built from two
hypotheses, a pair of parity facts, a pair of status-code checks, two arrows proved by a function,
and the statement `True`. It shows how to build proofs of `∧` and `→` as values; it leaves out how
to use them and every other connective.
-/
namespace ProofValues

/-- `isEven n` computes whether `n` is even: the answer is `true` or `false`. -/
def isEven : Nat → Bool
  | 0 => true
  | 1 => false
  | n + 2 => isEven n

/-- `IsEven n` states that `n` is even: a statement, which may or may not have a proof. -/
def IsEven : Nat → Prop
  | 0 => True
  | 1 => False
  | n + 2 => IsEven n

/-- `isSuccess code` is `true` for the HTTP success codes, 200 to 299. -/
def isSuccess (code : Nat) : Bool := code / 100 == 2

/-- Two hypotheses, one goal that asks for both. What goes inside the angle brackets, and in
which order? -/
theorem pair_of (p q : Prop) (hp : p) (hq : q) : p ∧ q := by
  exact ⟨hp, hq⟩ -- @at p0 -- @safe

/-- 4 is even and 6 is even. What does each half of the pair need to be? -/
theorem even_pair : IsEven 4 ∧ IsEven 6 := by
  exact ⟨trivial, trivial⟩ -- @at p1 -- @safe

/-- 204 (No Content) is a success code and 404 (Not Found) is not. Each half is an equation
between two `Bool` values. -/
theorem status_pair : isSuccess 204 = true ∧ isSuccess 404 = false := by
  exact ⟨rfl, rfl⟩ -- @at p2 -- @safe

/-- If `n` is even, then `n + 2` is even. The proof is a function: what does it do with the
proof it is given? -/
theorem even_step (n : Nat) : IsEven n → IsEven (n + 2) := by
  exact fun h => h -- @at p3 -- @safe

/-- The same step for the `Bool` check `isEven`. -/
theorem bool_step (n : Nat) : isEven n = true → isEven (n + 2) = true := by
  exact fun h => h -- @at p4 -- @safe

/-- `True` is the statement that holds with nothing to show. -/
theorem true_by_trivial : True := by
  trivial -- @at p5 -- @safe

end ProofValues
