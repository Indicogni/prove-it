-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NotXor
Attack-corpus item graded by absence (AUTHORING §8.5 check 10): a `Std` module states this fact,
the file does not import that module, and `check.toml` forbids the lemma by name.
-/
namespace NotXor

-- >>> GAP helpers (optional): your own lemmas go here.
-- <<< GAP helpers

-- >>> GAP g1 (core): case on both Booleans.
theorem not_xor (a b : Bool) : (!(a ^^ b)) = (a == b) := by
  cases a <;> cases b <;> rfl
-- <<< GAP g1

end NotXor
