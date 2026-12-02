-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# ErasedAtRunTime
Lesson 21-04, a deeper fold. `shardOf` takes the shard count as a positive number: a value of a
subtype, a number together with a proof. The compiler prints the low-level code it produces for
`shardOf`. How many arguments does that code take, and what is left of the proof?
Read-only: the option that prints compiler output is not part of the course.
-/
namespace ErasedAtRunTime

/--
trace: [Compiler.IR] [result]
    def ErasedAtRunTime.shardOf (x_1 : @& tobj) (x_2 : @& tobj) : tobj :=
      let x_3 : tobj := Nat.mod x_1 x_2;
      ret x_3
    def ErasedAtRunTime.shardOf._boxed (x_1 : tobj) (x_2 : tobj) : tobj :=
      let x_3 : tobj := ErasedAtRunTime.shardOf x_1 x_2;
      dec x_2;
      dec x_1;
      ret x_3
-/
#guard_msgs in
set_option trace.compiler.ir.result true in
def shardOf (key : Nat) (shards : {n : Nat // 0 < n}) : Nat := key % shards.val

end ErasedAtRunTime
