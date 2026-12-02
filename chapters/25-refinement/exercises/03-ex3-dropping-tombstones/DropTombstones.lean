-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DropTombstones
Stretch for lesson 25-03. Two compactions that also throw away delete markers (tombstones). One
removes shadowed entries first and drops tombstones after; the other drops tombstones first.
Prove that the first leaves every read alone, and that the second does not. The file says
nothing about when a real store may run either one.
-/
namespace DropTombstones

/-- What every reader of the store should see: for each key, its value, or `none`. -/
def Model : Type := String → Option String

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

/-- The abstraction function: the model a log stands for. -/
def LogStore.view (s : LogStore) : Model := replay s.log
def LogStore.delete (s : LogStore) (k : String) : LogStore := ⟨⟨k, none⟩ :: s.log⟩

/-- Keep the newest entry for each key; `seen` holds the keys already kept. -/
def compactLog (seen : List String) : List Entry → List Entry
  | [] => []
  | e :: rest =>
    if e.key ∈ seen then compactLog seen rest
    else e :: compactLog (e.key :: seen) rest

/-- Remove every tombstone (every entry whose value is `none`) from a log. -/
def dropTombstones : List Entry → List Entry
  | [] => []
  | e :: rest => if e.val = none then dropTombstones rest else e :: dropTombstones rest

/-- Remove every shadowed entry, then every tombstone. -/
def LogStore.compactFull (s : LogStore) : LogStore := ⟨dropTombstones (compactLog [] s.log)⟩

/-- Remove every tombstone, then every shadowed entry. -/
def LogStore.dropThenDedup (s : LogStore) : LogStore := ⟨compactLog [] (dropTombstones s.log)⟩

/-- Supplied: for a key not yet kept, the compacted log answers as the original log does. -/
theorem replay_compactLog (seen : List String) (log : List Entry) (k : String)
    (hk : k ∉ seen) : replay (compactLog seen log) k = replay log k := by
  induction log generalizing seen with
  | nil => rfl
  | cons e rest ih =>
    unfold compactLog
    split
    · next he =>
      have hne : k ≠ e.key := fun h => hk (h ▸ he)
      simp only [replay]
      rw [ite_eq_right hne]
      exact ih seen hk
    · next he =>
      simp only [replay]
      split
      · rfl
      · next hne =>
        exact ih (e.key :: seen) (by simp [hne, hk])

-- >>> GAP helpers (stretch): lemmas of your own, if your proofs need them.
-- <<< GAP helpers

/-- Deduplicate first, then drop tombstones: every read stays as it was. -/
theorem view_compactFull (s : LogStore) : s.compactFull.view = s.view := by
  -- >>> GAP g1 (stretch): the full compaction is a stuttering step.
  sorry -- GAP
  -- <<< GAP g1

/-- Drop tombstones first: some store reads a deleted key differently afterwards. -/
theorem dropThenDedup_resurrects :
    ¬ ∀ s : LogStore, (s.dropThenDedup).view "b" = s.view "b" := by
  -- >>> GAP g2 (stretch): one store where the other order brings a deleted value back.
  sorry -- GAP
  -- <<< GAP g2

end DropTombstones
