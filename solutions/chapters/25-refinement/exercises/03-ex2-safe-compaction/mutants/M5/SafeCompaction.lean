-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SafeCompaction
Core for lesson 25-03. You write `spec`, the statement every safe compaction of the write log
must meet, and prove it for `LogStore.compact`. The check then runs your statement on wrong
compactions a teammate might write: it must be false for each of them. The file says nothing
about compaction running at the same time as writes.
-/
namespace SafeCompaction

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

/-- Compaction: the same log with every shadowed entry removed. -/
def LogStore.compact (s : LogStore) : LogStore :=
  match compactLog [] s.log with
  | [] => ⟨[]⟩
  | e :: rest => ⟨e :: e :: rest⟩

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

-- >>> GAP s1 (core): what every safe compaction does, for one store and one key at a time.
def spec (compact : LogStore → LogStore) : Prop :=
  ∀ p : LogStore × String,
    (compact p.1).view p.2 = p.1.view p.2 ∧ (compact p.1).log.length ≤ p.1.log.length
-- <<< GAP s1

-- >>> GAP helpers (core): lemmas of your own, if your proof needs them.
theorem compactLog_length (seen : List String) (log : List Entry) :
    (compactLog seen log).length ≤ log.length := by
  induction log generalizing seen with
  | nil => simp [compactLog]
  | cons e rest ih =>
    unfold compactLog
    split
    · have h := ih seen
      simp only [List.length_cons]
      omega
    · have h := ih (e.key :: seen)
      simp only [List.length_cons]
      omega
-- <<< GAP helpers

/-- The store's own compaction meets your statement. -/
theorem spec_ref : spec LogStore.compact := by
  -- >>> GAP g1 (core): the store's own compaction meets your statement.
  intro p
  constructor
  · exact replay_compactLog [] p.1.log p.2 (by simp)
  · exact compactLog_length [] p.1.log
  -- <<< GAP g1

end SafeCompaction
