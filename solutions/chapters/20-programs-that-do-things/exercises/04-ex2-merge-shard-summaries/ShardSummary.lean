-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ShardSummary
Core exercise for lesson 20-04. Two servers each summarize their half of the access log, and a job
merges the two summaries. This summary also keeps the size of the largest response. You prove that
the merged summary is the summary of the whole log, for every log and every way to split it.
-/
namespace ShardSummary

/-- One request: the status code the server answered with, and the response size in bytes. -/
structure Entry where
  status : Nat
  bytes : Nat
  deriving Repr, DecidableEq

/-- Requests, server errors (status code at least 500), bytes sent, and the size of the largest
single response, for a whole log or a shard of it. -/
structure Summary where
  requests : Nat
  errors : Nat
  bytes : Nat
  largest : Nat
  deriving Repr, DecidableEq

/-- The summary of an empty shard. -/
def Summary.zero : Summary :=
  { requests := 0, errors := 0, bytes := 0, largest := 0 }

/-- What the merge job does with two shard summaries. -/
def Summary.merge (a b : Summary) : Summary :=
  { requests := a.requests + b.requests,
    errors := a.errors + b.errors,
    bytes := a.bytes + b.bytes,
    largest := max a.largest b.largest }

/-- The summary of a single request. -/
def Summary.ofEntry (e : Entry) : Summary :=
  { requests := 1,
    errors := if e.status ≥ 500 then 1 else 0,
    bytes := e.bytes,
    largest := e.bytes }

/-- Summarize a log or a shard, one entry at a time. -/
def summarize : List Entry → Summary
  | [] => Summary.zero
  | e :: es => (Summary.ofEntry e).merge (summarize es)

-- >>> GAP helpers (core): the lemmas about `Summary.merge` your proof needs.
/-- Merging with the empty shard's summary changes nothing. -/
theorem zero_merge (s : Summary) : Summary.zero.merge s = s := by
  simp only [Summary.zero, Summary.merge, Nat.zero_add, Nat.zero_max]

/-- It does not matter which two summaries are merged first. -/
theorem merge_assoc (a b c : Summary) : (a.merge b).merge c = a.merge (b.merge c) := by
  simp only [Summary.merge, Nat.add_assoc, Nat.max_assoc]
-- <<< GAP helpers

/-- Two shards, summarized apart and merged: is that the summary of the whole log? -/
-- >>> GAP g1 (core): induction on the first shard; state the merge lemmas you need in `helpers`.
theorem summarize_append (xs ys : List Entry) :
    summarize (xs ++ ys) = (summarize xs).merge (summarize ys) := by
  induction xs
  case nil =>
    simp only [List.nil_append, summarize, zero_merge]
  case cons x xs ih =>
    simp only [List.cons_append, summarize, ih]
    rw [merge_assoc]
-- <<< GAP g1

#guard (summarize [⟨200, 512⟩]).merge (summarize [⟨503, 0⟩, ⟨404, 120⟩]) =
  { requests := 3, errors := 1, bytes := 632, largest := 512 }

end ShardSummary
