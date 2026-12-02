-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SimpEvidence
Protected evidence for AI item 10-ai2: what `simp?` prints for the teammate's `simp [elapsedMs]`,
the goal that line and the assistant's `simp only` call each leave for `omega`, and the axiom list
of the assistant's proof, each pinned with `#guard_msgs`. Not a learner file. Check it with
`./prove check solutions/chapters/10-automation/ai/2-pinned-simp/residue/SimpEvidence.lean`.
-/
namespace SimpEvidence

def totalWait : List Nat → Nat
  | [] => 0
  | d :: ds => d + totalWait ds

@[simp] theorem totalWait_nil : totalWait [] = 0 := rfl

theorem totalWait_cons (d : Nat) (ds : List Nat) : totalWait (d :: ds) = d + totalWait ds := rfl

@[simp] theorem totalWait_concat (ds : List Nat) (d : Nat) :
    totalWait (ds ++ [d]) = totalWait ds + d := by
  induction ds with
  | nil => simp [totalWait_cons]
  | cons x xs ih =>
    simp only [List.cons_append, totalWait_cons, ih]
    omega

def elapsedMs (ds : List Nat) : Nat := totalWait ds + ds.length

/-! The teammate's line, with `?`: the suggestion. -/

/--
info: Try this:
  [apply] simp only [elapsedMs, totalWait_concat, List.length_append, List.length_cons, List.length_nil, Nat.zero_add]
-/
#guard_msgs in
example (ds : List Nat) (d : Nat) : elapsedMs (ds ++ [d]) = elapsedMs ds + d + 1 := by
  simp? [elapsedMs]
  omega

/-! The goal the teammate's line leaves for `omega`. -/

/--
trace: ds : List Nat
d : Nat
⊢ totalWait ds + d + (ds.length + 1) = totalWait ds + ds.length + d + 1
-/
#guard_msgs in
example (ds : List Nat) (d : Nat) : elapsedMs (ds ++ [d]) = elapsedMs ds + d + 1 := by
  simp [elapsedMs]
  trace_state
  omega

/-! The goal the assistant's line leaves for `omega`. -/

/--
trace: ds : List Nat
d : Nat
⊢ totalWait ds + d + (ds.length + 1) = totalWait ds + ds.length + d + 1
-/
#guard_msgs in
theorem elapsedMs_concat (ds : List Nat) (d : Nat) :
    elapsedMs (ds ++ [d]) = elapsedMs ds + d + 1 := by
  simp only [elapsedMs, totalWait_concat, List.length_append, List.length_cons,
    List.length_nil, Nat.zero_add]
  trace_state
  omega

/-- info: 'SimpEvidence.elapsedMs_concat' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms elapsedMs_concat

end SimpEvidence
