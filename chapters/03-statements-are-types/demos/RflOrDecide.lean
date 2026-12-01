-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RflOrDecide
Lesson 03-01. `2 ≤ 10` is a true statement about fixed values. Can `rfl` prove it? Check the file
and read the message. Then the same question for `5 ≤ 5`, whose two sides are the same number;
the comment above it is what Lean printed, locked in by `#guard_msgs`.
-/
namespace RflOrDecide

example : 2 ≤ 10 := by
  rfl

/--
error: Tactic `rfl` failed: No `[refl]` lemma registered for relation
  LE.le

Hint: Add the `[refl]` attribute to reflexivity lemmas for `LE.le` to use this tactic

⊢ 5 ≤ 5
-/
#guard_msgs in
example : 5 ≤ 5 := by
  rfl

end RflOrDecide
