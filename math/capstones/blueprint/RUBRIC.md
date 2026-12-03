<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Rubric: the blueprint capstone

The tools grade D1 and D2 (`BRIEF.md`). This rubric scores the five documents of D3, and through them the judgement the tools cannot see: whether you planned before you proved, whether your statements say what you meant, and whether you can tell a reply that builds from a reply that does the job. Score yourself honestly: the score is recorded nowhere, and its only use is to show you which skill to practise next.

## The caps come first

A capstone whose statements say nothing cannot earn credit for explaining them. Apply these caps before you score:

| If … | then … |
|---|---|
| `./prove check --capstone blueprint` does not pass | every skill scores at most 1 |
| `BLUEPRINT.md` has no stage 1 output, or its stage 1 was pasted after the proofs were written | **abstraction** scores at most 1 |
| a block in `STATEMENTS.md` has an empty third line: no test or false variant it rejects, no witness for its hypotheses, no statement it tests | **acceptance** scores at most 1 |
| your hand-off verdict in `MEMO.md` has no `./prove` command as its evidence | **evidence** scores 0 |
| `DECISIONS.md` has no "Not proved" section, or the section is empty | **abstraction** and **evidence** score at most 1 |

## The seven skills

Each skill scores 0, 1, 2 or 3. A 3 is what the row below describes; a 2 is solid work with one gap; a 1 is present but thin; a 0 is missing.

| Skill | Where it shows | 3 looks like |
|---|---|---|
| `reading-goals`: reading proof states and error messages | `BLUEPRINT.md`, the stages; `MEMO.md`, "What I learned from Lean" | Under each stage of `./prove deps`, one sentence says what changed and why the next node is the right one to prove. You name one step where you were stuck (for example `omega` facing `2 * k * c % 4 = 3` in option (a), or `linarith` facing a goal written as a function applied to an argument in option (b)), what the goal or the error said, and what you changed. |
| `intent`: stating what you mean as a theorem | `STATEMENTS.md`, English lines | Every English sentence can be checked against its Lean statement word by word: the same quantifier, the same hypotheses, nothing added. A reader who sees only the English, with the brief's argument order, could write the Lean. |
| `evidence`: knowing what a proof, a test, a decider or a check covers | `MEMO.md`, the evidence table and the verdict | The verdict names the command and the line of its output that decides it. The evidence table says, for each method, what it covers and what it leaves, in this option's terms: a `#guard` over the primes below 100 says nothing about the primes above; `omega` sees `n.factorial` as one unknown; the absence check covers the names under the allow-list and nothing outside it. |
| `adversarial-inputs`: edge cases such as 0, the empty case, truncation and junk values | `DECISIONS.md`, edge cases | You list where something could go wrong and what each statement says there: `n = 0` (`0! = 1`, so `M = 3`); the subtraction in `4 * n! - 1`, which never reaches the case where it stops at zero, and why; `m = 3`, where node 3's prime is `m`; the prime 2 against node 1; `m = 1` against node 3 without its hypothesis. In option (b): a constant sequence, which `StrictMono` would leave out; a sequence with no bound, where `sSup` is the junk value 0; a sequence that reaches its bound. |
| `abstraction`: choosing definitions, models and nodes | `BLUEPRINT.md`; `DECISIONS.md` | The blueprint was written before the proofs, its nodes beyond the two the brief fixes are your own choice with a reason, and its "Did the plan hold?" section is honest. Every modelling choice is named with its reason and one alternative: `p % 4 = 3` rather than Mathlib's `p ≡ 3 [MOD 4]`, which the imports leave out; two forms of "infinitely many" and the bridge between them; `4 * n! - 1` rather than `4 * (product of the primes found so far) - 1`; which nodes went into the contract (in option (b): `sSup (Set.range a)` rather than `⨆ n, a n`, `Monotone` rather than `StrictMono`, and why node 2 needs no bound). The "Not proved" section is specific (how many such primes lie below a bound, primes that leave remainder 1, other moduli, what the kernel and the imports are trusted for). |
| `acceptance`: statements an implementer or an agent cannot game | `STATEMENTS.md`; `MEMO.md`, the hand-off | Every statement has the test or false variant it rejects, and why that wrong version is plausible. For the hand-off, you say exactly what your contract let through and why, name the rule of the brief that a contract of statements cannot express, and say what would enforce it: the grader's import allow-list, nodes in the contract, or both, with the cost of each. |
| `search`: finding, reading and applying library facts | `MEMO.md`, "What I learned from Lean" | You name each library fact you used (in (a) `Nat.minFac_prime`, `Nat.mul_mod`, `Nat.dvd_of_mod_eq_zero`, `Nat.dvd_factorial`, the `Set.Infinite` bridge, …; in (b) `le_csSup`, `exists_lt_of_lt_csSup`, `Metric.tendsto_atTop`, `Real.sSup_of_not_bddAbove`, …), how you found or checked it (`exact?`, `apply?`, `#check`, a lesson card), and why the forbidden ones were not an option. |

## Reading your score

- **18 to 21**: you can plan and run a formalization on your own. Start `capstones/your-theorem/` with these five documents as your template, or the Mastery path.
- **12 to 17**: redo the document for your lowest skill; that is where the next formalization will push.
- **below 12**, or any cap applied: go back to the lesson named beside your lowest skill: `reading-goals` 04-01 and 04-06; `intent` 12-01; `evidence` 12-05; `adversarial-inputs` 12-03; `abstraction` 36-05; `acceptance` 12-01 and 36-05; `search` 30-02 and 11-03.
