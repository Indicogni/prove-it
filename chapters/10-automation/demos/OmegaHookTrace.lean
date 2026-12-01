-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# OmegaHookTrace
Lesson 10-02, `:::deeper` only. The hook's claim again, with a trace option that makes `omega`
print each step it takes. The option is not taught in this course. Which facts did `omega` have
when it wrote "No usable constraints found", and where does `x = 0` turn up?
-/
namespace OmegaHookTrace

/--
error: omega could not prove the goal:
No usable constraints found. You may need to unfold definitions so `omega` can see linear arithmetic facts about `Nat` and `Int`, which may also involve multiplication, division, and modular remainder by constants.
---
trace: [omega] analyzing 2 hypotheses:
    [Nat, ¬x - 1 + 1 = x]
[omega] adding fact: Nat
[omega] adding fact: ¬x - 1 + 1 = x
[omega] pushing negation: x - 1 + 1 = x
[omega] adding fact: x - 1 + 1 < x ∨ x - 1 + 1 > x
[omega] Extracted linear arithmetic problem:
    Atoms: []
    trivial
[omega] After elimination:
    Atoms: []
    trivial
[omega] Case splitting on x - 1 + 1 < x ∨ x - 1 + 1 > x
[omega] ✅️ Assuming fact:
      x - 1 + 1 < x
  [omega] adding fact: x - 1 + 1 < x
  [omega] adding fact: ↑(x - 1 + 1) < ↑x
  [omega] adding fact: ↑(x - 1 + 1) + 1 ≤ ↑x
  [omega] adding fact: 0 ≤ ↑x - (↑(x - 1 + 1) + 1)
  [omega] processing ↑x - (↑(x - 1 + 1) + 1)
  [omega] processing ↑x
  [omega] New atom: ↑x
  [omega] New facts: [0 ≤ ↑x]
  [omega] processing ↑(x - 1 + 1) + 1
  [omega] processing ↑(x - 1 + 1)
  [omega] rewriting ↑(x - 1 + 1) via Int.natCast_add (x - 1) 1 : ↑(x - 1 + 1) = ↑(x - 1) + ↑1
  [omega] processing ↑(x - 1) + ↑1
  [omega] processing ↑(x - 1)
  [omega] New atom: ↑(x - 1)
  [omega] New facts: [1 ≤ x ∧ ↑(x - 1) = ↑x - ↑1 ∨ x < 1 ∧ ↑(x - 1) = 0, 0 ≤ ↑(x - 1)]
  [omega] processing ↑1
  [omega] processing 1
  [omega] Adding proof of -2 + 1 * x1 + -1 * x2 ≥ 0
  [omega] adding fact: 0 ≤ ↑x
  [omega] Found in cache: ↑x
  [omega] Adding proof of 0 + 1 * x1 ≥ 0
  [omega] adding fact: 1 ≤ x ∧ ↑(x - 1) = ↑x - ↑1 ∨ x < 1 ∧ ↑(x - 1) = 0
  [omega] adding fact: 0 ≤ ↑(x - 1)
  [omega] Found in cache: ↑(x - 1)
  [omega] Adding proof of 0 + 0 * x1 + 1 * x2 ≥ 0
  [omega] Extracted linear arithmetic problem:
      Atoms: [↑x, ↑(x - 1)]
      [1, -1] ∈ [2, ∞)
      [1] ∈ [0, ∞)
      [0, 1] ∈ [0, ∞)
  [omega] Running Fourier-Motzkin elimination on:
      [1, -1] ∈ [2, ∞)
      [1] ∈ [0, ∞)
      [0, 1] ∈ [0, ∞)
  [omega] Selecting variable to eliminate from (idx, size, exact) triples:
      [(0, (0, true)), (1, (1, true))]
  [omega] Selected variable 0.
  [omega] Running omega on:
      [0, 1] ∈ [0, ∞)
  [omega] Running Fourier-Motzkin elimination on:
      [0, 1] ∈ [0, ∞)
  [omega] Selecting variable to eliminate from (idx, size, exact) triples:
      [(1, (0, true))]
  [omega] Selected variable 1.
  [omega] Running omega on:
      trivial
  [omega] After elimination:
      Atoms: [↑x, ↑(x - 1)]
      trivial
  [omega] Case splitting on 1 ≤ x ∧ ↑(x - 1) = ↑x - ↑1 ∨ x < 1 ∧ ↑(x - 1) = 0
  [omega] ✅️ Assuming fact:
        1 ≤ x ∧ ↑(x - 1) = ↑x - ↑1
    [omega] adding fact: 1 ≤ x ∧ ↑(x - 1) = ↑x - ↑1
    [omega] adding fact: 1 ≤ x
    [omega] adding fact: ↑1 ≤ ↑x
    [omega] adding fact: 0 ≤ ↑x - ↑1
    [omega] processing ↑x - ↑1
    [omega] Found in cache: ↑x
    [omega] Found in cache: ↑1
    [omega] Adding proof of -1 + 1 * x1 ≥ 0
    [omega] adding fact: ↑(x - 1) = ↑x - ↑1
    [omega] adding fact: ↑(x - 1) - (↑x - ↑1) = 0
    [omega] processing ↑(x - 1) - (↑x - ↑1)
    [omega] Found in cache: ↑(x - 1)
    [omega] Found in cache: ↑x - ↑1
    [omega] Adding proof of 1 + -1 * x1 + 1 * x2 = 0
    [omega] Extracted linear arithmetic problem:
        Atoms: [↑x, ↑(x - 1)]
        impossible
    [omega] After elimination:
        Atoms: [↑x, ↑(x - 1)]
        impossible
    [omega] Justification:
        [1, -1] ∈ ∅: combination of:
        • [1, -1] ∈ {1}: tidying up:
          • [-1, 1] ∈ {-1}: assumption 4
        • [1, -1] ∈ [2, ∞): assumption 0
    [omega] omega found a contradiction, proving False
  [omega] ✅️ Assuming fact:
        x < 1 ∧ ↑(x - 1) = 0
    [omega] adding fact: x < 1 ∧ ↑(x - 1) = 0
    [omega] adding fact: x < 1
    [omega] adding fact: ↑x < ↑1
    [omega] adding fact: ↑x + 1 ≤ ↑1
    [omega] adding fact: 0 ≤ ↑1 - (↑x + 1)
    [omega] processing ↑1 - (↑x + 1)
    [omega] Found in cache: ↑1
    [omega] processing ↑x + 1
    [omega] Found in cache: ↑x
    [omega] Found in cache: 1
    [omega] Adding proof of 0 + -1 * x1 ≥ 0
    [omega] Extracted linear arithmetic problem:
        Atoms: [↑x, ↑(x - 1)]
        impossible
    [omega] After elimination:
        Atoms: [↑x, ↑(x - 1)]
        impossible
    [omega] Justification:
        [0, 1] ∈ ∅: combination of:
        • [0, 1] ∈ [0, ∞): assumption 2
        • [0, 1] ∈ (-∞, -2]: tidying up:
          • [0, -1] ∈ [2, ∞): -1 * x + 1 * y combo of:
            • [1] ∈ {0}: combination of:
              • [1] ∈ (-∞, 0]: tidying up:
                • [-1] ∈ [0, ∞): assumption 3
              • [1] ∈ [0, ∞): assumption 1
            • [1, -1] ∈ [2, ∞): assumption 0
    [omega] omega found a contradiction, proving False
