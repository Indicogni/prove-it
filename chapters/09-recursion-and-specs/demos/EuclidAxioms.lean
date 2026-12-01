-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EuclidAxioms
Where do the axioms in the list of `euclid_zero` (lesson 09-03) come from: from the recursion, or
from the tactics? Euclid's algorithm twice: `euclid` with the lesson's decrease lemma, proved by
`omega`, and `euclidPlain` with a decrease lemma proved by a library fact alone. Each list is
pinned with `#guard_msgs`.
-/
namespace EuclidAxioms

theorem rem_lt (a b : Nat) (h : ¬b = 0) : a % b < b :=
  Nat.mod_lt a (by omega)

def euclid (a b : Nat) : Nat :=
  if b = 0 then a else euclid b (a % b)
termination_by b
decreasing_by exact rem_lt a b (by assumption)

theorem euclid_zero (a : Nat) : euclid a 0 = a := by
  rw [euclid]
  split
  · rfl
  · contradiction

/-- info: 'EuclidAxioms.rem_lt' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms rem_lt

/-- info: 'EuclidAxioms.euclid' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms euclid

/-- info: 'EuclidAxioms.euclid_zero' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms euclid_zero

/-! The same algorithm, with a decrease proof that uses no `omega`. -/

theorem rem_lt_plain (a b : Nat) (h : ¬b = 0) : a % b < b :=
  Nat.mod_lt a (Nat.pos_of_ne_zero h)

def euclidPlain (a b : Nat) : Nat :=
  if b = 0 then a else euclidPlain b (a % b)
termination_by b
decreasing_by exact rem_lt_plain a b (by assumption)

/-- info: 'EuclidAxioms.euclidPlain' does not depend on any axioms -/
#guard_msgs in
#print axioms euclidPlain

/-- info: 'EuclidAxioms.euclidPlain.eq_1' depends on axioms: [Quot.sound] -/
#guard_msgs in
#print axioms euclidPlain.eq_1

end EuclidAxioms
