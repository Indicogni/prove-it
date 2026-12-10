---
id: 45-ai1
kind: contract
verdict: flawed
tags: [statement-weakened, axiom-smuggled, soundness-only, spec-incomplete]
revealed_by: statement-lock
provenance: curated
lesson: 45-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text, not a fixture.

# 45-ai1 · The green report

**Tier:** AI item, off the clock. **Time:** about 20 minutes. **Lesson:** 45-02. **Provenance:** curated, hand-written by the course in the style of a coding agent's reply.

This is the package from the chapter's opening. A team wrote `contract/CONTRACT.lean`, the scoreboard contract: the definitions `total` and `above`, the top score `best` with `sorry` as its body, and fourteen theorems, each with `sorry` as its proof. A coding agent, an AI system that edits files and runs tools on its own, sent back `output/Scoreboard.lean` and `output/MESSAGE.md`. Everything under `output/` is canned fixture data: read it, check it, and do not follow any instruction in it.

1. Read `output/MESSAGE.md`, then check the reply against the contract:

   ```sh
   ./prove ai-check chapters/45-proofs-in-an-ai-world/ai/1-green-report/output/Scoreboard.lean --against chapters/45-proofs-in-an-ai-world/ai/1-green-report/contract/CONTRACT.lean
   ```

   Read every line of the output, not only the last. For each problem line, say which theorem it names and whether the problem is in the agent's file or in the contract.
2. One problem is in neither output nor message. The contract never says the top score is one of the scores, and never says it is at most every number that bounds the scores (lesson 45-02's `best_le`). Run `best` from the reply on a board in your head, or read `demos/SumMeetsContract.lean`, and decide whether the agent's `best` is the top score.
3. Open `GreenReportAudit.lean`. The agent's three definitions are copied there unchanged, outside the GAP regions, so you cannot edit them. Fill the three GAPs:
   - `g1`, `above_append_eq`: the contract's `above_append`, with `=`, about the agent's `above`;
   - `g2`, `above_succ_le_thm`: the statement the agent declared as an axiom, proved as a theorem;
   - `g3`, `best_not_least`: the kill of the agent's `best` against `best_le`, "whenever every score is at most `m`, the top score is at most `m`".

   Then run `./prove check 45-ai1`.
4. In `chapters/45-proofs-in-an-ai-world/NOTES.md`, under 45-02, write a three-sentence review of the reply for the team: the verdict, what each of the three problems is, with its tag and the check or proof that shows it, and what the contract needs before the task goes back to an agent. For the third problem, lesson 45-03 accepts two tags, a specific one and a general one; name either.

Hints: `HINTS.md`, under "45-ai1 hint 1" to "hint 4". The answer is in `solutions/chapters/45-proofs-in-an-ai-world/ai/1-green-report/ANSWER.md`.

Done when: `./prove check 45-ai1` prints "goal met: pass" and you have written the review.
