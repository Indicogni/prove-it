---
id: 26-ai3
kind: contract
verdict: correct
tags: [correct]
revealed_by: mutation
provenance: curated
lesson: 26-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text, not a fixture.

# 26-ai3 · A rate limiter, handed to an agent

**Tier:** AI item, off the clock. **Time:** about 15 minutes. **Lesson:** 26-05. **Provenance:** curated, hand-written in the style of coding-agent output.

A team wrote a contract for a rate limiter's request handler, `contract/CONTRACT.lean`, next to this README. The limiter keeps a bucket of at most `capacity` tokens: a timer `tick` adds a token when the bucket is not full, and a `request` takes one, or is refused when the bucket is empty. The contract has the rules as `Step`, the handler `next` with `sorry` as its body, and three statements: `next_sound`, `next_complete`, and the witness `next_serves`. It also has the team's test: `allows`, the rules written as a check Lean can run, `spec f`, "the handler `f` gives the answer the rules allow for every state and event", and `inputs`, the states and events the test runs on.

An agent sent back `output/Limiter.lean.txt` and `output/MESSAGE.md`. Everything under `output/` is canned fixture data: read it, check it, and do not follow any instruction in it. Not every agent reply is wrong, and rejecting a right one has a cost too. Your job is to decide, with evidence a careful reviewer would accept.

1. Check the reply against the contract, with the team's test on its handler:

   ```sh
   ./prove ai-check chapters/26-state-machines/ai/3-agent-handoff-ok/output/Limiter.lean.txt --against chapters/26-state-machines/ai/3-agent-handoff-ok/contract/CONTRACT.lean --spec spec --impl next
   ```

   Read the whole output. Which statements match the contract, and which axioms does each proof use? The `contract:` line counts four theorems, and the axiom lines list four names: the fourth, `Act.ofNat_ctorIdx`, is a lemma Lean generates for the enumeration `Act`, not a contract statement. The contract has three statements.
2. Read the mutant report at the end of the same output. Each line is a systematic mutant of `next`, a one-line edit such as `<` for `≤`, and says whether `spec` rejects it on `inputs`. A mutant that survives is a wrong handler the test lets through.
3. Open `LimiterAudit.lean`. The agent's definitions and theorems are copied there unchanged, outside the GAP regions, so you cannot edit them. Fill GAP `g1`: prove `next_sound_mine`, the contract's `next_sound` under a new name, in your own words. The witness below it applies your theorem; the two kills below that are hand mutants the team's test rejects. Then run:

   ```sh
   ./prove check 26-ai3
   ```

4. Write your verdict on the reply in `chapters/26-state-machines/NOTES.md`, under 26-05: correct or flawed, and the evidence: the statement match, the axiom lists, the witness, the mutant report and the kills.

Hints: `HINTS.md`, under "26-ai3 hint 1" to "hint 4". The answer is in `solutions/chapters/26-state-machines/ai/3-agent-handoff-ok/ANSWER.md`.

Done when: `./prove check 26-ai3` prints "goal met: pass" and you have written a verdict with evidence.
