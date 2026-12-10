-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CoreDeprecation
Lesson 42-04: two names from Lean's own library that older code, older tutorials and some AI
answers still use. On the course's pinned Lean, both still work. What does Lean add?
-/
namespace CoreDeprecation

/--
warning: `Nat.lt_succ` has been deprecated: Use `Nat.lt_succ_iff` instead

Note: `Nat.lt_succ_iff` is protected. References to this constant must include its prefix `Nat` even when inside its namespace.

Hint: Replace the deprecated name:
  Nat.lt_succ_̲i̲f̲f̲
-/
#guard_msgs in
example (m n : Nat) (h : m ≤ n) : m < n + 1 :=
  Nat.lt_succ.mpr h

/--
warning: `List.take_succ` has been deprecated: Use `List.take_add_one` instead

Hint: Replace the deprecated name:
  List.take_s̵u̵c̵c̵a̲d̲d̲_̲o̲n̲e̲
-/
#guard_msgs in
example (l : List Nat) (i : Nat) : l.take (i + 1) = l.take i ++ l[i]?.toList :=
  List.take_succ

/-- The same two facts under their current names: no message. -/
example (m n : Nat) (h : m ≤ n) : m < n + 1 :=
  Nat.lt_succ_iff.mpr h

example (l : List Nat) (i : Nat) : l.take (i + 1) = l.take i ++ l[i]?.toList :=
  List.take_add_one

end CoreDeprecation
