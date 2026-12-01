-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LimitHid
A teammate's statement about a request limit. The parameter `limit` comes with
`h : limit ≤ 100`, and the statement after the colon binds a second `limit` with `∀`. After
`intro limit`, which `limit` is `h` about, and which one does the goal ask about?
-/
namespace LimitHid

theorem under_limit (limit : Nat) (h : limit ≤ 100) : ∀ limit : Nat, limit ≤ 100 := by
  intro limit -- @at s1 -- @safe
  sorry

end LimitHid
