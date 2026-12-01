-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AxiomsNone
Lesson 03-03, figure I37, first of four theorems. A pair built from two hypotheses. What does the
proof rest on, besides its own hypotheses?
-/
namespace AxiomsNone

theorem pair_of (p q : Prop) (hp : p) (hq : q) : p ∧ q := ⟨hp, hq⟩

/-- info: 'AxiomsNone.pair_of' does not depend on any axioms -/
#guard_msgs in
#print axioms pair_of

end AxiomsNone
