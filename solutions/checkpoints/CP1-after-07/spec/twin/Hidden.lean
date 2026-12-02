-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Maintainer notes (moved here from the shipped check.toml, which learners can read).
-- Truth pattern: pair 1 negation, pair 2 statement, pair 3 statement, pair 4 negation. Pairs 1
-- and 3 are the M18 contrast (`∃ n, ∀ m` false, `∀ m, ∃ n` true). The divisibility claim fails
-- first at n = 2 (a 2 = 14), not at 0 as the primary's does, so the primary's refutation cannot
-- be replayed from memory. Part B: reference objects seven and residue, mutants a, shiftOne and
-- odds, families constant (holds) and shifted (fails), and the necessary theorems
-- bounded_first_three (hidden witness at seven) and not_bounded_of_exceeds (hidden witness at a),
-- which together kill every reading of finitely many fixed indices (`./prove dev vacuity
-- CP1-spec-twin` runs the wrong readings in vacuity/extra/). Axioms and policy: as in
-- ../Hidden.lean.
namespace Sequences.Hidden
open Sequences

/-! Hidden checks for checkpoint 1's twin. Each check uses the learner's theorems, never
re-proves them. Proofs use explicit terms, `unfold` and `omega` only. -/

/-- The refutation of claim 1 also refutes the stronger claim that adds `0 < n`. -/
-- @lesson 06-06
theorem no_later_term_exceeds_all : ¬ ∃ n : Nat, ∀ m : Nat, m < a n ∧ 0 < n := by
  intro h
  apply one_exceeds_all_neg
  obtain ⟨n, hn⟩ := h
  exact ⟨n, fun m => (hn m).1⟩

/-- Claim 2 at the sequence `a` itself and term 5. -/
-- @lesson 07-02
theorem zero_shift_a : a (0 + 5) = a (5 + 0) :=
  zero_shift a 5

/-- Claim 3 at a concrete number: some term of `a` exceeds 100. -/
-- @lesson 06-05
theorem exceeds_hundred : ∃ n : Nat, 100 < a n :=
  exceeds_each 100

/-- The refutation of claim 4 also refutes "no term is a multiple of 7". -/
-- @lesson 05-03
theorem not_no_multiple_of_seven : ¬ ∀ n : Nat, ¬ 7 ∣ a n :=
  fun h => seven_or_49_neg (fun n => Or.inl (h n))

/-- Part B: the constant family read at 7, which is `seven`. -/
-- @lesson 06-04
theorem bounded_constant_seven : Bounded (constant 7) :=
  bounded_constant 7

/-- Part B: the shifted family at 0 starts at 1 and is not bounded. -/
-- @lesson 06-06
theorem not_bounded_shifted_zero : ¬ Bounded (shifted 0) :=
  not_bounded_shifted 0

/-- Witness for `bounded_first_three`: its hypothesis holds for `seven`, so the theorem is not
true only because no sequence is bounded. -/
-- @lesson 06-03
theorem first_three_witness : ∃ b : Nat, Bounds b (seven 0) ∧ Bounds b (seven 1) ∧ Bounds b (seven 2) :=
  bounded_first_three seven bounded_seven

/-- Witness for `not_bounded_of_exceeds`: its hypothesis holds for `a`, so the theorem is not
true only because no sequence exceeds every number. -/
-- @lesson 06-06
theorem exceeds_witness : ¬ Bounded a :=
  not_bounded_of_exceeds a (fun m => ⟨m, by unfold a; omega⟩)

end Sequences.Hidden
