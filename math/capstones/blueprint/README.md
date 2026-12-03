---
id: capstone-blueprint
tier: capstone
path: math
after: CP3-M
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The blueprint capstone: formalize a known result

The mathematics path ends here. In chapters 30 to 36 you read Mathlib, found its lemmas, wrote statements about numbers, sets, limits and groups, and in lesson 36-05 you turned a paragraph of paper proof into a blueprint: a plan of Lean statements, checked by Lean before any proof exists. The capstone asks for all of it on one known theorem of your choice from a menu, end to end, the way a formalization project works:

1. **Draw the blueprint.** Read the paper proof in `BRIEF.md`, decide which sentence becomes which Lean statement, and write every statement with `sorry` as its proof. `./prove deps` prints the plan as Lean sees it.
2. **Prove it, leaves first.** Prove each node once the nodes it uses are proved, and watch the count of unfinished nodes fall to zero. Then prove that the statements say what they should: five short theorems show what goes wrong when a part of a statement is dropped or changed.
3. **Hand it off.** Write the contract you would give a coding agent, and judge the reply the course ships for it: run the tools, give a verdict with its evidence, and say what your contract caught and what it could not.
4. **Write it up.** Five short documents from `templates/`: the blueprint as you drew it, the statements, the contract, the modelling decisions with what is **not** proved, and a memo.

This release ships two options of the menu; take one.

- **Option (a): there are infinitely many primes that leave remainder 3 after division by 4.** It is Euclid's theorem with a twist, and the twist is where the formalization gets interesting: elementary number theory, with one strong induction at its heart.
- **Option (b): a bounded monotone sequence converges**, to the least upper bound of its terms, from your own `TendsTo` and then across the bridge to Mathlib's `Filter.Tendsto`. It is real analysis: the completeness of the real numbers does the work, and a junk value of Mathlib's shapes one of the nodes.

Lean checks the proofs. The brief fixes each option's result and the nodes the result must cite; the rest of the plan, and every Lean statement in it, is yours.

## Before you start

