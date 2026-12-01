-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RefundMwe
Lesson 11-06: the stuck refund proof of lesson 11-01, shrunk to a file someone else can run.
It imports nothing, defines nothing, and fails the way the original failed. What was removed,
and what had to stay?
-/
namespace RefundMwe

example (balance amount cap : Nat) (h : balance ≤ cap) (hc : amount ≤ cap) :
    balance + amount ≤ cap := by
  trace_state -- @at m1
  omega -- @at m2

end RefundMwe
