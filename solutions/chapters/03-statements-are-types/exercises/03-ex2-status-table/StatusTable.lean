-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# StatusTable
Core 03-03-ex2 (code variant). An HTTP client keeps a small table of facts about status codes: 200
and 204 are success codes, and 404 is not. One helper has a hole, and a supplied theorem is built
on it. Fill the hole, then assemble the full table from the named pieces: after the supplied facts,
Lean stops computing `isSuccess`, so the names are the only way to reach it. The file says nothing
about a real HTTP library; `isSuccess` is the course's own.
-/
namespace StatusTable

/-- `isSuccess code` is `true` for the HTTP success codes, 200 to 299. -/
def isSuccess (code : Nat) : Bool := code / 100 == 2

/-- A helper: 200 is a success code. -/
theorem ok_200 : isSuccess 200 = true :=
  -- >>> GAP g1 (core): a computation on fixed values; run it inside the proof.
  by rfl
  -- <<< GAP g1

/-- Supplied: 204 is a success code. -/
theorem ok_204 : isSuccess 204 = true := by rfl

/-- Supplied: 404 is not a success code. -/
theorem not_ok_404 : isSuccess 404 = false := by rfl

-- From here on Lean does not unfold `isSuccess` by itself, so only the named facts above prove
-- anything about it.
attribute [irreducible] isSuccess

/-- Supplied, and built on the helper: both codes are success codes. Run `./prove axioms` on this
file before and after you fill the helper, and read this theorem's line both times. -/
theorem table_ok : isSuccess 200 = true ∧ isSuccess 204 = true := ⟨ok_200, ok_204⟩

/-- The full table: the two success codes, and 404, which is not one. -/
theorem table_and_404 :
    (isSuccess 200 = true ∧ isSuccess 204 = true) ∧ isSuccess 404 = false :=
  -- >>> GAP g2 (core): one pair; each half already has a name.
  ⟨table_ok, not_ok_404⟩
  -- <<< GAP g2

end StatusTable
