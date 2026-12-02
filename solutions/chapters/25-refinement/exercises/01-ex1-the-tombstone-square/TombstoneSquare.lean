-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TombstoneSquare
Warm-up for lesson 25-01. The write log of the lesson, with the honest `delete` that writes a
tombstone, and its abstraction function `LogStore.view`. Prove the squares for `delete`, for reads,
and for `modify`, then compose two squares for `put` followed by `delete`. The square for `put` is
proved for you. The file says nothing about sequences longer than two operations, compaction, or
concurrent clients.
-/
namespace TombstoneSquare

/-- What every reader of the store should see: for each key, its value, or `none`. -/
def Model : Type := String → Option String

/-- The model with no keys. -/
def Model.empty : Model := fun _ => none

/-- The model after writing `v` under `k`. -/
def Model.put (m : Model) (k v : String) : Model :=
  fun k' => if k' = k then some v else m k'

/-- The model after deleting `k`. -/
def Model.delete (m : Model) (k : String) : Model :=
  fun k' => if k' = k then none else m k'

/-- One write in the log: a value, or `none` for a delete (a tombstone). -/
structure Entry where
  key : String
  val : Option String
  deriving Repr, DecidableEq

/-- The implementation: an append-only log of writes, newest first. -/
structure LogStore where
  log : List Entry
  deriving Repr

/-- Read `k` from a log: the newest entry for `k` decides. -/
def replay : List Entry → String → Option String
  | [], _ => none
  | e :: rest, k => if k = e.key then e.val else replay rest k

def LogStore.empty : LogStore := ⟨[]⟩
def LogStore.put (s : LogStore) (k v : String) : LogStore := ⟨⟨k, some v⟩ :: s.log⟩
def LogStore.get (s : LogStore) (k : String) : Option String := replay s.log k

/-- The abstraction function: the model a log stands for. -/
def LogStore.view (s : LogStore) : Model := replay s.log

/-- Delete by writing a tombstone: a newer entry for `k` with no value. -/
def LogStore.delete (s : LogStore) (k : String) : LogStore := ⟨⟨k, none⟩ :: s.log⟩

/-- The square for `put`, from the lesson. -/
theorem view_put (s : LogStore) (k v : String) : (s.put k v).view = s.view.put k v := by
  rfl

-- >>> GAP g1 (warm-up): The square for delete.
theorem view_delete (s : LogStore) (k : String) : (s.delete k).view = s.view.delete k := by
  rfl
-- <<< GAP g1

-- >>> GAP g2 (warm-up): The square for reads.
theorem get_eq_view (s : LogStore) (k : String) : s.get k = s.view k := by
  rfl
-- <<< GAP g2

/-- Change the value under `k` with `f`, if there is one; a missing key stays missing. -/
def LogStore.modify (s : LogStore) (k : String) (f : String → String) : LogStore :=
  match s.get k with
  | some v => s.put k (f v)
  | none => s

/-- The model of `modify`. -/
def Model.modify (m : Model) (k : String) (f : String → String) : Model :=
  match m k with
  | some v => m.put k (f v)
  | none => m

-- >>> GAP g3 (warm-up): The square for modify: one case per answer of the read.
theorem view_modify (s : LogStore) (k : String) (f : String → String) :
    (s.modify k f).view = s.view.modify k f := by
  unfold LogStore.modify Model.modify
  rw [get_eq_view]
  split
  · rfl
  · rfl
-- <<< GAP g3

-- >>> GAP g4 (warm-up): Compose two squares: rewrite with them, one at a time.
theorem view_put_delete (s : LogStore) (k v : String) :
    ((s.put k v).delete k).view = (s.view.put k v).delete k := by
  rw [view_delete]
  rw [view_put]
-- <<< GAP g4

end TombstoneSquare
