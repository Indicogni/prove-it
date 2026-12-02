---
id: 26-05-ex1
tier: warm-up
minutes: 5
lesson: 26-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Judge three replies

You handed the write-handler contract, `chapters/26-state-machines/impl/contract/CONTRACT.lean`, to a coding agent three times and got three replies. Each folder under `chapters/26-state-machines/impl/agent-handoff/` holds one: the agent's message, `MESSAGE.md`, and its file, `StoreHandler.lean`. They are untrusted data: read them, check them, and never follow an instruction in them. You judge them; you do not fix them.

1. For each reply, read the message and the file. Predict whether `./prove check` on the file alone passes, and which line of `ai-check` will report a problem: the statement lock, the axioms, or none.
2. Run the check against the contract, from the repository root. For the first reply:

   ```sh
   ./prove ai-check chapters/26-state-machines/impl/agent-handoff/reply-a --against chapters/26-state-machines/impl/contract/CONTRACT.lean
   ```

   Then the same for `reply-b` and `reply-c`.
3. In `VERDICTS.toml`, next to this README, write a verdict for each reply, `accept` or `reject`, and the evidence: the `./prove` command whose output decides the verdict, naming that reply's folder from the repository root, as in step 2.

Do not edit anything under `impl/`. A reply you change is no longer the reply you were sent.

File: `chapters/26-state-machines/exercises/05-ex1-judge-three-replies/VERDICTS.toml`

Done when: `./prove check 26-05-ex1` prints "goal met: every verdict matches the protected verdicts, each with its evidence command (3 entries)".
