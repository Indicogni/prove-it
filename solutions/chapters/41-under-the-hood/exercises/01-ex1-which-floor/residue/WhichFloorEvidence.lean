-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WhichFloorEvidence
Maintainer evidence for the protected answers of 41-01-ex1 (not a learner file): what `#check`
prints for each term the item asks about. Checked by `./prove check` with
`WhichFloorEvidence.check.toml`.
-/
namespace WhichFloorEvidence

/-- info: Nat × Prop : Type -/
#guard_msgs in
#check Nat × Prop

/-- info: Option Type : Type 1 -/
#guard_msgs in
#check Option Type

/-- info: Nat → Type : Type 1 -/
#guard_msgs in
#check Nat → Type

/-- info: ∀ (p : Prop), p ∨ ¬p : Prop -/
#guard_msgs in
#check (p : Prop) → p ∨ ¬p

/-- info: (α : Type) → List α → Prop : Type 1 -/
#guard_msgs in
#check (α : Type) → List α → Prop

/-- info: ∀ (α : Type), List α = List α : Prop -/
#guard_msgs in
#check ∀ α : Type, List α = List α

/-- info: Type 2 : Type 3 -/
#guard_msgs in
#check Sort 3

end WhichFloorEvidence
