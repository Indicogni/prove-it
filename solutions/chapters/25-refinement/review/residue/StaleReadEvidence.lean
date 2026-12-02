-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# StaleReadEvidence
Maintainer evidence for `REVIEW-ANSWER.md` of 25-review (not a learner file). The definitions are
copies of `chapters/25-refinement/review/CachedStore.lean` with the teammate's `put`. A cached key
written again keeps its old value for readers, while the model has the new one.
-/
namespace StaleReadEvidence

/-- What every reader of the store should see: for each key, its value, or `none`. -/
def Model : Type := String → Option String

/-- One write in the log: a value, or `none` for a delete (a tombstone). -/
structure Entry where
  key : String
  val : Option String
  deriving Repr, DecidableEq

/-- Read `k` from a log, newest first: the newest entry for `k` decides. -/
def replay : List Entry → String → Option String
  | [], _ => none
  | e :: rest, k => if k = e.key then e.val else replay rest k

/-- The cached entry for `k`, if the cache holds one (newest first). -/
def lookupCache : List Entry → String → Option Entry
  | [], _ => none
  | e :: rest, k => if k = e.key then some e else lookupCache rest k

/-- The store: the log, and a small cache of hot keys. -/
structure CachedStore where
  log : List Entry
  cache : List Entry
  deriving Repr, Inhabited

/-- A read: the cache first, the log only on a cache miss. -/
def CachedStore.get (s : CachedStore) (k : String) : Option String :=
  match lookupCache s.cache k with
  | some e => e.val
  | none => replay s.log k

/-- The abstraction function: the model a store stands for. The cache is not part of it. -/
def CachedStore.view (s : CachedStore) : Model := replay s.log

/-- The cache agrees with the log: every cached entry holds what the log says for its key. -/
def CachedStore.CacheOk (s : CachedStore) : Prop :=
  ∀ k e, lookupCache s.cache k = some e → replay s.log k = e.val

/-- The empty store. -/
def CachedStore.empty : CachedStore := ⟨[], []⟩

/-- Load the current value of `k` into the cache. -/
def CachedStore.warm (s : CachedStore) (k : String) : CachedStore :=
  ⟨s.log, ⟨k, replay s.log k⟩ :: s.cache⟩

/-- A write: append the new value to the log. -/
def CachedStore.put (s : CachedStore) (k v : String) : CachedStore :=
  ⟨⟨k, some v⟩ :: s.log, s.cache⟩

/-- The model after writing `v` under `k`. -/
def Model.put (m : Model) (k v : String) : Model :=
  fun k' => if k' = k then some v else m k'

/-- A store where "a" was written, warmed into the cache, then written again. -/
def stale : CachedStore := ((CachedStore.empty.put "a" "1").warm "a").put "a" "2"

/-- info: some "1" -/
#guard_msgs in
#eval stale.get "a"

/-- info: some "2" -/
#guard_msgs in
#eval stale.view "a"

end StaleReadEvidence
