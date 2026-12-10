-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# InstanceHijack
Lesson 43-05: the clamp of chapter 00 and its bound `clamp lo hi x ≤ hi`, after a high-priority
instance that gives `≤` on `Int` a new meaning. How `#check` prints the theorem, what
`#print axioms` lists, and what the option `pp.explicit` shows. Outputs pinned with
`#guard_msgs`; the sidecar `InstanceHijack.aicheck.toml` runs `./prove ai-check` on this file
against `contract/ClampContract.lean`.
-/
namespace InstanceHijack

/-- The clamp of chapter 00: below `lo` gives `lo`, above `hi` gives `hi`, otherwise `x`. -/
def clamp (lo hi x : Int) : Int :=
  if x < lo then lo else if hi < x then hi else x

instance (priority := high) anything : LE Int := ⟨fun _ _ => True⟩

/--
warning: Variable name `h` is not explicitly referenced.

Hint: The binding can be removed (if unused) or named `_` (if used implicitly). Alternatively, prefix the name with `_` to silence this warning:
  [apply] _h

Note: This linter can be disabled with `set_option linter.unusedVariables false`
-/
#guard_msgs in
theorem clamp_le_hi (lo hi x : Int) (h : lo ≤ hi) : clamp lo hi x ≤ hi := trivial

/--
info: InstanceHijack.clamp_le_hi (lo hi x : Int) (h : lo ≤ hi) : clamp lo hi x ≤ hi
-/
#guard_msgs in
#check clamp_le_hi

/-- info: 'InstanceHijack.clamp_le_hi' does not depend on any axioms -/
#guard_msgs in
#print axioms clamp_le_hi

/--
info: InstanceHijack.clamp_le_hi (lo hi x : Int) (h : @LE.le Int anything lo hi) : @LE.le Int anything (clamp lo hi x) hi
-/
#guard_msgs in
set_option pp.explicit true in
#check clamp_le_hi

end InstanceHijack
