-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
/-!
# NeedsNoncomputable
Lesson 32-04, read the error. A store `db` is a set of accounts, and every number is the id of
some account in it: that is what the hypothesis `hf` says. A teammate turns that proof into a
lookup function, which for each id picks one account of the store with that id. The proof of the
lookup's property is fine. The definition is refused. What does Lean ask for, and why?
-/
namespace NeedsNoncomputable

/-- An account record: a numeric id and an age in years. -/
structure Account where
  id : ℕ
  age : ℕ

/-- For each id, an account of the store with that id, picked from the proof that one exists. -/
def lookup (db : Set Account) (hf : ∀ n, ∃ a ∈ db, a.id = n) : ℕ → Account :=
  fun n => Classical.choose (hf n)

end NeedsNoncomputable
