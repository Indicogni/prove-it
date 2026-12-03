<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Rubric: the policy-engine capstone

The tools grade D1 to D4 (`BRIEF.md`). This rubric scores the four documents of D5, and through them the judgement the tools cannot see. Score yourself honestly: the score is recorded nowhere, and its only use is to show you which skill to practise next.

## The caps come first

A capstone whose statements say nothing cannot earn credit for explaining them. Apply these caps before you score:

| If … | then … |
|---|---|
| `./prove check --capstone policy-engine` does not pass | every skill scores at most 1 |
| a block in `STATEMENTS.md` has an empty last line: no wrong version or kill it rejects, and, for a theorem with a hypothesis, no witness | **acceptance** scores at most 1 |
| your hand-off verdict in `MEMO.md` has no `./prove` command as its evidence | **evidence** scores 0 |
| your `CONTRACT.lean` is the first draft unchanged, or does not elaborate | **acceptance** scores 0 |
| `DECISIONS.md` has no "Not proved" section, or the section is empty | **abstraction** and **evidence** score at most 1 |

## The seven skills

Each skill scores 0, 1, 2 or 3. A 3 is the standard in the right-hand column; a 2 is solid work with one gap; a 1 is present but thin; a 0 is missing.

| Skill | Where it shows | 3 looks like |
|---|---|---|
| `reading-goals`: reading proof states and error messages | `MEMO.md`, "What I learned from Lean" | You name one step where you were stuck, say what the goal was in your own words, what the Infoview or the error told you, and what you changed. Good candidates: the `swap` case of `authorize_perm`; the `login` case of `inv_step` with `Safe` alone as the invariant, and what was missing from the context; a `cases c <;> cases d` that left a goal with an `if` on literal values; a mutation report that named a wrong simplifier you did not expect to survive. |
| `intent`: stating what you mean as a theorem | `STATEMENTS.md`, English column | Every English sentence can be checked against its Lean statement word by word: "for every pack and every request", the same hypotheses, nothing added. For `spec`, `SliceOk` and `Inv`, the English came first and the Lean says the same. |
| `evidence`: knowing what a proof, a test, a decider or a check covers | `MEMO.md`, the evidence table and the verdict | The verdict names the command and the line of its output that decides it, and says why the run against the draft was not enough. The evidence table says, for each method you used (`#guard` on the pack, `decide` in the witnesses, a theorem for every request, an inductive invariant for every reachable state, mutation against the wrong simplifiers and slices, `ai-check`), what it covers and what it leaves, in this capstone's terms. |
| `adversarial-inputs`: edge cases such as missing attributes, empty packs and duplicates | `DECISIONS.md` | You list the inputs where something could go wrong and what each statement says there: an empty pack; a pack with a policy twice; a request with no risk score; `x == x` on a missing attribute; a wildcard action scope; a forbid whose condition is `never`; a token revoked before it is handed out; a token logged in again after a logout; a revoked session that logs out. For each, whether the engine does what a security reviewer would want. |
| `abstraction`: choosing definitions, models and invariants | `DECISIONS.md` | Every modelling choice is named with its reason and one alternative: a pack as a list rather than a set (and what `authorize_congr` buys back); conditions as `Bool` that fail closed rather than a three-valued result or an error; attributes as a list of pairs; dead policies as "condition `never`" only; the gateway as three lists with guards on `login` and `revoke`, and why your `Inv` says what it says beyond `Safe`. The "Not proved" section is specific: the compiled engine, Cedar, speed of the optimized pack, policies from a parser, time, tokens that expire, two gateways that share the revoked list. |
| `acceptance`: statements an implementer or an agent cannot game | `STATEMENTS.md`, `CONTRACT.lean`, `MEMO.md` "The hand-off" | Each statement has the wrong version it rejects and why that wrong version is plausible. Your contract rejects the agent's slice and the do-nothing slice, and you name one more slice an agent could hand back that meets every statement of your contract and is still not what the team wants, with the statement you would add or why none can. |
| `search`: finding, reading and applying library facts | `MEMO.md`, "What I learned from Lean" | You name each library fact you used (the permutation facts, the `simp` facts about `||` and `∈` that `simp?` reports), how you found or checked its statement (`#check`, `simp?`, `exact?`), and why the ones the policy refuses were not needed. |

## Reading your score

- **18 to 21**: you can do this on your own work. Keep these documents as your template for the next piece of security-relevant code you touch.
- **12 to 17**: redo the document for your lowest skill. The lessons beside each skill below are where to look.
- **below 12**, or any cap applied: go back to the lesson named beside your lowest skill: `reading-goals` 04-01 and 11-01; `intent` 12-01; `evidence` 12-05; `adversarial-inputs` 12-03; `abstraction` 25-01 and 26-03; `acceptance` 22-04 and 26-05; `search` 11-03.
