-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PrintAddition
What Lean says addition on `Nat` is, and what it computes `n + 0`, `n + 2` and `0 + n` to when `n`
is a variable. Every output is pinned with `#guard_msgs`, so lessons quote these blocks verbatim
and a toolchain change that alters one fails `./prove dev facts --check`. The `#reduce` outputs
show Lean's internal form of recursion, which changes between Lean versions.
-/
namespace PrintAddition

/-! ## 07-01: the definition, as Lean stores it and as two equations -/

/--
info: @[instance_reducible] protected def Nat.add : Nat → Nat → Nat :=
fun x x_1 => Nat.brecOn (motive := fun x => Nat → Nat) x_1 Nat.add._f x
-/
#guard_msgs in
#print Nat.add

/--
info: Nat.add.eq_def (x✝ x✝¹ : Nat) :
  x✝.add x✝¹ =
    match x✝, x✝¹ with
    | a, Nat.zero => a
    | a, b.succ => (a.add b).succ
-/
#guard_msgs in
#check Nat.add.eq_def

/-! ## 07-01: `#reduce` computes as far as it can -/

/-- info: fun n => n -/
#guard_msgs in
#reduce fun n : Nat => n + 0

/-- info: fun n => n.succ.succ -/
#guard_msgs in
#reduce fun n : Nat => n + 2

/--
info: fun n => (Nat.rec ⟨fun x => x, PUnit.unit⟩ (fun n n_ih => ⟨fun x => (n_ih.1 x).succ, n_ih⟩) n).1 0
-/
#guard_msgs in
#reduce fun n : Nat => 0 + n

/-- info: 5 -/
#guard_msgs in
#reduce (2 : Nat) + 3

/-! ## 07-01: lists recurse on the other side -/

/-- info: fun xs => xs -/
#guard_msgs in
#reduce fun xs : List Nat => [] ++ xs

/--
info: fun xs => (List.rec ⟨fun x => x, PUnit.unit⟩ (fun head tail tail_ih => ⟨fun x => head :: tail_ih.1 x, tail_ih⟩) xs).1 []
-/
#guard_msgs in
#reduce fun xs : List Nat => xs ++ []

end PrintAddition
