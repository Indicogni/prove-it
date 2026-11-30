-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SplitPayout
Lesson 04-04, the code example's real function. An escrow service holds `locked` units of money;
on release, a fee of `feeBps` basis points (hundredths of a percent, so 10000 is 100 %) goes to
the platform and the rest to the seller. `splitPayout` returns the pair (seller payout, fee).
Rewritten from the course's earlier version (salvage index: "`splitPayout` explicit `have` steps").
Lesson 04-04 reasons about it through named facts; chapter 07 has the arithmetic tactic that
proves those facts from the definition.
-/
namespace SplitPayout

/-- Seller payout and fee for `locked` units at `feeBps` basis points. Division rounds down. -/
def splitPayout (locked feeBps : Nat) : Nat × Nat :=
  let fee := locked * feeBps / 10000
  (locked - fee, fee)

/-- info: (9750, 250) -/
#guard_msgs in
#eval splitPayout 10000 250

-- The fee rounds down: 999 * 25 / 10000 is 2.4975, and `Nat` division keeps 2.
/-- info: (997, 2) -/
#guard_msgs in
#eval splitPayout 999 25

-- A fee rate above 100 % takes more than is locked; `Nat` subtraction then stops at 0, so the
-- two parts no longer add up to `locked`. The cap `feeBps ≤ 10000` is what rules this out.
/-- info: (0, 150) -/
#guard_msgs in
#eval splitPayout 100 15000

end SplitPayout
