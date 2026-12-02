---
id: 10-gate-twin
tier: twin
minutes: 45
lesson: 10-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 10 twin: the warehouse shelf

## Requirement

Every tactic in this chapter has a territory: the shapes of goal it is built for. `decide`
evaluates closed claims. `omega` is a procedure for linear arithmetic over `Nat` and `Int`.
`simp` rewrites with the lemmas in its set until none applies. This gate asks you to match each
goal to a tool, to combine tools where one is not enough, and to predict what a tool leaves.

**Part A.** Eight goals, each closed by **one** tactic you choose. Read the goal, name its shape,
then pick. The grader runs your tactic; another single tactic that also closes the goal is fine.

**Part B.** Three lemmas, with `grind` and `simp_all` refused. One is about the stock levels on
a shelf (`countBelow`), one about a sum (`sumThrees`), and one about a prime. For the prime, the
obvious decider stops at a limit: find a proof that does not depend on it.

**Part C.** Predict a residue (below), and write one letter in `ANSWERS.toml`.

The statements and definitions are supplied in `ToolTerritoryTwin.lean`. You write the proof bodies
inside the GAP regions, and, if you want, your own lemmas in the `helpers` region. This is a stage
II gate: no case structure or helper names are given.

## Part C: what does `simp` leave?

With `countBelow` from the file, run `simp [countBelow]` on this goal:

```lean
example (shelf : List Nat) : countBelow 10 (25 :: shelf) = countBelow 10 shelf + 1 := by
  simp [countBelow]
```

What is left after that line?

- a. Nothing: `simp [countBelow]` closes the goal.
- b. `0 + countBelow 10 shelf = countBelow 10 shelf + 1`
- c. `countBelow 10 shelf = countBelow 10 shelf + 1`
- d. `False`

Write the letter between the quotes of `answer` in `ANSWERS.toml`. Answer before you
run anything: predicting is the skill. Nothing stops you from running it, and the gate cannot tell.

## Required interface

File `ToolTerritoryTwin.lean`, namespace `ToolTerritoryTwin`.

| Kind | Name | Type or statement | Axioms | Your proof |
|---|---|---|---|---|
| def | `restockAt` | `List Nat` (supplied) | | |
| def | `countBelow` | `Nat → List Nat → Nat` (supplied) | | |
| def | `sumThrees` | `Nat → Nat` (supplied) | | |
| def | `Prime` | `Nat → Prop` (supplied) | | |
| A1 | `mod_four_of_mod_eight` | `(n : Nat) (h : n % 8 = 6) : n % 4 = 2` | standard | one tactic |
| A2 | `restockAt_le` | `∀ c ∈ restockAt, c ≤ 40` | standard | one tactic |
| A3 | `length_append_three` | `(shelf : List Nat) (a b c : Nat) : (shelf ++ [a, b, c]).length = shelf.length + 3` | standard | one tactic |
| A4 | `apply_zero_add` | `(g : Nat → Nat) (a b : Nat) (h : b = a) : g (0 + b) = g a` | standard | one tactic |
| A5 | `four_not_dvd` | `¬ (4 ∣ 91)` | standard | one tactic |
| A6 | `solve_stock_split` | `(x y : Nat) (h1 : x + y = 12) (h2 : x - y = 2) : x = 7` | standard | one tactic |
| A7 | `solve_times_four` | `(x : Nat) (h : x * 4 = 20) : x = 5` | standard | one tactic |
| A8 | `sumThrees_succ` | `(n : Nat) : sumThrees (n + 1) = 3 * (n + 1) + sumThrees n` | standard | one tactic |
| B1 | `countBelow_append` | `(t : Nat) (xs ys : List Nat) : countBelow t (xs ++ ys) = countBelow t xs + countBelow t ys` | standard | any length |
| B2 | `two_mul_sumThrees` | `(n : Nat) : 2 * sumThrees n = 3 * n * (n + 1)` | standard | any length |
| B3 | `not_prime_323` | `¬ Prime 323` | standard | any length |
| C | `residue` in `ANSWERS.toml` | one letter | | |

"Standard" axioms are `propext`, `Quot.sound` and `Classical.choice`. `∣` is read "divides".

**Tactic policy.** The tactics and constructs of the course up to lesson 10-05 that are on every
path through it. On the Essentials path that means no `grind` (10-03), no `try?`, `try` or
`first` (10-04), and no `split` (09-01). In this gate `grind` and `simp_all` are refused on every
path. "One tactic" means exactly one tactic step in the GAP region: `omega`, `decide`, `simp`,
`simp [h]` and `simp only […]` each count as one; two lines, or a `;` chain, count as more.

## What the grader checks

`./prove check --gate 10 --twin` grades `ToolTerritoryTwin.lean` and `ANSWERS.toml` together. A pass means
your proofs were checked by the kernel against the locked statements, and in detail:

- the eleven theorems exist with exactly the statements above, and every line outside the GAP
  regions is as supplied;
- no `sorry` remains, and every proof's axioms are within the standard list (`native_decide`
  adds an axiom of its own and fails here);
- each Part A proof is one tactic; `grind` and `simp_all` appear nowhere in your regions; every
  tactic and library lemma you use is one the course has introduced by 10-05;
- in your regions, `axiom`, `set_option`, `macro` and the other constructs of AUTHORING §7.9 are
  refused;
- hidden witnesses apply `mod_four_of_mod_eight`, `apply_zero_add`, `solve_stock_split` and
  `solve_times_four` to numbers that make their hypotheses true, so none of them is true only
  because its hypotheses can never hold;
- hidden checks evaluate `countBelow` and `sumThrees` on small inputs and use your Part B lemmas at
  concrete values;
- your Part C letter matches the protected answer.

How much to trust a local pass: the statement lock, the axiom list, the definition check and the
kernel replay are hard to fake. The tactic policy, the one-tactic rule and the banned-construct
check are honour-system level for a learner who owns the files, because you can edit anything on
your machine; so is Part C. Local runs are not a sandbox: elaborating a Lean file runs code. The
course plans a sandboxed rung, `lake comparator`, through `./prove check --sandbox` and a CI job;
both are still being brought up, and until they land no sandboxed verdict is in force
(lesson 12-05).

The paper item is `twin/PAPER.md`; its rubric is "10-gate-twin paper rubric" in
`chapters/10-automation/HINTS.md`. If the gate fails, read which check and which theorem the
report names; for most checks it also names a lesson to revisit. If you failed both the gate and
the twin, work through the lessons the reports named and retake the gate after at least a week.

Done when: `./prove check --gate 10 --twin` prints "goal met: pass" for `ToolTerritoryTwin.lean`
and "goal met: every answer matches the protected answers" for `ANSWERS.toml`.
