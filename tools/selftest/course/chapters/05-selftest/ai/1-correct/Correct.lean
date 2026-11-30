-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
/-!
# Correct
Selftest AI item: the assistant's proof is correct, and ships in a `-- @shipped` region with its
`-- GAP` marker, so the item as shipped is in its starter state and meets `expect = "pass"`.
-/
namespace Correct

theorem swap (p q : Prop) (h : p ∧ q) : q ∧ p := by
  -- >>> GAP g1 (core): the assistant's proof. Judge it; delete the marker when you agree. -- @shipped
  obtain ⟨hp, hq⟩ := h
  exact ⟨hq, hp⟩ -- GAP
  -- <<< GAP g1

/-- Witness: `swap` at two true propositions. -/
theorem swap_witness : True ∧ True :=
  swap True True ⟨trivial, trivial⟩

end Correct
