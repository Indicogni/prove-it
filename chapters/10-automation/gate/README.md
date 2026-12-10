---
id: 10-gate
tier: gate
minutes: 45
lesson: 10-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 10: pick the tool whose territory fits

## Requirement

Every tactic in this chapter has a territory: the shapes of goal it is built for. `decide`
evaluates closed claims. `omega` is a procedure for linear arithmetic over `Nat` and `Int`.
`simp` rewrites with the lemmas in its set until none applies. This gate asks you to match each
goal to a tool, to combine tools where one is not enough, and to predict what a tool leaves.

**Part A.** Eight goals, each closed by **one** tactic you choose. Read the goal, name its shape,
then pick. The grader runs your tactic; another single tactic that also closes the goal is fine.

**Part B.** Three lemmas, with `grind` and `simp_all` refused. One is about a retry log
(`countAbove`), one about a sum (`sumEven`), and one about a prime. For the prime, the obvious
decider stops at a limit: find a proof that does not depend on it.

**Part C.** Predict a residue (below), and write one letter in `ANSWERS.toml`.

The statements and definitions are supplied in `ToolTerritory.lean`. You write the proof bodies
inside the GAP regions, and, if you want, your own lemmas in the `helpers` region. This is a stage
II gate: no case structure or helper names are given.

## Part C: what does `simp` leave?

With `countAbove` from the file, run `simp [countAbove]` on this goal:

```lean
example (xs : List Nat) : countAbove 100 (150 :: xs) = countAbove 100 xs + 1 := by
  simp [countAbove]
```

What is left after that line?

- a. Nothing: `simp [countAbove]` closes the goal.
- b. `1 + countAbove 100 xs = countAbove 100 xs + 1`
- c. `False`
- d. `(if 100 < 150 then 1 else 0) + countAbove 100 xs = countAbove 100 xs + 1`

Write the letter between the quotes of `answer` in `ANSWERS.toml`. Answer before you
run anything: predicting is the skill. Nothing stops you from running it, and the gate cannot tell.

## Required interface

File `ToolTerritory.lean`, namespace `ToolTerritory`.

| Kind | Name | Type or statement | Axioms | Your proof |
|---|---|---|---|---|
| def | `retryable` | `List Nat` (supplied) | | |
| def | `countAbove` | `Nat → List Nat → Nat` (supplied) | | |
| def | `sumEven` | `Nat → Nat` (supplied) | | |
| def | `Prime` | `Nat → Prop` (supplied) | | |
| A1 | `odd_of_mod_four` | `(n : Nat) (h : n % 4 = 3) : n % 2 = 1` | standard | one tactic |
| A2 | `retryable_ge` | `∀ c ∈ retryable, 429 ≤ c` | standard | one tactic |
| A3 | `length_append_two` | `(log : List Nat) (a b : Nat) : (log ++ [a, b]).length = log.length + 2` | standard | one tactic |
| A4 | `apply_add_zero` | `(f : Nat → Nat) (a b : Nat) (h : a = b) : f (a + 0) = f b` | standard | one tactic |
| A5 | `six_not_dvd` | `¬ (6 ∣ 91)` | standard | one tactic |
| A6 | `solve_sum_diff` | `(x y : Nat) (h1 : x + y = 10) (h2 : x - y = 4) : x = 7` | standard | one tactic |
| A7 | `solve_times_three` | `(x : Nat) (h : x * 3 = 12) : x = 4` | standard | one tactic |
| A8 | `sumEven_succ` | `(n : Nat) : sumEven (n + 1) = 2 * (n + 1) + sumEven n` | standard | one tactic |
| B1 | `countAbove_append` | `(t : Nat) (xs ys : List Nat) : countAbove t (xs ++ ys) = countAbove t xs + countAbove t ys` | standard | any length |
| B2 | `sumEven_eq` | `(n : Nat) : sumEven n = n * (n + 1)` | standard | any length |
| B3 | `not_prime_299` | `¬ Prime 299` | standard | any length |
| C | `residue` in `ANSWERS.toml` | one letter | | |

"Standard" axioms are `propext`, `Quot.sound` and `Classical.choice`. `∣` is read "divides".

**Tactic policy.** The tactics and constructs of the course up to lesson 10-05 that are on every
path through it. On the Essentials path that means no `grind` (10-03) and no `try?`, `try` or
`first` (10-04); `split` is allowed (09-03). In this gate `grind` and `simp_all` are refused on every
path. "One tactic" means exactly one tactic step in the GAP region: `omega`, `decide`, `simp`,
`simp [h]` and `simp only […]` each count as one; two lines, or a `;` chain, count as more.

## What the grader checks

`./prove check --gate 10` grades `ToolTerritory.lean` and `ANSWERS.toml` together. A pass means
your proofs were checked by the kernel against the locked statements, and in detail:

- the eleven theorems exist with exactly the statements above, and every line outside the GAP
  regions is as supplied;
- no `sorry` remains, and every proof's axioms are within the standard list (`native_decide`
  adds an axiom of its own and fails here);
- each Part A proof is one tactic; `grind` and `simp_all` appear nowhere in your regions; every
  tactic and library lemma you use is one the course has introduced by 10-05;
- in your regions, `axiom`, `set_option`, `macro` and the other constructs of AUTHORING §7.9 are
  refused;
- hidden witnesses apply `odd_of_mod_four`, `apply_add_zero`, `solve_sum_diff` and
  `solve_times_three` to numbers that make their hypotheses true, so none of them is true only
  because its hypotheses can never hold;
- hidden checks evaluate `countAbove` and `sumEven` on small inputs and use your Part B lemmas at
  concrete values;
- your Part C letter matches the protected answer.

How much to trust a local pass: the statement lock, the axiom list, the definition check and the
kernel replay are hard to fake. The tactic policy, the one-tactic rule and the banned-construct
check are honour-system level for a learner who owns the files, because you can edit anything on
your machine; so is Part C. Local runs are not a sandbox: elaborating a Lean file runs code. The sandboxed rung, `lake comparator`, runs through `./prove check --sandbox` on a Linux host with unprivileged user namespaces, and otherwise in CI (lesson 12-05).

The paper item is `PAPER.md`; its rubric is "10-gate paper rubric" in
`chapters/10-automation/HINTS.md`. If the gate fails, read which check and which theorem the
report names; for most checks it also names a lesson to revisit. Retake on the twin
(`./prove check --gate 10 --twin`) after at least a day.
On the math lens you may take the twin first; the primary is then your retake.

Done when: `./prove check --gate 10` prints "goal met: pass" for `ToolTerritory.lean`
and "goal met: every answer matches the protected answers" for `ANSWERS.toml`.
