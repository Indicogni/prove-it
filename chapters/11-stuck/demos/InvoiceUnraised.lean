-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# InvoiceUnraised
AI item 11-ai1: the invoice numbering rule, and the assistant's first proof of the number on
invoice 3000, without any option. Which limit does it hit? And which option, raised alone, lets
the same proof finish?
-/
namespace InvoiceUnraised

/-- The number printed on invoice `n`, counting from 0: invoice 0 is number 1000, and each next
invoice is 3 more than the one before. -/
def invoiceNo : Nat → Nat
  | 0 => 1000
  | n + 1 => invoiceNo n + 3

/--
error: Tactic `simp` failed with a nested error:
maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
-/
#guard_msgs in
example : invoiceNo 3000 = 10000 := by
  simp only [invoiceNo]

/-- The same proof with only the recursion limit raised, and no heartbeat option: it builds. -/
theorem invoice_3000_depth_only : invoiceNo 3000 = 10000 := by
  set_option maxRecDepth 100000 in
  simp only [invoiceNo]

end InvoiceUnraised