[omega] 💥️ Assuming fact:
      x - 1 + 1 > x
  [omega] adding fact: x < x - 1 + 1
  [omega] adding fact: ↑x < ↑(x - 1 + 1)
  [omega] adding fact: ↑x + 1 ≤ ↑(x - 1 + 1)
  [omega] adding fact: 0 ≤ ↑(x - 1 + 1) - (↑x + 1)
  [omega] processing ↑(x - 1 + 1) - (↑x + 1)
  [omega] processing ↑(x - 1 + 1)
  [omega] rewriting ↑(x - 1 + 1) via Int.natCast_add (x - 1) 1 : ↑(x - 1 + 1) = ↑(x - 1) + ↑1
  [omega] processing ↑(x - 1) + ↑1
  [omega] processing ↑(x - 1)
  [omega] New atom: ↑(x - 1)
  [omega] New facts: [1 ≤ x ∧ ↑(x - 1) = ↑x - ↑1 ∨ x < 1 ∧ ↑(x - 1) = 0, 0 ≤ ↑(x - 1)]
  [omega] processing ↑1
  [omega] processing ↑x + 1
  [omega] processing ↑x
  [omega] New atom: ↑x
  [omega] New facts: [0 ≤ ↑x]
  [omega] processing 1
  [omega] Adding proof of 0 + 1 * x1 + -1 * x2 ≥ 0
  [omega] adding fact: 1 ≤ x ∧ ↑(x - 1) = ↑x - ↑1 ∨ x < 1 ∧ ↑(x - 1) = 0
  [omega] adding fact: 0 ≤ ↑(x - 1)
  [omega] Found in cache: ↑(x - 1)
  [omega] Adding proof of 0 + 1 * x1 ≥ 0
  [omega] adding fact: 0 ≤ ↑x
  [omega] Found in cache: ↑x
  [omega] Adding proof of 0 + 0 * x1 + 1 * x2 ≥ 0
  [omega] Extracted linear arithmetic problem:
      Atoms: [↑(x - 1), ↑x]
      [1, -1] ∈ [0, ∞)
      [1] ∈ [0, ∞)
      [0, 1] ∈ [0, ∞)
  [omega] Running Fourier-Motzkin elimination on:
      [1, -1] ∈ [0, ∞)
      [1] ∈ [0, ∞)
      [0, 1] ∈ [0, ∞)
  [omega] Selecting variable to eliminate from (idx, size, exact) triples:
      [(0, (0, true)), (1, (1, true))]
  [omega] Selected variable 0.
  [omega] Running omega on:
      [0, 1] ∈ [0, ∞)
  [omega] Running Fourier-Motzkin elimination on:
      [0, 1] ∈ [0, ∞)
  [omega] Selecting variable to eliminate from (idx, size, exact) triples:
      [(1, (0, true))]
  [omega] Selected variable 1.
  [omega] Running omega on:
      trivial
  [omega] After elimination:
      Atoms: [↑(x - 1), ↑x]
      trivial
  [omega] Case splitting on 1 ≤ x ∧ ↑(x - 1) = ↑x - ↑1 ∨ x < 1 ∧ ↑(x - 1) = 0
  [omega] ✅️ Assuming fact:
        1 ≤ x ∧ ↑(x - 1) = ↑x - ↑1
    [omega] adding fact: 1 ≤ x ∧ ↑(x - 1) = ↑x - ↑1
    [omega] adding fact: 1 ≤ x
    [omega] adding fact: ↑1 ≤ ↑x
    [omega] adding fact: 0 ≤ ↑x - ↑1
    [omega] processing ↑x - ↑1
    [omega] Found in cache: ↑x
    [omega] Found in cache: ↑1
    [omega] Adding proof of -1 + 0 * x1 + 1 * x2 ≥ 0
    [omega] adding fact: ↑(x - 1) = ↑x - ↑1
    [omega] adding fact: ↑(x - 1) - (↑x - ↑1) = 0
    [omega] processing ↑(x - 1) - (↑x - ↑1)
    [omega] Found in cache: ↑(x - 1)
    [omega] Found in cache: ↑x - ↑1
    [omega] Adding proof of 1 + 1 * x1 + -1 * x2 = 0
    [omega] Extracted linear arithmetic problem:
        Atoms: [↑(x - 1), ↑x]
        impossible
    [omega] After elimination:
        Atoms: [↑(x - 1), ↑x]
        impossible
    [omega] Justification:
        [1, -1] ∈ ∅: combination of:
        • [1, -1] ∈ {-1}: assumption 4
        • [1, -1] ∈ [0, ∞): assumption 0
    [omega] omega found a contradiction, proving False
  [omega] 💥️ Assuming fact:
        x < 1 ∧ ↑(x - 1) = 0
    [omega] adding fact: x < 1 ∧ ↑(x - 1) = 0
    [omega] adding fact: x < 1
    [omega] adding fact: ↑x < ↑1
    [omega] adding fact: ↑x + 1 ≤ ↑1
    [omega] adding fact: 0 ≤ ↑1 - (↑x + 1)
    [omega] processing ↑1 - (↑x + 1)
    [omega] Found in cache: ↑1
    [omega] Found in cache: ↑x + 1
    [omega] Adding proof of 0 + 0 * x1 + -1 * x2 ≥ 0
    [omega] adding fact: ↑(x - 1) = 0
    [omega] Found in cache: ↑(x - 1)
    [omega] Adding proof of 0 + 1 * x1 = 0
    [omega] Extracted linear arithmetic problem:
        Atoms: [↑(x - 1), ↑x]
        trivial
    [omega] After elimination:
        Atoms: [↑(x - 1), ↑x]
        trivial
-/
#guard_msgs in
set_option trace.omega true in
example (x : Nat) : x - 1 + 1 = x := by
  omega

end OmegaHookTrace
