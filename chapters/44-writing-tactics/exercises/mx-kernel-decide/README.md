---
id: 44-mx
tier: mixed
minutes: 20
lesson: 44-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A decider you can read

A configuration checker proves small closed facts about fixed tables: a greatest common divisor, whether a code is in a list, what a helper returns on one input. Each is a statement with a `Decidable` instance and no variables, so it can be settled by computing. Write the tactic that does it, building the proof term yourself.

1. In region `s1`, write `elab "kdecide" : tactic`. For the goal `p`, build `decide p` with its `Decidable` instance (`Lean.Meta.mkDecide` does this).
2. Compute that term yourself first, with `whnf` at default transparency. If it is `true`, close the goal with `of_decide_eq_true` applied to `Eq.refl true`: the kernel then computes `decide p` again, and that computation is the evidence. If it is `false`, or neither, fail with a message that shows the goal.
3. Prove the four theorems with `kdecide`. A hidden check runs it on closed goals the file does not state, over `Nat.gcd`, list membership and the file's own definitions.

Your tactic is meant to build its proof term itself, not to run another tactic or the procedure behind one. The grader refuses a list of names: tactic and term quotations, `evalTactic` and its relatives, the syntax builders `Syntax.node` and `mkNode`, the entry point of `decide`, and `Lean.Meta.mkDecideProof`. A name list cannot be complete. And the proof term cannot tell your `kdecide` from `decide`: both leave `of_decide_eq_true` applied to a proof that `true = true`, so the grader judges how you built it only through that list. Its proofs may use only the standard axioms.

Try it, outside the file, on a statement whose function is defined by well-founded recursion, and on a statement with a variable. What does your message say, and why does `whnf` stop there?

File: `chapters/44-writing-tactics/exercises/mx-kernel-decide/KernelDecide.lean`

Done when: `./prove check 44-mx` prints "goal met: pass".
