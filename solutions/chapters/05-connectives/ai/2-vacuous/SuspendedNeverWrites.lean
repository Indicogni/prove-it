-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SuspendedNeverWrites
AI item 05-ai2. An assistant's "safety" theorem about sessions, copied unchanged from
`output/Proof.lean.txt`, followed by the two theorems you write: the evidence that the
assistant's hypotheses contradict each other, and a corrected statement with an honest proof.
It leaves out what a session is: the conditions are bare propositions.
-/
namespace SuspendedNeverWrites

/-- The assistant's theorem, as it reported it: "a suspended session can never write".
`active`, `suspended` and `canWrite` are conditions on one session. Read the hypotheses
before you read the proof. -/
theorem suspended_never_writes (active suspended canWrite : Prop)
    (hActive : active) (hSuspended : suspended)
    (activeRule : active → ¬suspended) (writeRule : canWrite → active) : ¬canWrite := by
  exfalso
  exact activeRule hActive hSuspended

-- >>> GAP g1 (ai): the evidence. Show that the assistant's hypotheses cannot all hold.
theorem session_hyps_clash (active suspended canWrite : Prop)
    (hActive : active) (hSuspended : suspended)
    (activeRule : active → ¬suspended) (writeRule : canWrite → active) : False := by
  exact activeRule hActive hSuspended
-- <<< GAP g1

-- >>> GAP g2 (ai): the corrected statement drops `hActive`. Prove it from writing, not from a clash.
theorem suspended_never_writes_fixed (active suspended canWrite : Prop)
    (hSuspended : suspended)
    (activeRule : active → ¬suspended) (writeRule : canWrite → active) : ¬canWrite := by
  intro hWrite
  exact activeRule (writeRule hWrite) hSuspended
-- <<< GAP g2

/-- A witness for the corrected statement: `suspended_never_writes_fixed` applied to a suspended
session that is not active and cannot write (`active := False`, `suspended := True`,
`canWrite := False`). Lean puts the values into every hypothesis, and each `decide` proves one of
them there: `hSuspended`, `activeRule`, `writeRule`. -/
theorem fixed_witness : ¬False :=
  suspended_never_writes_fixed False True False (by decide) (by decide) (by decide)

end SuspendedNeverWrites
