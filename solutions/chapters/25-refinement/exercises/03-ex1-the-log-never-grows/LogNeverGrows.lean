-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LogNeverGrows
Warm-up for lesson 25-03. Two facts about compaction: the compacted log is never longer than the
log, and a compacted store reads as the store did. The key lemma `replay_compactLog` is supplied
and proved. The file says nothing about how long compaction takes to run.
-/
namespace LogNeverGrows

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

/-- The abstraction function: the model a log stands for. -/
def LogStore.view (s : LogStore) : Model := replay s.log

/-- Keep the newest entry for each key; `seen` holds the keys already kept. -/
def compactLog (seen : List String) : List Entry → List Entry
  | [] => []
  | e :: rest =>
    if e.key ∈ seen then compactLog seen rest
    else e :: compactLog (e.key :: seen) rest

/-- Compaction: the same log with every shadowed entry removed. -/
def LogStore.compact (s : LogStore) : LogStore := ⟨compactLog [] s.log⟩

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

/-- The compacted log is never longer than the log, whatever keys are already kept. -/
theorem compactLog_length (seen : List String) (log : List Entry) :
    (compactLog seen log).length ≤ log.length := by
  -- >>> GAP g1 (warm-up): compaction never makes a log longer, for every list of kept keys.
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
  -- <<< GAP g1

/-- Compaction leaves every read as it was: the square for `compact`. -/
theorem view_compact (s : LogStore) : s.compact.view = s.view := by
  -- >>> GAP g2 (warm-up): a compacted store reads every key as the store did.
  funext k
  exact replay_compactLog [] s.log k (by simp)
  -- <<< GAP g2

end LogNeverGrows
