-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TrueButDifferent
Both statements in `two_truths` are true. Does `rfl` prove them equal? And in `notation_only`,
where one side writes `x > 0` and the other `0 < x`?
-/
namespace TrueButDifferent

theorem two_truths : (∀ x : Nat, x < x + 1) = (∀ x : Nat, 0 ≤ x) := rfl

theorem notation_only : (∀ x : Nat, x > 0) = (∀ x : Nat, 0 < x) := rfl

end TrueButDifferent
