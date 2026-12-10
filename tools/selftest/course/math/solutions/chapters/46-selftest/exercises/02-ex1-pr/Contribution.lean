-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import MLib
import Mathlib.Tactic.Linter.Lint
/-!
# Contribution
Selftest item for the math lens of Mastery: the learner's own definitions carry docstrings, and the
lemma must hold against both versions of the course library `MLib`.
-/
namespace Contribution

-- >>> GAP helpers (optional): your own definitions and lemmas, each with a docstring (Mathlib's standard).
/-- Half of `n`, rounded down. -/
def half (n : ℕ) : ℕ := n / 2
-- <<< GAP helpers

-- >>> GAP g1 (core): prove it with the library lemma, by a name both versions keep.
theorem half_le (n : ℕ) : n / 2 ≤ MLib.twice n := by
  have h := MLib.le_twice n
  omega
-- <<< GAP g1

end Contribution
