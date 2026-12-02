-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ViewRunStuck
Lesson 25-01: the theorem for every list of operations, proved by induction on the list, but
without `generalizing s`. The base case closes. Which store is the induction hypothesis about, and
which store does the rest of the operations run from after `simp only`?
-/
namespace ViewRunStuck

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

/-- One operation a client can send. -/
inductive Op where
  | put (k v : String)
  | delete (k : String)
  deriving Repr

/-- Run one operation on the log. -/
def LogStore.apply (s : LogStore) : Op → LogStore
  | .put k v => s.put k v
  | .delete k => s.delete k

/-- Run one operation on the model. -/
def Model.apply (m : Model) : Op → Model
  | .put k v => m.put k v
  | .delete k => m.delete k

/-- Run a list of operations on the log, first operation first. -/
def LogStore.run (s : LogStore) : List Op → LogStore
  | [] => s
  | op :: ops => (s.apply op).run ops

/-- Run a list of operations on the model, first operation first. -/
def Model.run (m : Model) : List Op → Model
  | [] => m
  | op :: ops => (m.apply op).run ops

/-- Both squares, as one statement about any operation. -/
theorem view_apply (s : LogStore) (op : Op) : (s.apply op).view = s.view.apply op := by
  cases op with -- @at a1
  | put k v => rfl -- @at a2
  | delete k => rfl -- @at a3

/-- Every sequence, with `s` fixed before the induction. -/
theorem view_run (ops : List Op) (s : LogStore) : (s.run ops).view = s.view.run ops := by
  induction ops
  case nil =>
    rfl
  case cons op ops ih =>
    simp only [LogStore.run, Model.run]
    rw [ih] -- @at stuck
    rw [view_apply]

end ViewRunStuck
