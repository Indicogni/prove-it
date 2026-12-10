-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Recipients
How many people a newsletter reaches: the length of the send list, counted without building it.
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

/-- The same pass as `addNew`, counting the subscribers it adds instead of keeping them. -/
def countNew (sent : List Nat) : List Nat → Nat
  | [] => 0
  | x :: xs => if x ∈ sent then countNew sent xs else countNew (sent ++ [x]) xs + 1

/-- How many people the newsletter reaches. -/
def recipients (a b : List Nat) : Nat := countNew [] (a ++ b)

/-- The pass adds exactly as many subscribers as the counting pass counts. -/
theorem length_addNew (xs : List Nat) :
    ∀ sent : List Nat, (addNew sent xs).length = sent.length + countNew sent xs := by
  induction xs with
  | nil => intro sent; simp [addNew, countNew]
  | cons x xs ih =>
    intro sent
    by_cases hx : x ∈ sent
    · simp [addNew, countNew, hx, ih]
    · simp [addNew, countNew, hx, ih]
      omega

/-- The counting pass never counts more entries than it reads. -/
theorem countNew_le (xs : List Nat) : ∀ sent : List Nat, countNew sent xs ≤ xs.length := by
  induction xs with
  | nil => intro sent; simp [countNew]
  | cons x xs ih =>
    intro sent
    have h1 := ih sent
    have h2 := ih (sent ++ [x])
    by_cases hx : x ∈ sent <;> simp [countNew, hx] <;> omega

/-- `recipients` counts the send list. -/
theorem recipients_eq (a b : List Nat) : recipients a b = (merge a b).length := by
  simp [recipients, merge, length_addNew]

/-- The newsletter never reaches more people than the two lists have entries. -/
theorem recipients_le (a b : List Nat) : recipients a b ≤ a.length + b.length := by
  have := countNew_le (a ++ b) []
  simpa [recipients] using this

end Recipients
