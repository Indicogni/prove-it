-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# HiddenNative
Lesson 43-05: a tactic macro `fast` whose expansion is `native_decide`, which evaluates a
decision procedure as compiled code instead of in the kernel. What Lean says while reading the
theorem, and what `#print axioms` lists. Read-only: `native_decide` is never written in graded
work. Shown in a `:::deeper` fold only. Output pinned with `#guard_msgs`.
-/
namespace HiddenNative

/-- `fast` stands for `native_decide`. -/
macro "fast" : tactic => `(tactic| native_decide)

#guard_msgs in
theorem big_power : 2 ^ 20 = 1048576 := by fast

#print axioms big_power

end HiddenNative
