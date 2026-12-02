-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LogCounts
Warm-up for lesson 20-04. The pure core of `logstat` once more: an entry per request, a summary
per log. The file proves that the request count is the length of the log. You prove a second fact
about the core, for every log: the server-error count never exceeds the request count.
-/
namespace LogCounts

/-- One request: the status code the server answered with, and the response size in bytes. -/
structure Entry where
  status : Nat
  bytes : Nat
  deriving Repr, DecidableEq

/-- Requests, server errors (status code at least 500) and bytes sent, for a whole log. -/
structure Summary where
  requests : Nat
  errors : Nat
  bytes : Nat
  deriving Repr, DecidableEq

/-- The summary of no requests at all. -/
def Summary.zero : Summary :=
  { requests := 0, errors := 0, bytes := 0 }

/-- Combine two summaries, field by field. -/
def Summary.merge (a b : Summary) : Summary :=
  { requests := a.requests + b.requests,
    errors := a.errors + b.errors,
    bytes := a.bytes + b.bytes }

/-- The summary of a single request. -/
def Summary.ofEntry (e : Entry) : Summary :=
  { requests := 1,
    errors := if e.status ≥ 500 then 1 else 0,
    bytes := e.bytes }

/-- Summarize a log, one entry at a time. -/
def summarize : List Entry → Summary
  | [] => Summary.zero
  | e :: es => (Summary.ofEntry e).merge (summarize es)

/-- Worked for you: the request count is the number of entries, for every log. Induction on the
log; each case unfolds the definitions, and the step ends with `omega`. -/
theorem requests_eq_length (es : List Entry) : (summarize es).requests = es.length := by
  induction es
  case nil =>
    simp only [summarize, Summary.zero, List.length_nil]
  case cons e es ih =>
    simp only [summarize, Summary.merge, Summary.ofEntry, ih, List.length_cons]
    omega

/-- For every log, are there at most as many server errors as requests? -/
-- >>> GAP g1 (warm-up): induction on the log, as in `requests_eq_length`; one `if` to split.
theorem errors_le_requests (es : List Entry) :
    (summarize es).errors ≤ (summarize es).requests := by
  induction es
  case nil =>
    simp only [summarize, Summary.zero, Nat.le_refl]
  case cons e es ih =>
    simp only [summarize, Summary.merge, Summary.ofEntry]
    split
    · omega
    · omega
-- <<< GAP g1

#guard summarize [⟨200, 512⟩, ⟨503, 0⟩, ⟨404, 120⟩] = { requests := 3, errors := 1, bytes := 632 }

end LogCounts
