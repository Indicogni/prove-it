-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EqualsDoesNotChain
Lesson 43-02: Lean's own `=` is declared with `infix` at level 50, neither left- nor
right-associative. What happens to a chain of two equals signs? The sidecar
`EqualsDoesNotChain.check.toml` records what Lean reports.
-/
namespace EqualsDoesNotChain

/-- One equals sign. -/
theorem two_plus_two : 2 + 2 = 4 := rfl

/-- Two equals signs in a row. -/
theorem chained : 2 + 2 = 4 = True := by
  sorry

end EqualsDoesNotChain
