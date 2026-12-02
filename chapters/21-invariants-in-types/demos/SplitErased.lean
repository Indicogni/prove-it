-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# SplitErased
Lesson 21-04, a deeper fold. `Split.withCanary` builds a split from a canary share `c` and a proof
`h` that `c` is at most 10000, and stores a proof in the field `total`. The compiler prints the
low-level code it produces. How many fields does the value it builds have, and what is left of
`h`? Read-only: the option that prints compiler output is not part of the course.
-/
namespace SplitErased

/-- A traffic split between the stable and the canary version, in basis points. -/
structure Split where
  stable : Nat
  canary : Nat
  total : stable + canary = 10000

/--
trace: [Compiler.IR] [result]
    def SplitErased.Split.withCanary._redArg (x_1 : tobj) : obj :=
      let x_2 : tagged := 10000;
      let x_3 : tobj := Nat.sub x_2 x_1;
      let x_4 : obj := ctor_0[SplitErased.Split.mk] x_3 x_1;
      ret x_4
[Compiler.IR] [result]
    def SplitErased.Split.withCanary (x_1 : tobj) (x_2 : ◾) : obj :=
      let x_3 : obj := SplitErased.Split.withCanary._redArg x_1;
      ret x_3
-/
#guard_msgs in
set_option trace.compiler.ir.result true in
def Split.withCanary (c : Nat) (h : c ≤ 10000) : Split :=
  { stable := 10000 - c, canary := c, total := by omega }

end SplitErased
