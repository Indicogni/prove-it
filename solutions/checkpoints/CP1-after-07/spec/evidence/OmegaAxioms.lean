-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OmegaAxioms
Maintainer evidence for the axioms paragraph of `checkpoints/CP1-after-07/spec/README.md` (not a
learner file): `omega` stays within the constructive list on a comparison, a negation, an `∨`
and a goal of `False`, and brings in `Classical.choice` on a goal that is an `∧`. Splitting the
`∧` first keeps it out. Checked by `./prove check` with `OmegaAxioms.check.toml`.
-/
namespace OmegaAxioms

theorem on_le (a : Nat) : a ≤ a + 1 := by omega
theorem on_or (a : Nat) : a ≤ a + 1 ∨ a = 0 := by omega
theorem on_false (a : Nat) (h : a + 1 ≤ a) : False := by omega
theorem on_and (a : Nat) : a ≤ a ∧ a ≤ a + 1 := by omega
theorem on_and_split (a : Nat) : a ≤ a ∧ a ≤ a + 1 := ⟨by omega, by omega⟩

/-- info: 'OmegaAxioms.on_le' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in #print axioms on_le
/-- info: 'OmegaAxioms.on_or' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in #print axioms on_or
/-- info: 'OmegaAxioms.on_false' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in #print axioms on_false
/-- info: 'OmegaAxioms.on_and' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms on_and
/-- info: 'OmegaAxioms.on_and_split' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in #print axioms on_and_split

end OmegaAxioms
