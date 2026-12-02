-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LogStat
The program `logstat`: read a web server's access log from standard input, one request per line,
and print how many requests there were, how many ended in a server error, and how many bytes the
server sent. The middle of the file is pure and carries a theorem; the two ends read and print.
Which lines of this file does the theorem say something about, and which does it leave alone?
-/
namespace LogStat

/-- One request from the access log: the status code the server answered with (`200` success,
`404` client error, `503` server error, …) and the size of the response body in bytes. -/
structure Entry where
  status : Nat
  bytes : Nat
  deriving Repr, DecidableEq

/-- What `logstat` reports: the number of requests, how many of them were server errors (a status
code of at least 500), and the bytes sent in all. -/
structure Summary where
  requests : Nat
  errors : Nat
  bytes : Nat
  deriving Repr, DecidableEq

/-- The summary of no requests at all. -/
def Summary.zero : Summary :=
  { requests := 0, errors := 0, bytes := 0 }

/-- Combine two summaries, field by field: what a job does with the summaries of two log shards. -/
def Summary.merge (a b : Summary) : Summary :=
  { requests := a.requests + b.requests,
    errors := a.errors + b.errors,
    bytes := a.bytes + b.bytes }

/-- The summary of a single request. -/
def Summary.ofEntry (e : Entry) : Summary :=
  { requests := 1,
    errors := if e.status ≥ 500 then 1 else 0,
    bytes := e.bytes }

/-- The pure core: summarize a list of requests, one entry at a time. -/
def summarize : List Entry → Summary
  | [] => Summary.zero
  | e :: es => (Summary.ofEntry e).merge (summarize es)

/-- Read one log line such as `GET /api 503 0`: method, path, status code, bytes. The third and
fourth words must read as numbers; any other line gives `none`. Which lines does it drop? -/
def parseLine (line : String) : Option Entry :=
  match line.splitOn " " with
  | [_, _, code, size] => do
    let status ← code.toNat?
    let bytes ← size.toNat?
    return { status := status, bytes := bytes }
  | _ => none

/-- The pure part of the program: parse every line, keep the ones that parse, summarize them. -/
def summarizeLines (lines : Array String) : Summary :=
  summarize (lines.toList.filterMap parseLine)

/-- The text `logstat` prints for a summary, three lines. -/
def render (s : Summary) : String :=
  "requests: " ++ toString s.requests ++ "\nerrors: " ++ toString s.errors ++
    "\nbytes: " ++ toString s.bytes

/-- Merging with the zero summary changes nothing. -/
theorem zero_merge (s : Summary) : Summary.zero.merge s = s := by
  simp only [Summary.zero, Summary.merge, Nat.zero_add]

/-- Merging with the zero summary on the right changes nothing either. -/
theorem merge_zero (s : Summary) : s.merge Summary.zero = s := by
  simp only [Summary.zero, Summary.merge, Nat.add_zero]

/-- Merging is associative: it does not matter which two summaries are merged first. -/
theorem merge_assoc (a b c : Summary) : (a.merge b).merge c = a.merge (b.merge c) := by
  simp only [Summary.merge, Nat.add_assoc]

/-- Split a log in two anywhere, summarize each half, merge the two summaries: is the result the
summary of the whole log, for every log and every split? -/
theorem summarize_append (xs ys : List Entry) :
    summarize (xs ++ ys) = (summarize xs).merge (summarize ys) := by
  induction xs -- @at i1
  case nil =>
    simp only [List.nil_append, summarize, zero_merge] -- @at i2
  case cons x xs ih =>
    simp only [List.cons_append, summarize, ih] -- @at i3
    rw [merge_assoc] -- @at i4

-- Tests of the parts the theorem does not cover: parsing one line each, and the printed text.
#guard parseLine "GET /api 503 0" = some { status := 503, bytes := 0 }
#guard parseLine "GET /api 503" = none
#guard summarizeLines #["GET / 200 512", "GET /api 503 0", "GET /x 404 120"] =
  { requests := 3, errors := 1, bytes := 632 }
#guard render { requests := 3, errors := 1, bytes := 632 } = "requests: 3\nerrors: 1\nbytes: 632"

end LogStat

/-- The shell: read every line of standard input, then print the summary of the lines that parse. -/
def main : IO Unit := do
  let stdin ← IO.getStdin
  let lines ← stdin.lines
  IO.println (LogStat.render (LogStat.summarizeLines lines))
