-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# InductionIsRec
Lesson 41-02: the recursor of `Nat` with a motive that returns propositions is induction. The
same theorem twice, once with the `induction` tactic and once as a term that applies `Nat.rec`
directly. Which argument of `Nat.rec` is the base case, which is the step, and what is the
motive? Compare the two proof terms.
-/
namespace InductionIsRec

theorem zero_add_tac (n : Nat) : 0 + n = n := by
  induction n with
  | zero => rfl
  | succ k ih => rw [Nat.add_succ, ih]

theorem zero_add_rec (n : Nat) : 0 + n = n :=
  Nat.rec (motive := fun k => 0 + k = k) rfl (fun _ ih => congrArg Nat.succ ih) n

/-- The same term without `(motive := …)`: does Lean find the motive from the goal by itself? -/
theorem zero_add_inferred (n : Nat) : 0 + n = n :=
  Nat.rec rfl (fun _ ih => congrArg Nat.succ ih) n

/-- The step of `zero_add_rec`: `0 + (k + 1)` computes to `(0 + k) + 1`, so `rfl` proves it. -/
example (k : Nat) : 0 + (k + 1) = (0 + k) + 1 := rfl

/-- info: 'InductionIsRec.zero_add_rec' does not depend on any axioms -/
#guard_msgs in
#print axioms zero_add_rec

/-- `double` with pattern matching, and the value `#reduce` shows: the recursor appears. -/
def double : Nat → Nat
  | 0 => 0
  | n + 1 => double n + 2

/-- info: fun x => (Nat.rec ⟨0, PUnit.unit⟩ (fun n n_ih => ⟨(Nat.succ n_ih.1).succ, n_ih⟩) x).1 -/
#guard_msgs in
#reduce double

end InductionIsRec
