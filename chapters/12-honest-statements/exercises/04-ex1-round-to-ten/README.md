---
id: 12-04-ex1
tier: warm-up
minutes: 5
lesson: 12-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Round to ten

`roundToTen` rounds a number to the nearest multiple of 10, and a half goes up: 14 becomes 10, 15 becomes 20. A teammate stated what any such function must do:

```lean
def teammateSpec (f : Nat → Nat) : Prop :=
  ∀ n : Nat, f n % 10 = 0 ∧ f n ≤ n + 5
```

"The result is a multiple of 10, and at most 5 above `n`." It is true for `roundToTen`. It is also true for `roundDown`, which always rounds down, so 19 becomes 10: the file proves that as `teammate_accepts_roundDown`. A statement that a wrong version also meets lets that wrong version through.

1. In GAP `s1`, write `spec`: the teammate's two clauses, plus a clause that rejects any result too far below `n`. How far below `n` may a correct result be? Try 14 and 15.
2. In GAP `g1`, prove `spec roundToTen`. After `intro n` and `unfold roundToTen`, the goal holds an `if`; `split` gives one goal per branch, and `omega` closes each.

`./prove check 12-04-ex1` then runs your statement on wrong versions of `roundToTen` that the course wrote, and on versions it made by small changes to the code. Each must make your statement false at one of the course's test inputs. If one survives, the check names it: strengthen the statement, not the proof.

File: `chapters/12-honest-statements/exercises/04-ex1-round-to-ten/RoundToTen.lean`

Done when: `./prove check 12-04-ex1` prints "goal met: pass".
