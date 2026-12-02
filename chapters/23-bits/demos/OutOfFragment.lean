-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.Tactic.BVDecide
/-!
# OutOfFragment
Lessons 23-03 and 23-05: a true claim about `.toNat`, the natural-number value of a 64-bit word.
It mentions bits only through `.toNat`. Can `bv_decide` turn it into a problem about bits?
-/
namespace OutOfFragment

/--
error: None of the hypotheses are in the supported BitVec fragment after applying preprocessing.
There are three potential reasons for this:
1. If you are using custom BitVec constructs simplify them to built-in ones.
2. If your problem is using only built-in ones it might currently be out of reach.
   Consider expressing it in terms of different operations that are better supported.
3. The original goal was reduced to False and is thus invalid.
-/
#guard_msgs in
theorem toNat_bound (a : UInt64) : a.toNat < 2 ^ 64 := by
  bv_decide

end OutOfFragment
