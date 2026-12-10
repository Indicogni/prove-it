-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-! Maintainer notes (not learner text; the shipped `check.toml` holds no answers). Mastery drill D2,
  software variant, twin (AUTHORING §5.2: an isomorphic item in another domain). The primary's
  snapshots become departures: `Time.earlier` (hour, then minute, then second) from prose, pinned by
  the `#guard`s below and six locked theorems; `spec` graded by mutation of the supplied `lastTrain`
  on `inputs` against M1 to M10, the primary's mutants moved over; `spec_lastTrain` by induction on
  the list through the order API. Interleaves 02-01, 08-01, 09-01, 09-02, 10-02, 12-04, 22-04 and
  42-02. Policy: the `drills` step of the Mastery software path.
-/
namespace Departures.Hidden
open Departures

/-- Day 1, the whole hour. -/
def oneToTwo : Span := ⟨⟨1, 0, 0⟩, ⟨2, 0, 0⟩⟩

/-- From 1:10:00 up to 1:12:00. -/
def oneTenToOneTwelve : Span := ⟨⟨1, 10, 0⟩, ⟨1, 12, 0⟩⟩

/-- The (window, stamps) pairs every statement is decided on: no stamps; one stamp in the window;
the two ends of a window (start kept, stop left out); the lastTrain not first in the list, and later
by the second, by the minute; the lastTrain overall outside the window; nothing in the window; equal
stamps; a window inside one hour; six departures whose last train comes first (M10, and any
statement that says nothing about boards of four or more). -/
def inputs : List (Span × List Time) :=
  [(oneToTwo, []), (oneToTwo, [⟨1, 5, 0⟩]), (oneToTwo, [⟨0, 23, 59⟩, ⟨1, 0, 0⟩, ⟨2, 0, 0⟩]),
   (oneToTwo, [⟨1, 2, 0⟩, ⟨1, 9, 30⟩, ⟨1, 9, 5⟩]), (oneToTwo, [⟨3, 0, 0⟩, ⟨1, 4, 0⟩]),
   (oneToTwo, [⟨5, 0, 0⟩, ⟨0, 1, 0⟩]), (oneToTwo, [⟨1, 3, 0⟩, ⟨1, 3, 0⟩]),
   (oneToTwo, [⟨1, 7, 0⟩, ⟨1, 23, 59⟩, ⟨1, 8, 0⟩]),
   (oneTenToOneTwelve, [⟨1, 11, 59⟩, ⟨1, 12, 0⟩, ⟨1, 9, 59⟩]),
   (oneTenToOneTwelve, [⟨1, 10, 0⟩, ⟨0, 11, 0⟩, ⟨2, 11, 0⟩]),
   (oneTenToOneTwelve, [⟨1, 10, 30⟩, ⟨1, 11, 0⟩]), (oneTenToOneTwelve, [⟨1, 12, 30⟩]),
   (oneToTwo, [⟨1, 22, 0⟩, ⟨1, 1, 0⟩, ⟨1, 2, 0⟩, ⟨1, 3, 0⟩, ⟨1, 4, 0⟩, ⟨1, 6, 0⟩])]

-- @lesson 02-01
#guard (⟨1, 0, 0⟩ : Time).earlier ⟨2, 0, 0⟩ == true

-- @lesson 02-01
#guard (⟨2, 0, 0⟩ : Time).earlier ⟨1, 23, 59⟩ == false

-- @lesson 02-01
#guard (⟨1, 9, 59⟩ : Time).earlier ⟨1, 10, 0⟩ == true

-- @lesson 02-01
#guard (⟨1, 10, 0⟩ : Time).earlier ⟨1, 9, 59⟩ == false

-- @lesson 02-01
#guard (⟨1, 10, 5⟩ : Time).earlier ⟨1, 10, 6⟩ == true

-- @lesson 02-01
#guard (⟨1, 10, 6⟩ : Time).earlier ⟨1, 10, 6⟩ == false

-- @lesson 02-01
#guard (⟨0, 23, 59⟩ : Time).earlier ⟨1, 0, 0⟩ == true

/-- Witness: `earlier_trans` applies to three times of one hour. -/
-- @lesson 12-02
theorem earlier_trans_witness : (⟨1, 8, 0⟩ : Time).earlier ⟨1, 10, 0⟩ = true :=
  earlier_trans ⟨1, 8, 0⟩ ⟨1, 9, 0⟩ ⟨1, 10, 0⟩ (by decide) (by decide)

/-- Witness: `earlier_of_hour` applies to two stamps a hour apart. -/
-- @lesson 12-02
theorem earlier_of_hour_witness : (⟨1, 23, 0⟩ : Time).earlier ⟨2, 1, 0⟩ = true :=
  earlier_of_hour ⟨1, 23, 0⟩ ⟨2, 1, 0⟩ (by decide)

/-- Witness: `earlier_of_minute` applies to two stamps of one hour. -/
-- @lesson 12-02
theorem earlier_of_minute_witness : (⟨3, 4, 59⟩ : Time).earlier ⟨3, 5, 0⟩ = true :=
  earlier_of_minute ⟨3, 4, 59⟩ ⟨3, 5, 0⟩ rfl (by decide)

/-- Witness: `earlier_of_second` applies to two stamps of one minute. -/
-- @lesson 12-02
theorem earlier_of_second_witness : (⟨3, 4, 10⟩ : Time).earlier ⟨3, 4, 11⟩ = true :=
  earlier_of_second ⟨3, 4, 10⟩ ⟨3, 4, 11⟩ rfl rfl (by decide)

end Departures.Hidden
