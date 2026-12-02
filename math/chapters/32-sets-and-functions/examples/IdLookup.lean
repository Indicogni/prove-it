-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Tactic.Common
/-!
# IdLookup
Lesson 32-03, the id lookup. Accounts carry an id. Looking an account up by its id should find the
accounts of a set `s`, and nothing else. When is that true? The file models accounts as records and
a database as a set; it says nothing about how a real database stores or indexes them.
-/
namespace IdLookup

/-- An account record: a numeric id and an age in years. -/
structure Account where
  id : ℕ
  age : ℕ

/-- Can two different accounts share an id? If they can, the id map is not injective. -/
theorem id_not_injective : ¬ Function.Injective Account.id := by
  intro h -- @safe
  have h1 : (⟨1, 20⟩ : Account) = ⟨1, 30⟩ := h rfl -- @at i1
  have h2 := congrArg Account.age h1
  exact absurd h2 (by decide)

/-- In a database `db` whose ids are unique, an account of `db` has its id among the ids of
`s ⊆ db` exactly when it is in `s`. -/
theorem id_mem_image_iff (db s : Set Account) (hs : s ⊆ db)
    (hdb : ∀ a ∈ db, ∀ b ∈ db, a.id = b.id → a = b) (a : Account) (ha : a ∈ db) :
    a.id ∈ Account.id '' s ↔ a ∈ s := by
  constructor -- @safe
  · rintro ⟨b, hb, h⟩ -- @at i2 -- @safe
    have hba : b = a := hdb b (hs hb) a ha h -- @at i3
    rw [← hba] -- @at i5
    exact hb
  · intro has -- @safe
    exact ⟨a, has, rfl⟩ -- @at i4

end IdLookup
