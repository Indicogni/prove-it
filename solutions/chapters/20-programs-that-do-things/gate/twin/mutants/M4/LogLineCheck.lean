-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LogLineCheck
Gate 20 twin: the pure core of an access-log parser. The shell splits a log line such as
`status=200 bytes=512 latency_ms=38` into tokens and turns each one into a `Token`; the core
collects the tokens, skipping `latency_ms=0`, last one wins, then checks the result once and
returns a `LogLine` or an error message. `render` writes a `LogLine` back out as tokens. The file leaves out the shell:
reading the log, splitting lines and turning text into numbers are tested, not proved.
-/
namespace LogLineCheck

/-- The fields of one access-log line. -/
inductive Field where
  | status
  | bytes
  | latencyMs
  deriving DecidableEq, Repr

/-- One token of a log line after the shell has read it: `status=200` becomes
`⟨.status, 200⟩`. -/
structure Token where
  field : Field
  value : Nat
  deriving DecidableEq, Repr

/-- A checked log line: the HTTP status code of the response, its size in bytes, and how long
the server took to answer, in milliseconds. -/
structure LogLine where
  status : Nat
  bytes : Nat
  latencyMs : Nat
  deriving DecidableEq, Repr

/-- What the log reader accepts: a status code from 100 to 599 and a latency of at most one
minute. -/
def LogLine.Valid (l : LogLine) : Prop :=
  100 ≤ l.status ∧ l.status < 600 ∧ l.latencyMs ≤ 60000

/-- The fields seen so far. The status has no default, so it starts as `none`; the other two
start at 0. -/
structure Draft where
  status : Option Nat
  bytes : Nat
  latencyMs : Nat
  deriving DecidableEq, Repr

/-- The fields before any token is read. -/
def Draft.start : Draft := { status := none, bytes := 0, latencyMs := 0 }

/-- Record one token: the field it names takes its value, and the others stay as they were. -/
def Draft.set (d : Draft) (t : Token) : Draft :=
  match t.field with
  | .status => { d with status := some t.value }
  | .bytes => { d with bytes := t.value }
  | .latencyMs => { d with latencyMs := t.value }

/-- One pass of `collect`: a `latency_ms=0` token is skipped, and any other token is recorded.
The proxy writes `latency_ms=0` for a request it did not time, so an earlier timing on the same
line stands. -/
def Draft.record (d : Draft) (t : Token) : Draft :=
  if t.field ≠ .latencyMs ∨ t.value ≠ 0 then d.set t else d

/-- Read every token in order, starting from `Draft.start`, and record each one that is not a
`latency_ms=0` token. A field recorded twice keeps the value of its last token. -/
def collect (ts : List Token) : Draft := Id.run do
  let mut d := Draft.start
  for t in ts do
    if t.field ≠ .latencyMs ∨ t.value ≠ 0 then
      d := d.set t
  return d

/-- Check the collected fields once: is there a status, is it in range, is the latency too
high? Which branch is the only one that answers `ok`? -/
def check (d : Draft) : Except String LogLine :=
  match d.status with
  | none => .error "missing status"
  | some s =>
    if s < 100 ∨ 600 ≤ s then .error "status out of range"
    else if 60000 < d.latencyMs then .error "latency out of range"
    else .ok { status := s, bytes := d.bytes, latencyMs := d.latencyMs }

/-- The parser: collect the tokens, then check them. -/
def parse (ts : List Token) : Except String LogLine := check (collect ts)

/-- Write a log line back out, one token per field, status first. -/
def render (l : LogLine) : List Token :=
  [⟨.status, l.status⟩, ⟨.bytes, l.bytes⟩, ⟨.latencyMs, l.latencyMs⟩]

/-- The specification: the value of the last `status` token, or `none` when the line has no
status token. Written to be read: it looks at the rest of the list first. -/
def lastStatus : List Token → Option Nat
  | [] => none
  | t :: ts =>
    match lastStatus ts with
    | some v => some v
    | none => if t.field = .status then some t.value else none

-- >>> GAP helpers (gate): optional lemmas of your own; you may leave this region empty.
/-- The fold from any fields `d`: the last status in the list wins, and `d.status` is kept when
there is none. -/
theorem foldl_status (ts : List Token) (d : Draft) :
    (ts.foldl Draft.record d).status = (lastStatus ts).or d.status := by
  induction ts generalizing d with
  | nil => rfl
  | cons t ts ih =>
    rw [List.foldl_cons, ih, lastStatus]
    cases lastStatus ts with
    | some v => rfl
    | none =>
      obtain ⟨k, v⟩ := t
      unfold Draft.record
      cases k <;> split <;> simp_all [Draft.set]
theorem start_eq : Draft.start = { status := none, bytes := 0, latencyMs := 0 } := by
  native_decide
-- <<< GAP helpers

-- >>> GAP g1 (gate): prove that the loop in collect is a left fold of Draft.record.
theorem collect_fold (ts : List Token) : collect ts = ts.foldl Draft.record Draft.start := by
  simp [collect, ← apply_ite]
  rfl
-- <<< GAP g1

-- >>> GAP g2 (gate): prove that one more token at the end is applied last.
theorem collect_append_single (ts : List Token) (t : Token) :
    collect (ts ++ [t]) = (collect ts).record t := by
  rw [collect_fold, collect_fold, List.foldl_append]
  rfl
-- <<< GAP g2

-- >>> GAP g3 (gate): prove that rendering a valid log line and parsing it gives it back.
theorem parse_render (l : LogLine) (h : l.Valid) : parse (render l) = Except.ok l := by
  obtain ⟨h1, h2, h3⟩ := h
  by_cases h4 : l.latencyMs = 0
  · simp [parse, render, collect_fold, Draft.record, Draft.set, check, h4]
    split
    · omega
    · cases l
      simp_all [Draft.start]
  · simp [parse, render, collect_fold, Draft.record, Draft.set, check, h4]
    split
    · omega
    · split
      · omega
      · rfl
-- <<< GAP g3

-- >>> GAP g4 (gate): prove that every log line parse accepts is valid.
theorem parse_ok_valid (ts : List Token) (l : LogLine) (h : parse ts = Except.ok l) :
    l.Valid := by
  unfold parse check at h
  split at h
  · cases h
  · split at h
    · cases h
    · split at h
      · cases h
      · cases h
        simp only [LogLine.Valid]
        omega
-- <<< GAP g4

-- >>> GAP g5 (gate): prove that a rendered line with a bad status is refused for its status.
theorem parse_render_bad_status (l : LogLine) (h : l.status < 100 ∨ 600 ≤ l.status) :
    parse (render l) = Except.error "status out of range" := by
  by_cases h4 : l.latencyMs = 0
  · simp [parse, render, collect_fold, Draft.record, Draft.set, check, h4, start_eq]
    omega
  · simp [parse, render, collect_fold, Draft.record, Draft.set, check, h4, start_eq]
    omega
-- <<< GAP g5

-- >>> GAP g6 (gate): prove that the status collect records is the one on the last status token.
theorem collect_status (ts : List Token) : (collect ts).status = lastStatus ts := by
  rw [collect_fold, foldl_status]
  cases lastStatus ts <;> rfl
-- <<< GAP g6

end LogLineCheck
