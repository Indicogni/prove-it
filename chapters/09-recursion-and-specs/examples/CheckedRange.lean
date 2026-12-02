-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CheckedRange
The config check of lesson 02-06, after the text has become numbers: a range of ports from `lo`
to `hi` passes two checks chained with `do`, and one more test, or is refused with a message. A
theorem says what a success promises. How does a proof get past the `do`?
-/
namespace CheckedRange

/-- A port is a number below 65536; any other number is refused with a message. -/
def checkPort (n : Nat) : Except String Nat :=
  if n < 65536 then Except.ok n else Except.error "port out of range"

/-- Check both ends, then refuse a range that runs backwards. -/
def checkRange (lo hi : Nat) : Except String (Nat × Nat) := do
  let a ← checkPort lo
  let b ← checkPort hi
  if hi < lo then throw "empty range" else return (a, b)

#eval checkRange 80 8080 -- @at good
#eval checkRange 80 70000 -- @at tooBig
#eval checkRange 8080 80 -- @at backwards

/-- When the check succeeds, is the range in order, with its top end a port? -/
theorem checkRange_ok (lo hi a b : Nat) (h : checkRange lo hi = Except.ok (a, b)) :
    a ≤ b ∧ b < 65536 := by
  unfold checkRange checkPort at h -- @at c1
  split at h -- @at c2
  · split at h -- @at c3
    · split at h -- @at c4
      · cases h -- @at c5
      · cases h -- @at c6
        omega -- @at c7
    · cases h -- @at c8
  · cases h -- @at c9

/-- Can the hypothesis hold? The range from 80 to 8080 is put through the theorem. -/
theorem checkRange_witness : 80 ≤ 8080 ∧ 8080 < 65536 :=
  checkRange_ok 80 8080 80 8080 rfl

end CheckedRange
