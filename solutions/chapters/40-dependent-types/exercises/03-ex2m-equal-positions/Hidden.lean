-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Maintainer note (protected). 40-03-ex2m lets the learner write `ShiftsUp`. The kill refutes a
-- statement every reader satisfies; this check applies the learner's statement, through
-- `coeff_succ`, at every polynomial and position, so a narrower or weaker statement fails here. The
-- range proofs may be bound or built inside the statement; either orientation is accepted.
namespace CoefficientAt.Hidden
open CoefficientAt

/-- Hidden check: the learner's `ShiftsUp`, through `coeff_succ`, everywhere. -/
-- @lesson 40-03
theorem use_coeff_succ {n : Nat} (a : Nat) (c : Vec Nat n) (i : Nat) (h : i + 1 < n + 1)
    (hi : i < n) : (Vec.cons a c).coeff (i + 1) h = c.coeff i hi := by
  have H : ShiftsUp Vec.coeff := coeff_succ
  unfold ShiftsUp at H
  first
  | exact H a c i h hi
  | exact (H a c i h hi).symm
  | exact H n a c i h hi
  | exact (H n a c i h hi).symm
  | exact H a c i hi
  | exact (H a c i hi).symm
  | exact H a c i h
  | exact (H a c i h).symm
  | exact H c a i h hi
  | exact (H c a i h hi).symm
  | fail "your statement `ShiftsUp` must say, for every `a`, polynomial `c` and position `i` below its length, that `co (Vec.cons a c) (i + 1) _ = co c i _`"

end CoefficientAt.Hidden
