-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PairPositions
Lesson 40-00. In lesson 32-01 you read the two parts of a subtype value with `.1` and `.2`. The
fields of `Subtype` are named `val` and `property`. Are `.1` and `.val` the same field, and how
does Lean print each of them?
-/
namespace PairPositions

/-- A positive divisor: the number 3 with a proof that it is positive. -/
def three : {d : Nat // 0 < d} := ⟨3, by decide⟩

/-- info: three.val : Nat -/
#guard_msgs in
#check three.1

/-- info: three.property : 0 < three.val -/
#guard_msgs in
#check three.2

/-- The first field by position and by name. -/
theorem first_is_val : three.1 = three.val := rfl

end PairPositions
