-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SubtypeIsNotNat
Lesson 40-00. `three` is a positive divisor, a value of `{d : Nat // 0 < d}`. Every number in the
subset `{d | 0 < d}` is a natural number. Is `three` one, so that `three + 1` is a `Nat` with no
conversion?
-/
namespace SubtypeIsNotNat

/-- A divisor that is safe to divide by: a number with a proof that it is not zero. -/
def three : {d : Nat // 0 < d} := ⟨3, by decide⟩

/-- info: three.val + 1 : Nat -/
#guard_msgs in
#check (three + 1 : Nat)

/--
error: failed to synthesize instance of type class
  HAdd { d // 0 < d } Nat ?m.5

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
---
info: three + 1 : ?m.5
-/
#guard_msgs in
#check three + 1

end SubtypeIsNotNat
