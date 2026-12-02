---
id: capstone-stack-vm-diff
tier: capstone
minutes: 120
lesson: 26-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Part `diff`: a differential test of the production machine

Production does not run `exec`, the list machine you proved things about. It runs `run`: the same instructions, held in an array, with the stack in an array that grows at its end and one loop over the code (lessons 20-01 and 20-03). Arrays are faster than lists on a real computer, and the loop is how a machine is usually written. Nobody has proved `run` correct, and the next release, `runV2`, is ready to ship.

Proving `run` equal to `exec` is possible: it is a refinement, the kind of statement of chapter 25. The team has not done it, and in practice many teams never do. What they do instead is a **differential test** (lesson 25-05): run two programs that should agree on many generated inputs, and report the first input where they do not. Here one side is a machine and the other is `eval`, the meaning of a rule. A differential test cannot show that a machine is right; it can show, quickly and cheaply, that it is wrong. How often it does depends on the generator, and the generator is what you write.

File: `capstones/stack-vm/diff/DiffTest.lean`

## Step 1: read the harness

1. Read the supplied code after the language: `machineWith`, `run`, `runV2`, the four bugs, and the harness. `agrees vm c` runs the machine `vm` on the code of the rule `c.2` and on the code of the optimized rule, with the request `c.1`, and compares both answers with `eval`. `diffTest vm gen n` asks `agrees` of the cases `gen 0` to `gen (n - 1)`, and `firstFailure` returns the first case that fails.
2. Read the four bugs and ask, for each one, which rules and which requests would show it. A bug in how `≤` is answered shows only when the two compared values are **equal**. A bug in how a missing field is read shows only when a rule reads a field the request does not carry. A generator that draws numbers at random from a wide range almost never produces two equal values.

## Step 2: the generator

3. **`genExpr s d`** (region `s1`): a rule of depth at most `d`, made from the seed `s` alone, so that the same seed always gives the same rule and a failure can be found again. At depth 0 it is a leaf: a constant or a field. Above that, it chooses from the seed what kind of node to make, and makes each child with **its own seed**: `nextSeed s` for the first child, `nextSeed (nextSeed s)` for the second, and so on. The recursion is on `d`, which gets smaller at each call, so Lean accepts it with no termination proof (lesson 09-03).
4. To choose, use `pick t k`, a number below `k` from seed `t`, rather than `t % k`. The file says why: the low bits of a generator like `nextSeed` repeat with a short period, so `t % 4` on successive seeds cycles through the same few values, and choices made from it are tied to each other. Try both with `#eval` in a scratch copy and look at the cases.
5. Your choices decide what the test can find. Over many seeds, it should make every operation and every comparison; small constants such as 0, 1 and 2, so that comparisons tie; huge constants, beyond what a 64-bit integer holds (a seed is below 2 to the 64, and a seed times itself, `t * t`, goes far beyond); every field the requests carry, and one they never carry. Write small helpers inside the body with `let`: `let leaf := fun (t : Nat) => …` gives you a function you can call several times.
6. **`genCase s`** (region `s2`): a request and a rule. The request gives values to some fields, from seeds derived from `s`; the rule is `genExpr` of another derived seed, at a depth of your choice (3 is plenty).
7. Try it, in a scratch copy: `#eval diffTest run genCase 300` must give `true`, and `#eval diffTest bugStrictLe genCase 300` must give `false`, and the same for the other bugs and for `runV2`. `#eval firstFailure bugStrictLe genCase 300` shows the case that caught it. If a bug escapes, ask what case would show it, and why your generator never makes one.

## Step 3: the smallest failing case

8. `#eval firstFailure runV2 genCase 300` shows a case where the release candidate disagrees with `eval`. It is probably large. **Shrink it**: remove a part of the rule or a field of the request, run `agrees runV2` on the smaller case, and keep the change if the case still fails. Repeat until nothing can be removed. This is what a property-testing tool does when it shrinks a counterexample, by hand. The smallest case tells you what the bug is, which the large one hides.
9. **`bugCase`** (region `s3`): write the shrunk case as a literal pair. The hidden checks require at most 3 nodes in its rule.
10. **`v2_disagrees`** and **`run_agrees_on_bug`**: both sides are closed computations once `bugCase` is a literal, so `decide` settles each. Together they say: on this case the release candidate is wrong, and the production machine is right. That is a regression test written as a theorem: the kernel checks it on every build, and a fix to `runV2` will make the first one false, which is the signal to update it.

## Step 4: the program

11. The file is also a program. Its `main` reads a number from standard input and prints the report of `report`. Run it from the repository root:

    ```sh
    echo 1000 | lake env lean --run capstones/stack-vm/diff/DiffTest.lean
    ```

    `lake env` sets up the course's search paths, and `lean --run` elaborates the file and runs its `main`. To build a real executable instead, follow lesson 20-04 with a copy of this file in your own project. Write in `MEMO.md` what it printed, and how many of the 1000 cases the release candidate got wrong.

## What the grader checks

The hidden checks run `diffTest` with your `genCase` on 300 cases: it must hold for `run`, and fail for `runV2`, for each of the four bugs in the file, and for two bugs the file does not show you. At least 150 of the 300 rules must be different from each other (the rules, not the requests).

They also run your `genExpr` on its own, at depth 3, from 300 seeds spread over the whole range of `nextSeed`, on a request that carries no field (the check calls this generator `genExprOnly`). Every rule must have depth at most `d` (checked for `d` from 0 to 3), at least 150 of the 300 must be different, at least 75 must have depth 2 or more, `run` must agree with `eval` on every one, and the operand-order, branch-swap and `≤` bugs must each fail on at least one. So `genExpr` has to be a generator: hand-picked cases padded to look different do not pass (the course's own attacks include two such generators).

`bugCase` must have at most 3 nodes, and the two theorems must be proved with the standard axioms, without `native_decide`. A failed check about a bug the file does not list names it only as an unlisted bug, with the lesson to revisit.

Not checked: whether `run` is correct. Your test passing on 300 or 1000 cases says nothing about case 1001. `DECISIONS.md` asks what a proof of `run` would take.

Done when: `./prove check capstones/stack-vm/diff` prints "goal met: pass" for `DiffTest.lean`.
