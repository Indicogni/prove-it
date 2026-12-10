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

/-- The send list for the two subscriber lists `a` and `b`: one pass over both lists, starting
from an empty send list. -/
def merge (a b : List Nat) : List Nat := addNew [] (a ++ b)

/-- The pass never makes the send list longer than the list it starts from and the entries it reads. -/
theorem length_addNew_le (xs : List Nat) :
    ∀ sent : List Nat, (addNew sent xs).length ≤ sent.length + xs.length := by
  induction xs with
  | nil => intro sent; simp [addNew]
  | cons x xs ih =>
    intro sent
    have h1 := ih sent
    have h2 := ih (sent ++ [x])
    by_cases hx : x ∈ sent <;> simp [addNew, hx] <;> simp at h2 <;> omega

/-- How many people the newsletter reaches: the entries of both lists. -/
def recipients (a b : List Nat) : Nat := a.length + b.length

/-- `recipients` bounds the send list. -/
theorem recipients_eq (a b : List Nat) : (merge a b).length ≤ recipients a b := by
  have := length_addNew_le (a ++ b) []
  simpa [merge, recipients] using this

/-- The newsletter never reaches more people than the two lists have entries. -/
theorem recipients_le (a b : List Nat) : recipients a b ≤ a.length + b.length := Nat.le_refl _

end Recipients
