-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LogStatRuns
The pure part of `logstat`, copied from `examples/LogStat.lean` without its theorems or its
`main`, so that a built program does not replay these `#eval` lines. What does the program print
for each input of lesson 20-04's LAB? `main` prints `render` of the summary, three lines.
-/
namespace LogStatRuns

/-- One request from the access log: its status code and the size of the response in bytes. -/
structure Entry where
  status : Nat
  bytes : Nat
  deriving Repr, DecidableEq

/-- The number of requests, how many were server errors, and the bytes sent in all. -/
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

/-- Summarize a list of requests, one entry at a time. -/
def summarize : List Entry → Summary
  | [] => Summary.zero
  | e :: es => (Summary.ofEntry e).merge (summarize es)

/-- Read one log line: method, path, status code, bytes. -/
def parseLine (line : String) : Option Entry :=
  match line.splitOn " " with
  | [_, _, code, size] => do
    let status ← code.toNat?
    let bytes ← size.toNat?
    return { status := status, bytes := bytes }
  | _ => none

/-- Parse every line, keep the ones that parse, summarize them. -/
def summarizeLines (lines : Array String) : Summary :=
  summarize (lines.toList.filterMap parseLine)

/-- The text the program prints for a summary, three lines. -/
def render (s : Summary) : String :=
  "requests: " ++ toString s.requests ++ "\nerrors: " ++ toString s.errors ++
    "\nbytes: " ++ toString s.bytes

#eval summarizeLines #["GET / 200 512", "GET /api 503 0", "GET /x 404 120"] -- @at run1
#eval render (summarizeLines #["GET / 200 512", "GET /api 503 0", "GET /x 404 120"]) -- @at out1
#eval summarizeLines #["GET /  200 512", "GET /api 503", "GET /x 404 1_2_0"] -- @at run2
#eval "GET /  200 512".splitOn " " -- @at split2
#eval parseLine "GET /x 404 1_2_0" -- @at under2
#eval summarize [] -- @at zero
#eval (summarizeLines #["GET / 200 512"]).merge (summarizeLines #["GET /api 503 0", "GET /x 404 120"]) -- @at shards

end LogStatRuns
