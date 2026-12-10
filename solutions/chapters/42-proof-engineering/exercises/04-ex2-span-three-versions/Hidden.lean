-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Maintainer note (protected). The README names the two helpers merge_charges and
-- remaining_le_limit'; these checks pin what they state, so a vacuous helper cannot stand in.
namespace SpanThreeVersions.Hidden
open QuotaLib Quota

/-- The learner's `merge_charges`: two charges are one charge of the sum. -/
-- @lesson 42-04
theorem merge_charges_states (a b : Nat) (q : Quota) :
    (q.charge a).charge b = q.charge (a + b) :=
  SpanThreeVersions.merge_charges a b q

/-- The learner's `remaining_le_limit'`: what remains is at most the limit. -/
-- @lesson 42-04
theorem remaining_le_limit'_states (q : Quota) : q.remaining ≤ q.limit :=
  SpanThreeVersions.remaining_le_limit' q

end SpanThreeVersions.Hidden
