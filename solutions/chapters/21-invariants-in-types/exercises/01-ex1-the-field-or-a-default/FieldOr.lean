-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FieldOr
Warm-up 21-01-ex1. The edge service reads one field of an access-log line by its index, with a
fallback for lines that are too short. You write `fieldOr` so that the read needs no check while
the program runs. Five locked evaluations test it, and one theorem about the port of a config
line uses it. Nothing here says how the line was split.
-/
namespace FieldOr

/-- The field at index `i` of an access-log line split on spaces, or `fallback` when the line has
no field `i`. A teammate wrote `if i < fields.size then fields[i]! else fallback`: it runs, but the
read checks the bound a second time and would panic if the two ever drifted apart. Write it with
no `!` and no `?`. -/
-- >>> GAP s1 (warm-up): read field `i` with no `!` and no `?`; keep the proof of the check.
def fieldOr (fields : Array String) (i : Nat) (fallback : String) : String :=
  if h : i < fields.size then fields[i] else fallback
-- <<< GAP s1

/-- A line with one field has no field 2: the fallback comes back. -/
theorem kills_short : fieldOr #["GET"] 2 "-" = "-" := by
  -- >>> GAP g1 (warm-up): both sides compute to the same string.
  rfl
  -- <<< GAP g1

/-- A full line gives its status. -/
theorem kills_full : fieldOr #["GET", "/health", "200"] 2 "-" = "200" := by
  -- >>> GAP g2 (warm-up): both sides compute to the same string.
  rfl
  -- <<< GAP g2

/-- Index 1 of a two-field line is its path, whatever the fallback. -/
theorem kills_path : fieldOr #["GET", "/health"] 1 "?" = "/health" := by
  -- >>> GAP g3 (warm-up): both sides compute to the same string.
  rfl
  -- <<< GAP g3

/-- Index 0 of a line is its method. -/
theorem kills_first : fieldOr #["GET", "/health"] 0 "-" = "GET" := by
  -- >>> GAP g4 (warm-up): both sides compute to the same string.
  rfl
  -- <<< GAP g4

/-- A short line gives back whatever fallback the caller passed. -/
theorem kills_fallback : fieldOr #["GET"] 2 "?" = "?" := by
  -- >>> GAP g5 (warm-up): both sides compute to the same string.
  rfl
  -- <<< GAP g5

/-- The port a config line such as `port 8080` names in field 1, as a number, if it is one. -/
def portField (fields : Array String) : Option Nat := (fieldOr fields 1 "").toNat?

/-- The port the service listens on: the number in field 1, or 80 when there is none. -/
def portOf (fields : Array String) : Nat :=
  match portField fields with
  | some p => p
  | none => 80

/-- `portOf` never makes a port up: it is the default, or the number the line holds. -/
theorem portOf_default_or_field (fields : Array String) :
    portOf fields = 80 ∨ portField fields = some (portOf fields) := by
  -- >>> GAP g6 (warm-up): split on `portField fields` and keep the equation; then `simp`.
  cases h : portField fields with
  | none => simp [portOf, h]
  | some p => simp [portOf, h]
  -- <<< GAP g6

end FieldOr
