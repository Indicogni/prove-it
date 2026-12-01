-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ProtectedInside
Lesson 01-06: outside `Wallet`, a protected `Wallet.add` needs its `Wallet.` prefix. Does it need
the prefix inside `namespace Wallet` too?
-/
namespace ProtectedInside

namespace Wallet

/-- Add an amount to a balance. -/
protected def add (balance amount : Nat) : Nat := balance + amount

/-- error: Unknown identifier `add` -/
#guard_msgs in
#eval add 10 5

/-- info: 15 -/
#guard_msgs in
#eval Wallet.add 10 5

end Wallet

end ProtectedInside
