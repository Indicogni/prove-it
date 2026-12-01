-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# GrindRounds
Lesson 10-03, `:::deeper` only. `grind` instantiates a rule in rounds: each round fires the rule
on the terms on the board, and the instances add new terms for the next round. A configuration
option this course does not use allows a single round here. Which instances does that round
write, and why does `grind` stop?
-/
namespace GrindRounds

/--
error: `grind` failed
case grind
f : Nat → Nat
hf : ∀ (n : Nat), f (n + 1) = f n + 2
h : ¬f 3 = f 0 + 6
⊢ False
[grind] Goal diagnostics
  [facts] Asserted facts
    [prop] ∀ (n : Nat), f (n + 1) = f n + 2
    [prop] ¬f 3 = f 0 + 6
    [prop] f 1 = f 0 + 2
    [prop] f 4 = f 3 + 2
    [prop] f 3 = f 2 + 2
  [eqc] True propositions
    [prop] ∀ (n : Nat), f (n + 1) = f n + 2
  [eqc] False propositions
    [prop] f 3 = f 0 + 6
  [eqc] Equivalence classes
    [eqc] {f 3, f 2 + 2}
    [eqc] {f 1, f 0 + 2}
    [eqc] {f 4, f 3 + 2}
    [eqc] others
      [eqc] {↑(f 3), ↑(f 2 + 2)}
  [ematch] E-matching patterns
    [thm] hf: [f (@HAdd.hAdd `[Nat] `[Nat] `[Nat] `[instHAdd] #0 `[1])]
    [thm] hf: [f #0]
    [thm] hf: [f (#0 + 1)]
  [cutsat] Assignment satisfying linear constraints
    [assign] f 0 := 0
    [assign] f 3 := 2
    [assign] f 1 := 2
    [assign] f 2 := 0
    [assign] f 4 := 4
  [ring] Ring `Lean.Grind.Ring.OfSemiring.Q Nat`
    [basis] Basis
      [_] ↑(f 3) + -1 * ↑(f 2) + -2 = 0
    [diseqs] Disequalities
      [_] ¬-1 * ↑(f 0) + ↑(f 2) + -4 = 0
  [limits] Thresholds reached
    [limit] maximum number of E-matching rounds has been reached, threshold: `(ematch := 1)`
[grind] Diagnostics
  [ematch] E-matching Diagnostics
    [thm] Theorem Instance Count
      [thm] hf ↦ 3
-/
#guard_msgs in
example (f : Nat → Nat) (hf : ∀ n, f (n + 1) = f n + 2) : f 3 = f 0 + 6 := by
  grind (ematch := 1)

end GrindRounds
