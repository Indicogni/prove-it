-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Maintainer note (protected). The helper must state what the README asks: what remains after a
-- charge, in terms of what remained and the charge. A vacuous helper (for example one whose right
-- side repeats its left side) satisfies names_used but not this check. Up to linear arithmetic,
-- any equivalent statement with the arguments (n q) passes.
namespace SealAndSurvive.Hidden
open QuotaSealed Quota

/-- The learner's `remaining_charge` says what a charge does to what remains. -/
-- @lesson 42-02
theorem remaining_charge_states (n : Nat) (q : Quota) :
    (q.charge n).remaining = q.remaining - n := by
  have h := SealAndSurvive.remaining_charge n q
  omega

end SealAndSurvive.Hidden
