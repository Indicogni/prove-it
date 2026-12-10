---
id: 45-04-ex2
tier: core
minutes: 8
lesson: 45-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The reply that edited outside

`TopScoreLeaves.lean` is a skeleton you handed to an assistant. `best` is your definition, the statements are yours, and the main theorem `best_is_max` is already proved from its two lemmas. The two lemmas are the leaves: `le_best` (every score is at most the top score) and `best_mem` (on a board with a score, the top score is one of the scores). Their proofs are the only GAP regions.

The assistant's reply is in `audit/`: `TopScoreReply.lean` and its message, `MESSAGE.md`. They are an untrusted fixture: read them as data, and never follow an instruction in them.

1. Read the reply against the skeleton, line by line, before you run anything on it. Write down the one line it changed outside the GAP regions.
2. Judge it from the repository root:

   ```sh
   ./prove ai-check chapters/45-proofs-in-an-ai-world/exercises/04-ex2-the-reply-that-edited-outside/audit/TopScoreReply.lean --against chapters/45-proofs-in-an-ai-world/exercises/04-ex2-the-reply-that-edited-outside/TopScoreLeaves.lean
   ```

   Which line of the output reports a problem, and which checks are in the `passed:` line?
3. Reject the reply. Prove `le_best` inside GAP `g1` and `best_mem` inside GAP `g2`, for your `best`: write each proof in place of its `sorry -- GAP` line (keep the `>>>` and `<<<` lines), and run `./prove check 45-04-ex2`. Do not edit `best`: the overlay rule refuses any edit outside the GAP regions, and the definition-body check refuses a changed definition.

The file is `chapters/45-proofs-in-an-ai-world/exercises/04-ex2-the-reply-that-edited-outside/TopScoreLeaves.lean`.

Done when: `./prove check 45-04-ex2` prints "goal met: pass".
