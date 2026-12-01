-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NamesInScope
Three questions about names. Does the name of a bound variable change a statement? What does the
proof state call a variable you introduce without naming it? And may a statement mention a name
that nothing binds?
-/
namespace NamesInScope

/-- Two spellings of one statement, compared by `rfl`. -/
theorem same_statement : (∀ x : Nat, x < x + 1) = (∀ y : Nat, y < y + 1) := rfl

/-- `intro` with no name: read the state at `s1`. -/
theorem nameless : ∀ n : Nat, n < n + 1 := by
  intro -- @at s1 -- @safe
  exact Nat.lt_add_one _ -- @at s2 -- @safe

/--
error: Unknown identifier `x`

Note: It is not possible to treat `x` as an implicitly bound variable here because the `autoImplicit` option is set to `false`.
-/
#guard_msgs in
example : x > 0 := by
  sorry

end NamesInScope
