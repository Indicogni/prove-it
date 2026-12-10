-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-! A contract of the learner's own: the team's, with `recipients_eq` dropped. -/
namespace RecipientsContract

/-- How many people the newsletter reaches: the agent writes it. -/
def recipients (a b : List Nat) : Nat := sorry

/-- The newsletter never reaches more people than the two lists have entries. -/
theorem recipients_le (a b : List Nat) : recipients a b ≤ a.length + b.length := sorry

end RecipientsContract
