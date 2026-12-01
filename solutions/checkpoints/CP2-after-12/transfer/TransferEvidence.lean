-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TransferEvidence
Maintainer evidence for `ANSWERS.md` (not a learner file): what Lean does on the two probes.
Checked by `./prove check` with `TransferEvidence.check.toml` (`expect = "pass"`).
-/
namespace TransferEvidence

/-! ## Probe 1: false without `h` (at 3), proved by `omega` with it -/
example (n : Nat) : 2 * (n / 2) = n ∨ True := by
  fail_if_success (left; omega)
  right
  trivial
example : ¬ ∀ n : Nat, 2 * (n / 2) = n := by
  intro h
  have h3 := h 3
  revert h3
  decide
#guard 2 * (3 / 2) == 2
example (n : Nat) (h : n % 2 = 0) : 2 * (n / 2) = n := by
  omega

/-! ## Probe 2: it builds -/
theorem t : (3 : Nat) - 8 + 8 = 8 := by
  decide
#guard (3 : Nat) - 8 == 0

end TransferEvidence
