<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 0007 Owner rulings on the branch build's open questions

Status: binding ruling record. Recorded 2026-12-02 by the integrator for the branch fixes, acting on the accepted triage items of the branch review (the course owner delegated these choices, as for 0006). Each ruling names its source, the decision, the reason, the text it changed and who acts on it.

## Rulings

### 1. In a branch capstone, the canned reply answers a course-written first draft

Source: `open-capstone-policy-engine-requests.md` §5 (the same holds for `stack-vm`). **Accepted, with the proposed wording.**

A canned reply can answer only a contract that exists when the course is built, so in every capstone the reply answers a course-written contract. In the Essentials capstone the learner audits that contract and its reply. In a branch capstone the course-written contract is a first draft: the learner tightens it into their own `CONTRACT.lean` and judges the reply with `./prove ai-check --against` both, and the graded verdict rests on the run against their own.

Why: no exercise may need an API key, an account or a network call (AUTHORING §4.11, §5.6), so the reply is a committed fixture; a fixture cannot answer a contract the learner writes later. The tightening keeps "the learner's own contract" true where it matters, in the verdict.

Changed: ruling 0006 #18 (amended in place, with a pointer here) and CURRICULUM §4.12, "AI handoff step". The `stack-vm` and `policy-engine` hand-off READMEs already work this way; nothing to change there.

### 2. The blueprint capstone: the learner writes nodes 1, 2 and 4; nodes 3 and 5 are fixed

Source: `open-capstone-blueprint-requests.md` §5, first bullet. **Accepted.**

`BRIEF.md` fixes nodes 3 and 5, the two the main theorem must cite (`names_used`), and the hidden fragment restates and witnesses those two only. The learner writes nodes 1, 2 and 4 (they may rename, split, fold or replace them), then the statements and the proofs. The learner's statements are reviewed against `BRIEF.md` with witnesses (nodes 3 and 5) and with the kills the locked statement tests carry (`residue_two_fails`, `residue_one_fails`, `hypothesis_needed`, with `without_bound` and `without_prime`); this meets "kills and witnesses". No learner-written kills item (AUTHORING §5.1 kind 5) is added.

Why: the grader can only judge statements it can name; fixing the two nodes the main theorem cites keeps the rest of the plan the learner's own.

Changed: CURRICULUM §4.12, the `math/capstones/blueprint/` row.

### 3. A states task may refuse every library name when the result exists under every usable import

Source: `open-CP3M-requests.md` §7. **Accepted.**

AUTHORING §7.8 asks a math item that forbids a library result to do so by absence. When no import that brings the needed tactics leaves the result absent (CP3-M states task 2: `Nat.two_dvd_mul_add_one` and `Nat.even_mul_succ_self` exist under every import that brings `ring` or `interval_cases`), a states task may instead set `search = false`, which refuses every library name not introduced by a schedule row, provided its task text says so: that the proof may not name a library lemma, that the refusal covers names the lessons taught, and what the grader's message means for those. A gate, a checkpoint spec or a capstone still forbids by absence.

Why: a short `constructs_deny` list leaves the other names of the same result open; `search = false` is the only complete refusal, and the task text keeps the message honest.

Changed: AUTHORING §7.8, item 10 (a sentence on this exception).

### 4. Gate 34 Part 4 is split: a learner-proved double count, then the parity half

Source: `open-34-gate-part4.md`, option (b). **Accepted** in the branch review triage (finding "the gate builder weakened Part 4 without a ruling"); recorded by the chapter 34 fixer.

Part 4 of Gate 34 has two locked theorems. Part 4a, `ends_counted_two_ways`: for a finite set of edges, each with two ends (`ends e : Finset V`) inside a finite set of vertices, the degrees add up to twice the number of edges; the learner proves it by counting the pairs (vertex, edge it ends) two ways, the move of lesson 34-04 (`examples/PairsTwoWays.lean`). Part 4b, `odd_degree_even`: the parity half on a `SimpleGraph`, with the handshake identity of the library graph as the hypothesis `hs`, as before. The twin follows (`places_counted_two_ways`: teams of three, then `all_odd_even_card`). Each gets one hidden witness and one hidden check; the mutants M1 to M6 are unchanged apart from carrying the new reference proof.

Why: the gate forbids by absence (AUTHORING §7.8), and `SimpleGraph.sum_degrees_eq_twice_card_edges` lives in the same module as the whole odd-degree law, so the library graph's handshake identity cannot be imported. Proving it for `SimpleGraph` needs `Sym2`, which the lessons do not teach (option a); a constant walk instead of absence (option c) departs from §7.8. The split keeps §7.8 and assesses 34-04's double count.

Changed: CURRICULUM §4 (Gate 34 row); `math/chapters/34-combinatorics/gate/` and `gate/twin/` (starters, `check.toml`, READMEs, `PAPER.md` question 3), the solution mirrors, hidden fragments and mutants under `math/solutions/chapters/34-combinatorics/gate/`, and the gate hints and paper rubric in `HINTS.md`.

### 5. The equation-binding forms move to 21-01 on the software path

Source: the branch review's finding "`cases h : e` and `match h : e` refused across the Software path" (engineer, software branch), recorded in `AUDIT-LOG/21.md`. **Accepted.** Recorded 2026-12-02 by the chapter 21 fixer, acting on the accepted triage item.

`cases h : e`, `rcases h : e` and the term `match h : e with` are introduced in 21-01 on the software paths (`software`, `mastery-software`), beside `if h :`, which names the proof of a check the same way. The math paths keep them at 40-02. `generalize` and `conv` stay in 40-03, and `induction` on an expression that is not a variable stays in chapters 40 to 42.

Why: splitting on a function's result and keeping the equation (an `Option` lookup, a decoder, an `Except` validator) is the everyday move of every gate from 20 to 26 and of both software capstones; refusing it until chapter 40 forced detours (`Option.eq_none_or_eq_some`, `split` with inaccessible names) on exactly the proofs the branch teaches.

Changed: `generated/schedule.tactics.json` (`cases (h : e)` at 21-01 for the software paths and 40-02 for `mastery-math`; a new row `rcases (h : e)`, the same); `tools/registry/tactics.core.json` (entry `rcases-eq`); the worker reads `match h : e` as a form of its own, judged with `cases-eq` (`open-06-cases-with-equation.md`); 21-01 (a section and a Warm-up use); CURRICULUM 21-01 and 40-02; the bans in `capstones/stack-vm/BRIEF.md`, `capstones/policy-engine/BRIEF.md` and the Gate 25 READMEs removed.
