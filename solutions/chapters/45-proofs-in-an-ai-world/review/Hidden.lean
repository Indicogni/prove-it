-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace QuotaFits.Hidden
open QuotaFits

/-- The drives every statement is decided on: empty, exactly at the quota, just over it, one large
file, two files that each fit and together do not, and several small files. -/
def inputs : List (List Nat) := [[], [4, 6], [6, 6], [10], [11], [3, 3, 3], [5, 6], [9]]

end QuotaFits.Hidden