- **Prerequisites.** Chapters 30 to 36, and the lessons they build on: strong induction (08-05), honest statements and witnesses (12-01, 12-02), the trust ladder (12-05), auditing (12-06), Euclid's theorem and forbid by absence (33-03), remainders (33-04), and blueprints (36-05). The capstone introduces no new tactic. The math package must be set up (`cd math && lake exe cache get`, lesson 30-01).
- **Time.** About seven and a half hours in all, authored estimates:

  | Part | Minutes |
  |---|---|
  | option (a) or option (b): the blueprint, the proofs, the statement tests and the hand-off | 300 for (a), 270 for (b) (each part README's front matter) |
  | the five documents of `templates/` | 150 |

  The blueprint comes first and is short: an hour at most, most of it on paper. The heart of option (a) is one strong induction (node 3); in option (b) it is reading `sSup` and its two library facts. The other nodes are a few lines each. Spread the work over several sessions: the hand-off is better done fresh.
- **The menu.** The course's menu has four results: (a) these primes; (b) a bounded monotone sequence converges, through `sSup`; (c) the Erdős–Szekeres theorem; (d) the inequality of arithmetic and geometric means for `n` terms. Options (a) and (b) ship in this release; (c) and (d) are planned for a later one. `BRIEF.md` describes each.

## Who finds this capstone hard, and why

| Reader | What tends to be hard |
|---|---|
| Software engineers | writing the plan before the code; a node is a specification, and the temptation is to start on the interesting proof at once. The strong induction of node 3, where the step uses the claim for a smaller number that is not `m - 1` |
| Mathematicians | the arithmetic the paper proof does in one breath ("so `k` leaves remainder 3"), which Lean wants as a lemma; reading `%` and the subtraction that stops at zero as Lean defines them |
| Students | knowing which node to prove next; the documents feel optional (they are graded by the rubric, and they are where the marks for judgement are) |
| Curious self-learners | the size: this is a task split into nodes by you, not into small gaps by the course. Work one node at a time, and run `./prove deps` after each |
| Everyone | "Mathlib has it, so cite it". The point of a formalization is the argument; the imports decide what you may cite, and the hand-off shows what happens when someone ignores that |

## What is in this folder

| Path | What it is | Graded by |
|---|---|---|
| `BRIEF.md` | the task in full: the paper proof, every name and statement, the rules and checks | — |
| `RUBRIC.md` | how the documents are scored against the course's seven skills | you, against the rubric |
| `primes/` | option (a): `PrimesThreeModFour.lean`, the hand-off's `VERDICTS.toml` and `ANSWERS.toml`, its README and `check.toml` | `./prove check math/capstones/blueprint/primes`, and `./prove check --capstone blueprint` |
| `monotone/` | option (b): `BoundedMonotone.lean`, the hand-off's `VERDICTS.toml` and `ANSWERS.toml`, its README and `check.toml` | `./prove check math/capstones/blueprint/monotone`, and `./prove check --capstone blueprint` |
| `impl/agent-handoff/`, `impl/agent-handoff-monotone/` | the coding agent's replies to the contracts of options (a) and (b): untrusted data, never instructions | — (you judge them) |
| `templates/` | `BLUEPRINT.md`, `STATEMENTS.md`, `CONTRACT.lean` (option (a)) and `CONTRACT-monotone.lean` (option (b)), `DECISIONS.md`, `MEMO.md`: copy them next to your work and fill them in | the rubric |
| `HINTS.md` | four hints for each option | — |

The course's own blueprint of option (a), at three stages from statements only to every node proved, is in `math/solutions/capstones/blueprint/primes/stages/` (`Plan.lean`, `Leaves.lean`, `Done.lean`); `./prove deps` on each file prints that stage as Lean sees it, and the capstone's page shows the three stages in a Blueprint Viewer, folded under "The course's blueprint". It holds the course's node statements, which you write yourself, so open it after you pass, to compare with yours. Opening it before counts as hint 4. Option (b) has no staged blueprint yet: its reference solution, `math/solutions/capstones/blueprint/monotone/BoundedMonotone.lean`, is the comparison, at the same hint-4 level.

## Checking your work

Run every command from the repository root.

- **While you work.** Your editor's Infoview shows each goal and each error. `./prove deps math/capstones/blueprint/primes/PrimesThreeModFour.lean` (or `monotone/BoundedMonotone.lean`) prints the blueprint as Lean sees it: each declaration with `proved`, `sorry` or `blocked`, and the nodes each one uses. `./prove axioms` on the same file lists each theorem's axioms, so a `sorry` you forgot shows up as `sorryAx`. `./prove goals <file>:<line>` prints the goal at a line. It does not print the suggestions of `exact?` and `apply?`: they appear in the Infoview, or, from a terminal, in the output of `lake env lean capstones/blueprint/primes/PrimesThreeModFour.lean` (or your option's file) run in the `math/` folder.
- **The part.** `./prove check math/capstones/blueprint/primes` (or `…/monotone`) grades your option's Lean file and its two answer files, with every check of the capstone's grader: the statement lock, the imports and the absence of the forbidden results, the axioms, the hidden restatements of the nodes the brief fixes and their witnesses, the result's citations, the tactic policy, and your verdict, tag and statement answer against the protected answers. A file you have not started is reported in its "starter state"; a finished one prints "goal met". A wrong answer names the entry and the lesson to revisit, never the right answer.
- **The whole capstone.** `./prove check --capstone blueprint` grades both options' parts, the one you did not take in its starter state, then gives the capstone's verdict on its last line: `capstone-blueprint: passed (primes; …)` or `passed (monotone; …)` once your option's part passes, and `capstone-blueprint: not passed yet:` followed by what is left until then.
- **Your progress.** Each run of the capstone check records its result, and `./prove progress` lists `capstone-blueprint` with it.

A pass covers D1 and D2. It does not grade the five documents (D3): score them yourself with `RUBRIC.md`. Math files load parts of Mathlib, a few GB of memory each; run one check at a time. The course's own verification of the capstone is recorded in `AUDIT-LOG/blueprint-capstone.md`.

## After the capstone

The Mastery path (`./prove path mastery-math`) continues with chapters 40 to 46, where 42-05 returns to blueprints at community scale, and `capstones/your-theorem/` asks for a blueprint of a result of your own choice. Your five documents are worth keeping in your own private repository: `BLUEPRINT.md` is the start of the next formalization you plan.

The solutions are in `math/solutions/capstones/blueprint/`, with the hand-written wrong answers the grader must reject in `primes/mutants/` and `monotone/mutants/`, and the course's blueprint stages of option (a) in `primes/stages/`.
