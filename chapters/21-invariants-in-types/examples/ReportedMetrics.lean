-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ReportedMetrics
Lesson 21-03, the casts section. The edge service counts in natural numbers (`Nat`), and a
monitoring API reports the same counts as signed integers (`Int`). Each theorem below says that a
fact about the counts survives the cast. Which tactic moves the casts, and what does each one leave
behind? Nothing here models the monitoring API itself.
-/
namespace ReportedMetrics

-- A queue held 5 requests and now holds 3. What is the change, `3 - 5`, on `Nat` and on `Int`?
#eval (3 : Nat) - 5 -- @at natDelta

#eval (3 : Int) - 5 -- @at intDelta

/-- One queue's length, reported as an `Int`, is below its capacity, reported the same way; so the
length is below the capacity. Does `omega` read the casts? -/
theorem room_left (len cap : Nat) (h : (len : Int) < (cap : Int)) : len < cap := by
  omega -- @at m1

/-- Every reported length is below the capacity, so every length is. The fact sits under a `∀`. -/
theorem lengths_below (lengths : List Nat) (cap : Nat)
    (h : ∀ x ∈ lengths, (x : Int) < (cap : Int)) : ∀ x ∈ lengths, x < cap := by
  exact_mod_cast h -- @at m2

/-- A batch of `count` records of `size` bytes each, plus a `header` of bytes, reported as an
`Int`. The dashboard subtracts the payload, computed from the reported count and size. What is
left? `push_cast` moves the casts onto the variables; what goal does it leave for `omega`? -/
theorem batch_header (count size header : Nat) :
    ((count * size + header : Nat) : Int) - (count : Int) * (size : Int) = (header : Int) := by
  push_cast -- @at m3
  omega -- @at m4

/-- The same goal with `omega` alone: does it move the casts itself? -/
theorem batch_header' (count size header : Nat) :
    ((count * size + header : Nat) : Int) - (count : Int) * (size : Int) = (header : Int) := by
  omega

/-- The bytes of a batch, `count * size`, reported as an `Int`, are the product of the reported
count and size. Closed by one tactic. -/
theorem batch_bytes' (count size : Nat) :
    ((count * size : Nat) : Int) = (count : Int) * (size : Int) := by
  norm_cast -- @at m5

end ReportedMetrics
