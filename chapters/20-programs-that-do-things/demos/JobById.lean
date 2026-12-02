-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# JobById
A job queue removes duplicate jobs by their id, so someone wrote `==` to compare ids only and
ignore the retry count. Two jobs can then be `==` without being equal. Can any `LawfulBEq Job`
instance exist?
-/
namespace JobById

structure Job where
  id : Nat
  attempts : Nat
  deriving Repr

instance : BEq Job where
  beq a b := a.id == b.id

/-- info: true -/
#guard_msgs in
#eval ({ id := 7, attempts := 0 } : Job) == { id := 7, attempts := 3 }

theorem same_id_not_equal : ({ id := 7, attempts := 0 } : Job) ≠ { id := 7, attempts := 3 } := by
  intro h
  cases h

theorem job_not_lawful : ¬ LawfulBEq Job := by
  intro h
  exact same_id_not_equal (h.eq_of_beq (by decide))

end JobById
