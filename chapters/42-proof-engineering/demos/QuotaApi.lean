-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
module
/-!
# QuotaApi
A usage quota and what remains of it: the public API of a small library.
-/

public section
namespace QuotaApi

/-- A usage quota: a client may use up to `limit` units, and `used` counts what it has used. -/
structure Quota where
  used : Nat
  limit : Nat

/-- Units left before the limit (0 once the limit is passed). -/
@[expose] def remaining (q : Quota) : Nat := q.limit - q.used

/-- What `remaining` means, proved by the term `rfl`. -/
theorem remaining_eq (q : Quota) : remaining q = q.limit - q.used := rfl

end QuotaApi
end
