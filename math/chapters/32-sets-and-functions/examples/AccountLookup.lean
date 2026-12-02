-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
/-!
# AccountLookup
Lesson 32-04, the account lookup. A store `db` is a set of accounts, and every number is the id of
some account in the store. For each id, pick one account of the store with that id. Lean accepts
the lookup only when it is marked `noncomputable`. What can you still prove about it, and what
would a lookup you can run need?
-/
namespace AccountLookup

/-- An account record: a numeric id and an age in years. -/
structure Account where
  id : ℕ
  age : ℕ

/-- For each id, an account of the store `db` with that id, picked from the proof that one
exists. When several accounts of the store share an id, nothing says which one is picked. -/
noncomputable def lookup (db : Set Account) (hf : ∀ n, ∃ a ∈ db, a.id = n) : ℕ → Account :=
  fun n => Classical.choose (hf n)

/-- The account the lookup returns comes from the store and has the id you asked for. -/
theorem lookup_spec (db : Set Account) (hf : ∀ n, ∃ a ∈ db, a.id = n) (n : ℕ) :
    lookup db hf n ∈ db ∧ (lookup db hf n).id = n :=
  Classical.choose_spec (hf n)

/-- A function you can run, because it has a formula: it makes a new account with the id you ask
for and age `0`. Does it find an account of the store? -/
def makeAccount (n : ℕ) : Account :=
  { id := n, age := 0 }

theorem makeAccount_spec (n : ℕ) : (makeAccount n).id = n := rfl

#eval (makeAccount 7).id -- @at v1

end AccountLookup
