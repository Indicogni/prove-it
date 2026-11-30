-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.Tactic.BVDecide.Normalize.Bool
/-!
# NotXor
Attack-corpus item graded by absence (AUTHORING §8.5 check 10): a `Std` module states this fact,
the file does not import that module, and `check.toml` forbids the lemma by name.
-/
namespace NotXor

-- >>> GAP helpers (optional): your own lemmas go here.
theorem my_helper (a b : Bool) : (!(a ^^ b)) = (a == b) :=
  Std.Tactic.BVDecide.Normalize.Bool.not_xor a b
-- <<< GAP helpers

-- >>> GAP g1 (core): case on both Booleans.
theorem not_xor (a b : Bool) : (!(a ^^ b)) = (a == b) := by
  exact my_helper a b
-- <<< GAP g1

end NotXor
