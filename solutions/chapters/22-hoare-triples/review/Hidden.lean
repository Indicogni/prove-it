-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace BudgetGuard.Hidden

-- The contract the ticket asks for: the loop this PR ships, with the guard's pre- and
-- postcondition. It fails unless `spend_within_budget` states exactly this, up to unfolding.
-- @lesson 22-02
theorem spend_contract :
    Triple (fun s => s.spent ≤ s.budget) spendLoop (fun s => s.spent ≤ s.budget) :=
  spend_within_budget

end BudgetGuard.Hidden
