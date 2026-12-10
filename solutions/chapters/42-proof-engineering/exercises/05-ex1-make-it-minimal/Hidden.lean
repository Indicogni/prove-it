-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Maintainer note (protected). The reproduction must define `charge` as the teammate's file does
-- (demos/WithinAfterCharge.lean): a charge adds to `used` and keeps `limit`. A regex on omega's
-- message cannot see the body, so this check pins it.
namespace MakeItMinimal.Hidden

/-- `charge` adds `n` to what is used. -/
-- @lesson 42-05
theorem charge_used (n : Nat) (q : MakeItMinimal.Quota) :
    (MakeItMinimal.charge n q).used = q.used + n := rfl

/-- `charge` keeps the limit. -/
-- @lesson 42-05
theorem charge_limit (n : Nat) (q : MakeItMinimal.Quota) :
    (MakeItMinimal.charge n q).limit = q.limit := rfl

end MakeItMinimal.Hidden
