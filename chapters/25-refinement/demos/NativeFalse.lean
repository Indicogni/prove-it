-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# NativeFalse
Lesson 25-04, the deeper fold: the checksum spec with the wrong fast version attached by
`@[implemented_by]`. `decide` asks the kernel; `native_decide` (lesson 23-05) runs compiled code.
Each proves its own answer about `checksum [1, 2, 3]`. Put the two side by side: what follows,
and where does the axiom list say it came from?
-/
namespace NativeFalse

/-- The fast version: one left fold over the bytes. -/
def checksumFast (bytes : List Nat) : Nat :=
  bytes.dropLast.foldl (· + ·) 0 % 256

/-- The spec. Compiled code runs `checksumFast` in its place. -/
@[implemented_by checksumFast]
def checksum : List Nat → Nat
  | [] => 0
  | b :: bs => (b + checksum bs) % 256

/-- The kernel's answer. -/
theorem kernel_says : checksum [1, 2, 3] = 6 := by
  decide

/-- The compiled program's answer. -/
theorem compiled_says : checksum [1, 2, 3] = 3 := by
  native_decide

theorem oops : False := by
  have h6 := kernel_says
  have h3 := compiled_says
  omega

#print axioms oops

end NativeFalse
