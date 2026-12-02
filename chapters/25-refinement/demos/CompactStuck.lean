-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CompactStuck
Lesson 25-03: the key lemma for compaction, attempted by induction on the log without
generalizing `seen`. The base case closes, and so does the case where the entry is dropped. Why
does the last `exact ih` fail, and what is the induction hypothesis about?
-/
namespace CompactStuck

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
def LogStore.delete (s : LogStore) (k : String) : LogStore := ⟨⟨k, none⟩ :: s.log⟩

/-- Keep the newest entry for each key; `seen` holds the keys already kept. -/
def compactLog (seen : List String) : List Entry → List Entry
  | [] => []
  | e :: rest =>
    if e.key ∈ seen then compactLog seen rest
    else e :: compactLog (e.key :: seen) rest

/-- Compaction: the same log with every shadowed entry removed. -/
def LogStore.compact (s : LogStore) : LogStore := ⟨compactLog [] s.log⟩

/-- For a key not yet kept, the compacted log answers as the original log does. -/
theorem replay_compactLog (seen : List String) (log : List Entry) (k : String)
    (hk : k ∉ seen) : replay (compactLog seen log) k = replay log k := by
  induction log with
  | nil => rfl
  | cons e rest ih =>
    unfold compactLog
    split
    · next he =>
      have hne : k ≠ e.key := fun h => hk (h ▸ he)
      simp only [replay, hne, ite_false]
      exact ih
    · next he =>
      simp only [replay]
      split
      · rfl
      · exact ih -- @at stuck

end CompactStuck
