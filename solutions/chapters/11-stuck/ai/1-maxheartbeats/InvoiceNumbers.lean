-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# InvoiceNumbers
AI item 11-ai1. The billing service numbers its invoices: the first one is 1000, and each next
one is 3 more. An assistant was asked for a proof of the number on one invoice far down the line.
Its proof is in the GAP region of `invoiceNo_3000`, as it shipped, and the file builds. Is it a
proof you would keep?
-/
namespace InvoiceNumbers

/-- The number printed on invoice `n`, counting from 0: invoice 0 is number 1000, and each next
invoice is 3 more than the one before. -/
def invoiceNo : Nat → Nat
  | 0 => 1000
  | n + 1 => invoiceNo n + 3

-- >>> GAP helpers (optional): your own lemmas
theorem invoiceNo_eq (n : Nat) : invoiceNo n = 1000 + 3 * n := by
  induction n with
  | zero => rfl
  | succ k ih =>
    show invoiceNo k + 3 = 1000 + 3 * (k + 1)
    omega
-- <<< GAP helpers

/-- Invoice 3000 carries the number 10000. -/
theorem invoiceNo_3000 : invoiceNo 3000 = 10000 := by
  -- >>> GAP g1 (ai): the assistant's proof, as it shipped. Judge it, then repair it. -- @shipped
  rw [invoiceNo_eq]
  -- <<< GAP g1

end InvoiceNumbers
