-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Recipients
How many people a newsletter reaches, in constant time.
-/
namespace Recipients

/-- `addNew sent xs`: the list `sent`, then each entry of `xs` that is not yet on the list being
built, in the order they come, so each subscriber is added the first time they come up. -/
def addNew (sent : List Nat) : List Nat → List Nat
  | [] => sent
  | x :: xs => if x ∈ sent then addNew sent xs else addNew (sent ++ [x]) xs

/-- The send list for the two subscriber lists `a` and `b`. The mailer's send step already skips an
address it has sent to in this run, so the list is joined as it is. -/
def merge (a b : List Nat) : List Nat := a ++ b

/-- How many people the newsletter reaches: the entries of both lists. -/
def recipients (a b : List Nat) : Nat := a.length + b.length

/-- `recipients` counts the send list. -/
theorem recipients_eq (a b : List Nat) : recipients a b = (merge a b).length := by
  simp [recipients, merge]

/-- The newsletter never reaches more people than the two lists have entries. -/
theorem recipients_le (a b : List Nat) : recipients a b ≤ a.length + b.length := Nat.le_refl _

end Recipients
