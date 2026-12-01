-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace Refund.Hidden
open Refund

-- No payment and no fee: nothing is paid back and nothing is owed.
-- @lesson 01-02
#guard refund 0 0 == 0

-- The fee is 5 above the payment: the customer owes 5, so the refund is 5 below zero.
-- @lesson 01-02
#guard refund 10 15 == -5

-- No fee: the whole payment comes back.
-- @lesson 01-02
#guard refund 200 0 == 200

end Refund.Hidden
