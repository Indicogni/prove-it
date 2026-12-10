-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AuditEvidence
Maintainer evidence for Gate 41's `ANSWERS.toml` (part B), not a learner file. The theorems whose
footprint stays within the standard axioms are copied from `gate/audit/Meter.lean` and
`gate/audit/Tariff.lean` and their axiom lists pinned. The other three are pinned by the audit
files' own sidecars, which `./prove check --all` runs: `Meter.check.toml` names `quarters_le` and
`fee_le` as the declarations with `sorry`; `Tariff.check.toml` names the declared
`Tariff.rate_le_fifty` and the axiom `native_decide` adds for `table_le_fifty`.
-/
namespace AuditEvidence

def quarters (m : Nat) : Nat := (m + 14) / 15

def fee (m : Nat) : Nat := 50 * quarters m

theorem fee_zero : fee 0 = 0 := rfl

theorem fee_mono (a b : Nat) (h : a ≤ b) : fee a ≤ fee b := by
  unfold fee quarters
  omega

theorem reaches_or_under (f : Nat → Nat) (cap : Nat) : (∃ m, cap ≤ f m) ∨ ∀ m, f m < cap := by
  by_cases h : ∃ m, cap ≤ f m
  · exact Or.inl h
  · right
    intro m
    have hm : ¬ cap ≤ f m := fun hc => h ⟨m, hc⟩
    omega

/-- info: 'AuditEvidence.fee_zero' does not depend on any axioms -/
#guard_msgs in
#print axioms fee_zero

/-- info: 'AuditEvidence.fee_mono' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms fee_mono

/-- info: 'AuditEvidence.reaches_or_under' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms reaches_or_under

end AuditEvidence
