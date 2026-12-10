-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Mailing
Checkpoint CP4, spec item, software variant, twin. A newsletter goes to the subscribers of two
lists, and nobody may get it twice; `merge` builds the send list. Part A: you write `spec`, the
contract any such merge must meet, and prove it for the supplied `merge`. Part B, the audit of
three agents' packages, is in `VERDICTS.toml`. The task is in `README.md` next to this file.
-/
namespace Mailing

/-- `addNew sent xs`: the list `sent`, then each entry of `xs` that is not yet on the list being
built, in the order they come, so each subscriber is added the first time they come up. -/
def addNew (sent : List Nat) : List Nat → List Nat
  | [] => sent
  | x :: xs => if x ∈ sent then addNew sent xs else addNew (sent ++ [x]) xs

/-- The send list for the two subscriber lists `a` and `b`: one pass over both lists, starting
from an empty send list. -/
def merge (a b : List Nat) : List Nat := addNew [] (a ++ b)

-- >>> GAP s1 (checkpoint): every subscriber of either list once and once only, and nobody else
def spec (f : List Nat → List Nat → List Nat) : Prop :=
  ∀ q : List Nat × List Nat, f q.1 q.2 = addNew [] (q.1 ++ q.2)
-- <<< GAP s1

-- >>> GAP helpers (checkpoint): your own lemmas; you may leave this region empty
-- <<< GAP helpers

theorem spec_ref : spec merge := by
  -- >>> GAP g1 (checkpoint): prove your contract for `merge`
  intro q
  rfl
  -- <<< GAP g1

end Mailing
