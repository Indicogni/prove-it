-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Sides
Planted value item (Phase 5): the learner writes a function; hidden `#guard a == b` checks print
what each side evaluated to, and a `-- @msg` tag gives one check the course's own words.
-/
namespace Sides

/-- The `n`-th triangle number, `0 + 1 + ⋯ + n`. -/
def triangle (n : Nat) : Nat :=
  -- >>> GAP g1 (warm-up): a formula or a recursion
  n * (n + 1) / 2 + (if n == 0 then 1 else 0)
  -- <<< GAP g1

end Sides
