-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace FreeShipping.Hidden

-- 5000 cents exactly ships free: the rule says "at least".
-- @lesson 22-01
theorem edge_free : exec 10 checkout { subtotal := 5000, shipping := 0, total := 0 }
    = some { subtotal := 5000, shipping := 0, total := 5000 } := by
  decide

-- One cent less pays for shipping.
-- @lesson 22-01
theorem edge_paid : exec 10 checkout { subtotal := 4999, shipping := 0, total := 0 }
    = some { subtotal := 4999, shipping := 499, total := 5498 } := by
  decide

-- A leftover shipping fee from an earlier cart is replaced, not kept.
-- @lesson 22-01
theorem leftover : exec 10 checkout { subtotal := 6000, shipping := 499, total := 7 }
    = some { subtotal := 6000, shipping := 0, total := 6000 } := by
  decide

end FreeShipping.Hidden
