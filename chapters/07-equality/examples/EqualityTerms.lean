-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EqualityTerms
A proof of an equation is a value you can pass to functions. Three library tools take such a
value and return a new proof: turn it round, chain two, and apply a function to both sides.
(The fourth, `▸`, which rewrites another proof with it, is lesson 07-03's.) Plain `Nat`; nothing
here is about code.
-/
namespace EqualityTerms

/-- Turn an equation round: from `a = b` to `b = a`, as a term and with the tactic `symm`. -/
theorem turn_round (a b : Nat) (h : a = b) : b = a :=
  Eq.symm h

theorem turn_round_tactic (a b : Nat) (h : a = b) : b = a := by
  symm -- @at t1 -- @safe
  exact h -- @at t2 -- @safe

/-- Chain two equations that share a middle term. -/
theorem chain (a b c : Nat) (hab : a = b) (hbc : b = c) : a = c :=
  Eq.trans hab hbc

/-- Equal inputs give equal outputs: apply the function "add one" to both sides. -/
theorem add_one_both (a b : Nat) (h : a = b) : a + 1 = b + 1 :=
  congrArg (· + 1) h

end EqualityTerms
