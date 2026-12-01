-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GrindInstances
Lesson 10-03. Which instances of the rule `hf` does `grind` write on its board while it proves that
three steps of two add six? A trace option asks `grind` to print each instance that e-matching
produces, and `#guard_msgs` pins the list.
-/
namespace GrindInstances

/--
trace: [grind.ematch.instance] hf: f (0 + 1) = f 0 + 2
[grind.ematch.instance] hf: f (3 + 1) = f 3 + 2
[grind.ematch.instance] hf: f (2 + 1) = f 2 + 2
[grind.ematch.instance] hf: f (4 + 1) = f 4 + 2
[grind.ematch.instance] hf: f (1 + 1) = f 1 + 2
-/
#guard_msgs in
set_option trace.grind.ematch.instance true in
theorem three_steps (f : Nat → Nat) (hf : ∀ n, f (n + 1) = f n + 2) : f 3 = f 0 + 6 := by
  grind

end GrindInstances
