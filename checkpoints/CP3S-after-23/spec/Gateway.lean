-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Gateway
Checkpoint CP3-S, blank-page item (code). An API gateway looks up the backend for each request in
its routing table, and reserves memory pages for each request body. Part A: you write `spec`, what
any routing lookup must do, and prove it for the supplied `route`. Part B: you repair the page count,
which wraps at 64 bits, and prove the repair right for every size. The task is in `README.md` next
to this file.
-/
namespace Gateway

/-! ## Part A: the routing table -/

/-- The backend for route `r`: the first entry of the table, a list of `(route, backend)` pairs,
whose route is `r`; `none` when no entry has route `r`. -/
def route (r : Nat) : List (Nat × Nat) → Option Nat
  | [] => none
  | e :: rest => if e.1 = r then some e.2 else route r rest

-- >>> GAP s1 (checkpoint): sound, and complete, for every route and every table
def spec (f : Nat → List (Nat × Nat) → Option Nat) : Prop :=
  sorry -- GAP
-- <<< GAP s1

/-! ## Part B: pages for a request body -/

/-- The shipped page count: the number of 4096-byte pages that hold `n` bytes, rounded up. The sum
`n + 4095` is computed at 64 bits. -/
def pagesNaive (n : UInt64) : UInt64 := (n + 4095) / 4096

-- >>> GAP s2 (checkpoint): the page count at 64 bits, right for every size
def pages (n : UInt64) : UInt64 :=
  sorry -- GAP
-- <<< GAP s2

-- >>> GAP helpers (checkpoint): your own lemmas; you may leave this region empty
-- <<< GAP helpers

theorem spec_ref : spec route := by
  -- >>> GAP g1 (checkpoint): prove your statement for `route`
  sorry -- GAP
  -- <<< GAP g1

theorem pagesNaive_wraps : ∃ n : UInt64, (pagesNaive n).toNat * 4096 < n.toNat := by
  -- >>> GAP g2 (checkpoint): a size whose shipped page count is too small to hold it
  sorry -- GAP
  -- <<< GAP g2

theorem pages_toNat (n : UInt64) : (pages n).toNat = (n.toNat + 4095) / 4096 := by
  -- >>> GAP g3 (checkpoint): your page count is the true page count, for every 64-bit size
  sorry -- GAP
  -- <<< GAP g3

end Gateway
