-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WfNoCompute
Lesson 24-04's fold on LEB128's `fuel`. Write the LEB128 encoder without a budget, recursing on
`n / 128`, and Lean finds the termination proof by itself. Can `decide` and `rfl` then evaluate
it on 300? Can `decide +kernel` (23-05)? Can the compiled program?
-/
namespace WfNoCompute

/-- LEB128 without a budget: the recursive call is on `n / 128`, which is smaller than `n` when
`n` is 128 or more. -/
def encodeWf (n : Nat) : List UInt8 :=
  if n < 128 then [UInt8.ofNat n]
  else UInt8.ofNat (n % 128 + 128) :: encodeWf (n / 128)

#eval encodeWf 300 -- @at evalWf

/--
error: Tactic `decide` failed to reduce
  @decide (encodeWf 300 = [172, 2]) (instDecidableEqList (encodeWf 300) [172, 2])
to `true` or `false`.

After unfolding the instance `instDecidableEqList`, reduction got stuck at
  match encodeWf 300 with
  | [] =>
    match [172, 2] with
    | [] => isTrue ⋯
    | head :: tail => isFalse ⋯
  | a :: as =>
    match [172, 2] with
    | [] => isFalse ⋯
    | b :: bs =>
      match decEq a b with
      | { decide := true, reflects_decide := hab } =>
        match as.hasDecEq bs with
        | { decide := true, reflects_decide := habs } => isTrue ⋯
        | { decide := false, reflects_decide := nabs } => isFalse ⋯
      | { decide := false, reflects_decide := nab } => isFalse ⋯
-/
#guard_msgs in
example : encodeWf 300 = [172, 2] := by
  decide

/--
error: Tactic `rfl` failed: The left-hand side
  encodeWf 300
is not definitionally equal to the right-hand side
  [172, 2]

⊢ encodeWf 300 = [172, 2]
-/
#guard_msgs in
example : encodeWf 300 = [172, 2] := by
  rfl

theorem encodeWf_300 : encodeWf 300 = [172, 2] := by
  decide +kernel

end WfNoCompute
