-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-! Maintainer notes (not learner text; the shipped `check.toml` holds no answers). Mastery drill D2,
  software variant (CURRICULUM §4.13; AUTHORING §5.3 item 4), graded like a gate. `Stamp.before` is
  a definition from prose (§5.1 kind 6), pinned by the `#guard`s below and by six locked theorems:
  irreflexive, transitive and total make it a strict total order, and the three `before_of_…`
  theorems make it the lexicographic one (day, then hour, then minute), so "minutes first", "hours
  only" and `≤` for `<` each fail one. `spec` is a decidable statement (§5.1 kind 4) graded by
  mutation of the supplied `latest` on `inputs` against M1 to M10. The reference statement has three
  parts: the answer is in the list and in the window, no kept stamp comes after it, and `none` only
  when the window keeps nothing. Each part kills different mutants (in the list and window: M2, M3,
  M4, M6; latest: M1, M5, M7, M10; `none`: M8; in the list: M9). `spec_latest` is an induction on
  the list that uses the order API (`before_irrefl`, `before_trans` through one helper), the shape of lesson 42-02.
  Interleaves 02-01 (structures), 08-01 (induction on a list), 09-01 and 09-02 (a spec for a list
  function), 10-02 (decidable statements), 12-04 (mutants), 22-04 (sound and complete), 42-02 (a
  lemma API). Policy: the `drills` step of the Mastery software path.
-/
namespace Snapshots.Hidden
open Snapshots

/-- Day 1, the whole day. -/
def dayOne : Window := ⟨⟨1, 0, 0⟩, ⟨2, 0, 0⟩⟩

/-- Day 1, from 10:00 up to 12:00. -/
def lateMorning : Window := ⟨⟨1, 10, 0⟩, ⟨1, 12, 0⟩⟩

/-- The (window, stamps) pairs every statement is decided on: no stamps; one stamp in the window;
the two ends of a window (start kept, stop left out); the latest not first in the list, and later
by the minute, by the hour; the latest overall outside the window; nothing in the window; equal
stamps; a window inside one day; six stamps whose latest comes first (M10, and any statement that
says nothing about lists of four or more). -/
def inputs : List (Window × List Stamp) :=
  [(dayOne, []), (dayOne, [⟨1, 5, 0⟩]), (dayOne, [⟨0, 23, 59⟩, ⟨1, 0, 0⟩, ⟨2, 0, 0⟩]),
   (dayOne, [⟨1, 2, 0⟩, ⟨1, 9, 30⟩, ⟨1, 9, 5⟩]), (dayOne, [⟨3, 0, 0⟩, ⟨1, 4, 0⟩]),
   (dayOne, [⟨5, 0, 0⟩, ⟨0, 1, 0⟩]), (dayOne, [⟨1, 3, 0⟩, ⟨1, 3, 0⟩]),
   (dayOne, [⟨1, 7, 0⟩, ⟨1, 23, 59⟩, ⟨1, 8, 0⟩]),
   (lateMorning, [⟨1, 11, 59⟩, ⟨1, 12, 0⟩, ⟨1, 9, 59⟩]),
   (lateMorning, [⟨1, 10, 0⟩, ⟨0, 11, 0⟩, ⟨2, 11, 0⟩]),
   (lateMorning, [⟨1, 10, 30⟩, ⟨1, 11, 0⟩]), (lateMorning, [⟨1, 12, 30⟩]),
   (dayOne, [⟨1, 22, 0⟩, ⟨1, 1, 0⟩, ⟨1, 2, 0⟩, ⟨1, 3, 0⟩, ⟨1, 4, 0⟩, ⟨1, 6, 0⟩])]

-- @lesson 02-01
#guard (⟨1, 0, 0⟩ : Stamp).before ⟨2, 0, 0⟩ == true

-- @lesson 02-01
#guard (⟨2, 0, 0⟩ : Stamp).before ⟨1, 23, 59⟩ == false

-- @lesson 02-01
#guard (⟨1, 9, 59⟩ : Stamp).before ⟨1, 10, 0⟩ == true

-- @lesson 02-01
#guard (⟨1, 10, 0⟩ : Stamp).before ⟨1, 9, 59⟩ == false

-- @lesson 02-01
#guard (⟨1, 10, 5⟩ : Stamp).before ⟨1, 10, 6⟩ == true

-- @lesson 02-01
#guard (⟨1, 10, 6⟩ : Stamp).before ⟨1, 10, 6⟩ == false

-- @lesson 02-01
#guard (⟨0, 23, 59⟩ : Stamp).before ⟨1, 0, 0⟩ == true

/-- Witness: `before_trans` applies to three stamps of one morning. -/
-- @lesson 12-02
theorem before_trans_witness : (⟨1, 8, 0⟩ : Stamp).before ⟨1, 10, 0⟩ = true :=
  before_trans ⟨1, 8, 0⟩ ⟨1, 9, 0⟩ ⟨1, 10, 0⟩ (by decide) (by decide)

/-- Witness: `before_of_day` applies to two stamps a day apart. -/
-- @lesson 12-02
theorem before_of_day_witness : (⟨1, 23, 0⟩ : Stamp).before ⟨2, 1, 0⟩ = true :=
  before_of_day ⟨1, 23, 0⟩ ⟨2, 1, 0⟩ (by decide)

/-- Witness: `before_of_hour` applies to two stamps of one day. -/
-- @lesson 12-02
theorem before_of_hour_witness : (⟨3, 4, 59⟩ : Stamp).before ⟨3, 5, 0⟩ = true :=
  before_of_hour ⟨3, 4, 59⟩ ⟨3, 5, 0⟩ rfl (by decide)

/-- Witness: `before_of_minute` applies to two stamps of one hour. -/
-- @lesson 12-02
theorem before_of_minute_witness : (⟨3, 4, 10⟩ : Stamp).before ⟨3, 4, 11⟩ = true :=
  before_of_minute ⟨3, 4, 10⟩ ⟨3, 4, 11⟩ rfl rfl (by decide)

end Snapshots.Hidden
