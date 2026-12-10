-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Maintainer note (protected). Gate 41 is stage IV: the learner writes `IntRel`, `add` and `neg`,
-- and states `add_mk`, `neg_mk`, `add_comm`, `add_zero`, `add_neg` and `zero_ne_one` in `helpers`.
-- The kills pin `IntRel` up to logical equivalence (always true fails `kill_sum`, always false
-- fails `rel_ref`, a listing fails `rel_family`, truncated subtraction fails `kill_trunc`, any
-- congruence modulo n fails `kill_family`, since `add_respects`, `rel_family` and the three laws
-- force a coarser relation to relate some `(m + 1, 0)` to `(0, 0)`). The `_meaning` checks pin each
-- learner statement exactly (a weaker or different statement does not fit the expected type); the
-- computations then go through them. These checks never unfold `IntRel`: the learner's body is
-- unknown here. No bare `simp` (AUTHORING §7.10).
namespace IntQuot.Hidden
open IntQuot

/-- Witness for `add_respects`: two related pairs of summands, each relation an instance of
`rel_family`, so the hypotheses can all hold at once with pairs that are not equal. -/
-- @lesson 41-00
theorem add_respects_witness :
    IntRel ((1, 0).1 + (0, 2).1, (1, 0).2 + (0, 2).2)
      ((1 + 3, 0 + 3).1 + (0 + 1, 2 + 1).1, (1 + 3, 0 + 3).2 + (0 + 1, 2 + 1).2) :=
  add_respects (1, 0) (0, 2) (1 + 3, 0 + 3) (0 + 1, 2 + 1) (rel_family 1 0 3) (rel_family 0 2 1)

/-- Your `add_mk` says what `add` does to the classes of any two pairs. -/
-- @lesson 41-00
theorem add_mk_meaning (a b : Nat × Nat) : add (mk a) (mk b) = mk (a.1 + b.1, a.2 + b.2) := by
  first
  | exact add_mk a b
  | exact (add_mk a b).symm

/-- Your `neg_mk` says what `neg` does to the class of any pair. -/
-- @lesson 41-00
theorem neg_mk_meaning (a : Nat × Nat) : neg (mk a) = mk (a.2, a.1) := by
  first
  | exact neg_mk a
  | exact (neg_mk a).symm

/-- Your `add_comm` says that addition is commutative on every pair of integers. -/
-- @lesson 41-00
theorem add_comm_meaning (x y : MyInt) : add x y = add y x := by
  first
  | exact add_comm x y
  | exact (add_comm x y).symm

/-- Your `add_zero` says that zero is a right identity. -/
-- @lesson 41-00
theorem add_zero_meaning (x : MyInt) : add x zero = x := by
  first
  | exact add_zero x
  | exact (add_zero x).symm

/-- Your `add_neg` says that every integer plus its negation is zero. -/
-- @lesson 41-00
theorem add_neg_meaning (x : MyInt) : add x (neg x) = zero := by
  first
  | exact add_neg x
  | exact (add_neg x).symm

/-- Your `zero_ne_one` says that zero and one are different integers. -/
-- @lesson 41-00
theorem zero_ne_one_meaning : zero ≠ one := by
  first
  | exact zero_ne_one
  | exact (zero_ne_one).symm

/-- 2 + (−3) = −1, computed on classes. -/
-- @lesson 41-00
theorem add_two_neg_three : add (mk (2, 0)) (mk (0, 3)) = mk (0, 1) := by
  rw [add_mk_meaning]
  apply Quotient.sound
  exact intRel_equiv.symm (rel_family 0 1 2)

/-- The class of a pair does not depend on the member: (3, 1) and (7, 5) give the same sum with
(0, 1). -/
-- @lesson 41-00
theorem add_member_free : add (mk (3, 1)) (mk (0, 1)) = add (mk (7, 5)) (mk (0, 1)) := by
  rw [add_mk_meaning, add_mk_meaning]
  apply Quotient.sound
  exact rel_family 3 2 4

/-- Negating twice gives the class back. -/
-- @lesson 41-03
theorem neg_neg_mk (a : Nat × Nat) : neg (neg (mk a)) = mk a := by
  rw [neg_mk_meaning, neg_mk_meaning]

/-- Negation of a concrete class: −(5 − 2) is the class of (2, 5). -/
-- @lesson 41-03
theorem neg_three : neg (mk (5, 2)) = mk (1, 4) := by
  rw [neg_mk_meaning]
  apply Quotient.sound
  exact rel_family 1 4 1

/-- 1 + 1 and (−1) + (−1) are different classes: addition did not collapse the quotient. -/
-- @lesson 41-05
theorem two_ne_neg_two : add one one ≠ add (neg one) (neg one) := by
  intro h
  unfold one at h
  rw [neg_mk_meaning, add_mk_meaning, add_mk_meaning] at h
  exact kill_sum (Quotient.exact h)

end IntQuot.Hidden
