-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TransferEvidence
Maintainer evidence for `ANSWERS.md` (not a learner file): each probe's answer as a check that
builds. Checked by `./prove check` with `TransferEvidence.check.toml` (`expect = "pass"`).
-/
namespace TransferEvidence

/-! ## Probe 1: a bare `simp` leaves a different goal when the library drops a tag -/
def rate (tier : Nat) : Nat := 10 * tier

def bill (tier hours : Nat) : Nat := rate tier * hours

theorem bill_zero (t : Nat) : bill t 0 = 0 := by simp [bill]

namespace VersionOne
attribute [local simp] bill_zero

/-- Version 1: `bill_zero` is a simp lemma, and the teammate's proof passes. -/
example (t a : Nat) (h : a = 5) : bill t 0 + a + 0 = 5 := by
  simp
  exact h
end VersionOne

/-- Version 2: `simp` still makes progress, and leaves `bill t 0 + a = 5`, which `h` does not fit. -/
example (t a : Nat) (h : a = 5) : bill t 0 + a + 0 = 5 := by
  simp
  fail_if_success exact h
  fail_if_success omega
  rw [bill_zero]
  omega

/-- The stable version names its lemmas and passes against both. -/
example (t a : Nat) (h : a = 5) : bill t 0 + a + 0 = 5 := by
  simp only [bill_zero, Nat.add_zero, Nat.zero_add]
  exact h

/-! ## Probe 2: a definition through `Classical.choose` cannot be compiled -/
def healthy (s : Nat) : Prop := s % 2 = 0

/--
error: failed to compile definition, consider marking it as 'noncomputable' because it depends on 'Classical.choose', which is 'noncomputable'
-/
#guard_msgs in
def pickServer (h : ∃ s, healthy s) : Nat := Classical.choose h

/-- Marked `noncomputable`, it is accepted for use in proofs. -/
noncomputable def pickServer' (h : ∃ s, healthy s) : Nat := Classical.choose h

theorem pickServer'_healthy (h : ∃ s, healthy s) : healthy (pickServer' h) :=
  Classical.choose_spec h

end TransferEvidence
