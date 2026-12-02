-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DropTheProof
Lesson 21-01. Three edits to code from the lesson, each of which removes or weakens the proof a
read needs. A teammate edits the check of `statusOr` to `1 < fields.size`; someone states
`statusOr_full` without its hypothesis; someone drops the name `h` from `pick`'s `if` but keeps
the proof term that uses it. What does Lean say to each, and where?
-/
namespace DropTheProof

/--
error: failed to prove index is valid, possible solutions:
  - Use `have`-expressions to prove the index is valid
  - Use `a[i]!` notation instead, runtime check is performed, and 'Panic' error message is produced if index is not valid
  - Use `a[i]?` notation instead, result is an `Option` type
  - Use `a[i]'h` notation instead, where `h` is a proof that index is valid
fields : Array String
h : 1 < fields.size
⊢ 2 < fields.size
-/
#guard_msgs in
def statusEdited (fields : Array String) : String :=
  if h : 1 < fields.size then fields[2] else "-"

/-- The status read of the lesson, unchanged. -/
def statusOr (fields : Array String) : String :=
  if h : 2 < fields.size then fields[2] else "-"

/--
error: failed to prove index is valid, possible solutions:
  - Use `have`-expressions to prove the index is valid
  - Use `a[i]!` notation instead, runtime check is performed, and 'Panic' error message is produced if index is not valid
  - Use `a[i]?` notation instead, result is an `Option` type
  - Use `a[i]'h` notation instead, where `h` is a proof that index is valid
fields : Array String
⊢ 2 < fields.size
-/
#guard_msgs in
theorem statusOr_full_noHyp (fields : Array String) : statusOr fields = fields[2] := by
  sorry

/-- error: Unknown identifier `h` -/
#guard_msgs in
def pickNoName (backends : Array String) (n : Nat) : Option String :=
  if 0 < backends.size then some (backends[n % backends.size]'(Nat.mod_lt n h)) else none

end DropTheProof
