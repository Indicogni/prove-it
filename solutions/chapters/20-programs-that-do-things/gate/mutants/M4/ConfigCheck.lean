-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ConfigCheck
Gate 20: the pure core of a command-line config validator. The shell reads lines such as
`port=8080` and turns each one into an `Entry`; the core collects the entries, skipping
`retries=0` lines, last line wins, then checks the result once and returns a `Config` or an
error message. `render` writes a
`Config` back out as entries. The file leaves out the shell: reading the file, splitting lines
and turning text into numbers are tested, not proved.
-/
namespace ConfigCheck

/-- The settings the service reads from its config file. -/
inductive Key where
  | port
  | retries
  | timeoutMs
  deriving DecidableEq, Repr

/-- One config line after the shell has read it: `port=8080` becomes `⟨.port, 8080⟩`. -/
structure Entry where
  key : Key
  value : Nat
  deriving DecidableEq, Repr

/-- A checked configuration: the port to listen on, how many times to retry a failed request,
and how long to wait for one, in milliseconds. -/
structure Config where
  port : Nat
  retries : Nat
  timeoutMs : Nat
  deriving DecidableEq, Repr

/-- What the service accepts: a port from 1 to 65535 and at most 10 retries. -/
def Config.Valid (c : Config) : Prop :=
  0 < c.port ∧ c.port < 65536 ∧ c.retries ≤ 10

/-- The fields seen so far. The port has no default, so it starts as `none`; the other two
start at their defaults. -/
structure Fields where
  port : Option Nat
  retries : Nat
  timeoutMs : Nat
  deriving DecidableEq, Repr

/-- The fields before any line is read. -/
def Fields.start : Fields := { port := none, retries := 3, timeoutMs := 1000 }

/-- Record one entry: the field it names takes its value, and the others stay as they were. -/
def Fields.set (f : Fields) (e : Entry) : Fields :=
  match e.key with
  | .port => { f with port := some e.value }
  | .retries => { f with retries := e.value }
  | .timeoutMs => { f with timeoutMs := e.value }

/-- One pass of `collect`: a `retries=0` line is skipped, and any other entry is recorded.
Older versions of the service wrote `retries=0` to mean "use the default", and the validator
keeps that reading. -/
def Fields.record (f : Fields) (e : Entry) : Fields :=
  if e.key ≠ .retries ∨ e.value ≠ 0 then f.set e else f

/-- Read every entry in order, starting from `Fields.start`, and record each one that is not a
`retries=0` line. A key recorded twice keeps the value of its last line. -/
def collect (es : List Entry) : Fields := Id.run do
  let mut f := Fields.start
  for e in es do
    if e.key ≠ .retries ∨ e.value ≠ 0 then
      f := f.set e
  return f

/-- Check the collected fields once: is there a port, is it in range, are there too many
retries? Which branch is the only one that answers `ok`? -/
def check (f : Fields) : Except String Config :=
  match f.port with
  | none => .error "missing port"
  | some p =>
    if p = 0 ∨ 65536 ≤ p then .error "port out of range"
    else if 10 < f.retries then .error "too many retries"
    else .ok { port := p, retries := f.retries, timeoutMs := f.timeoutMs }

/-- The validator: collect the entries, then check them. -/
def parse (es : List Entry) : Except String Config := check (collect es)

/-- Write a configuration back out, one entry per field, port first. -/
def render (c : Config) : List Entry :=
  [⟨.port, c.port⟩, ⟨.retries, c.retries⟩, ⟨.timeoutMs, c.timeoutMs⟩]

/-- The specification: the value of the last `port` line, or `none` when the file has no
port line. Written to be read: it looks at the rest of the list first. -/
def lastPort : List Entry → Option Nat
  | [] => none
  | e :: es =>
    match lastPort es with
    | some v => some v
    | none => if e.key = .port then some e.value else none

-- >>> GAP helpers (gate): optional lemmas of your own; you may leave this region empty.
/-- The fold from any fields `f`: the last port in the list wins, and `f.port` is kept when
there is none. -/
theorem foldl_port (es : List Entry) (f : Fields) :
    (es.foldl Fields.record f).port = (lastPort es).or f.port := by
  induction es generalizing f with
  | nil => rfl
  | cons e es ih =>
    rw [List.foldl_cons, ih, lastPort]
    cases lastPort es with
    | some v => rfl
    | none =>
      obtain ⟨k, v⟩ := e
      unfold Fields.record
      cases k <;> split <;> simp_all [Fields.set]
theorem start_eq : Fields.start = { port := none, retries := 3, timeoutMs := 1000 } := by
  native_decide
-- <<< GAP helpers

-- >>> GAP g1 (gate): prove that the loop in collect is a left fold of Fields.record.
theorem collect_fold (es : List Entry) : collect es = es.foldl Fields.record Fields.start := by
  simp [collect, ← apply_ite]
  rfl
-- <<< GAP g1

-- >>> GAP g2 (gate): prove that one more line at the end is applied last.
theorem collect_append_single (es : List Entry) (e : Entry) :
    collect (es ++ [e]) = (collect es).record e := by
  rw [collect_fold, collect_fold, List.foldl_append]
  rfl
-- <<< GAP g2

-- >>> GAP g3 (gate): prove that a valid config with a retry, rendered then parsed, comes back.
theorem parse_render (c : Config) (h : c.Valid) (h0 : 0 < c.retries) :
    parse (render c) = Except.ok c := by
  obtain ⟨h1, h2, h3⟩ := h
  have h4 : c.retries ≠ 0 := by omega
  simp [parse, render, collect_fold, Fields.record, Fields.set, check, h4]
  split
  · omega
  · split
    · omega
    · rfl
-- <<< GAP g3

-- >>> GAP g4 (gate): prove that every config parse accepts is valid.
theorem parse_ok_valid (es : List Entry) (c : Config) (h : parse es = Except.ok c) :
    c.Valid := by
  unfold parse check at h
  split at h
  · cases h
  · split at h
    · cases h
    · split at h
      · cases h
      · cases h
        simp only [Config.Valid]
        omega
-- <<< GAP g4

-- >>> GAP g5 (gate): prove that a rendered config with a bad port is refused for its port.
theorem parse_render_bad_port (c : Config) (h : c.port = 0 ∨ 65536 ≤ c.port) :
    parse (render c) = Except.error "port out of range" := by
  by_cases h4 : c.retries = 0
  · simp [parse, render, collect_fold, Fields.record, Fields.set, check, h4, start_eq]
    omega
  · simp [parse, render, collect_fold, Fields.record, Fields.set, check, h4, start_eq]
    omega
-- <<< GAP g5

-- >>> GAP g6 (gate): prove that the port collect records is the one on the last port line.
theorem collect_port (es : List Entry) : (collect es).port = lastPort es := by
  rw [collect_fold, foldl_port]
  cases lastPort es <;> rfl
-- <<< GAP g6

end ConfigCheck
