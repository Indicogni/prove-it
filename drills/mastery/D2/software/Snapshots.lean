-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Snapshots
Mastery drill D2, software variant. A backup service takes snapshots of a disk and stamps each one
with a day, an hour and a minute. To restore, an operator names a window of time, and the service
picks the latest snapshot inside it. The README says when one stamp is before another. Write that
order, prove the facts a caller relies on, state what the picking function must return, and prove
that the supplied one does.
-/
namespace Snapshots

/-- A time stamp: the day, the hour (0 to 23) and the minute (0 to 59). -/
structure Stamp where
  day : Nat
  hour : Nat
  minute : Nat
  deriving DecidableEq, Repr

/-- `a.before b`: stamp `a` is strictly earlier than stamp `b`, in the sense of the README. -/
-- >>> GAP s1 (gate): the order of stamps, from the README's prose.
def Stamp.before (a b : Stamp) : Bool :=
  sorry -- GAP
-- <<< GAP s1

/-- A window of time: from `start`, included, up to `stop`, left out. -/
structure Window where
  start : Stamp
  stop : Stamp
  deriving DecidableEq, Repr

/-- The window keeps a stamp that is not before its start, and is before its stop. -/
def Window.keeps (w : Window) (s : Stamp) : Bool := !(s.before w.start) && s.before w.stop

/-- The snapshot to restore: the latest stamp in the list that the window keeps, if there is one. -/
def latest (w : Window) (ss : List Stamp) : Option Stamp :=
  match ss with
  | [] => none
  | s :: rest => match latest w rest with
    | none => if w.keeps s then some s else none
    | some t => if w.keeps s && t.before s then some s else some t

/-- What any picking function `f` must return, for every window and every list of stamps. -/
-- >>> GAP s2 (statement): what the picked snapshot must satisfy, for every window and list.
def spec (f : Window → List Stamp → Option Stamp) : Prop :=
  sorry -- GAP
-- <<< GAP s2

-- >>> GAP helpers (gate): your own definitions and lemmas; you may leave this region empty.
-- <<< GAP helpers

/-- No stamp is before itself. -/
theorem before_irrefl (a : Stamp) : a.before a = false := by
  -- >>> GAP g1 (gate): prove it for every stamp.
  sorry -- GAP
  -- <<< GAP g1

/-- If `a` is before `b` and `b` is before `c`, then `a` is before `c`. -/
theorem before_trans (a b c : Stamp) (hab : a.before b = true) (hbc : b.before c = true) :
    a.before c = true := by
  -- >>> GAP g2 (gate): prove it for every three stamps.
  sorry -- GAP
  -- <<< GAP g2

/-- Of two stamps, one is before the other, or they are the same stamp. -/
theorem before_total (a b : Stamp) : a.before b = true ∨ a = b ∨ b.before a = true := by
  -- >>> GAP g3 (gate): prove it for every two stamps.
  sorry -- GAP
  -- <<< GAP g3

/-- An earlier day comes first, whatever the hours and minutes. -/
theorem before_of_day (a b : Stamp) (h : a.day < b.day) : a.before b = true := by
  -- >>> GAP g4 (gate): prove it.
  sorry -- GAP
  -- <<< GAP g4

/-- On the same day, an earlier hour comes first, whatever the minutes. -/
theorem before_of_hour (a b : Stamp) (hd : a.day = b.day) (hh : a.hour < b.hour) :
    a.before b = true := by
  -- >>> GAP g5 (gate): prove it.
  sorry -- GAP
  -- <<< GAP g5

/-- On the same day and hour, an earlier minute comes first. -/
theorem before_of_minute (a b : Stamp) (hd : a.day = b.day) (hh : a.hour = b.hour)
    (hm : a.minute < b.minute) : a.before b = true := by
  -- >>> GAP g6 (gate): prove it.
  sorry -- GAP
  -- <<< GAP g6

/-- The supplied `latest` does what `spec` asks. -/
theorem spec_latest : spec latest := by
  -- >>> GAP g7 (gate): prove it for every window and every list.
  sorry -- GAP
  -- <<< GAP g7

end Snapshots
