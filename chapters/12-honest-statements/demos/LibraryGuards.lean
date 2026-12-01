-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LibraryGuards
Three laws from paper arithmetic, as Lean's own library states them: `a / a = 1` on `Nat` and on
`Int`, and "subtract, then add back" on `Nat`. Read each hypothesis in parentheses. Which inputs
does it rule out, and what would the law say at those inputs without it?
-/
namespace LibraryGuards

/-- info: Nat.div_self {n : Nat} (H : 0 < n) : n / n = 1 -/
#guard_msgs in
#check Nat.div_self

/-- info: Int.ediv_self {a : Int} (H : a ≠ 0) : a / a = 1 -/
#guard_msgs in
#check Int.ediv_self

/-- info: Nat.sub_add_cancel {n m : Nat} (h : m ≤ n) : n - m + m = n -/
#guard_msgs in
#check Nat.sub_add_cancel

end LibraryGuards
