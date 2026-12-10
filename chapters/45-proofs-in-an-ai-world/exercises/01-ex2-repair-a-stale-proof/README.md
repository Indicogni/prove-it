---
id: 45-01-ex2
tier: core
minutes: 8
lesson: 45-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Repair a stale proof

An assistant proved two small facts about the scoreboard: a board with a score has a positive length, and a board of length zero has top score zero. Each proof is one line and names a library lemma, and the reply says both proofs were checked. Its file is `audit/StaleReply.lean` (provenance: curated, written by the course to show one realistic mistake). In `StaleProof.lean` the same statements are locked, with a witness under each, and the proofs are yours.

1. Run the assistant's file as it is:

   ```sh
   ./prove check chapters/45-proofs-in-an-ai-world/exercises/01-ex2-repair-a-stale-proof/audit/StaleReply.lean
   ```

   Read the first error: which word does Lean underline, and what does it say about it? Read the other errors too, and decide which are new problems and which follow from the first.
2. Each stale name stood for a fact. Say in words what fact the proof needs at that point, for example "a board that is not empty has a positive length".
3. Find the name that states that fact on this pin. Ask `exact?` at the goal, or, where the name sat inside a longer line, state the fact on its own with `have` and ask `exact?` there. You can also search the pinned documentation (lesson 11-03).
4. In each GAP of `StaleProof.lean`, write the assistant's line with the current name in place of the stale one, delete the `-- GAP` comment at the end of the `sorry` line (keep the `>>>` and `<<<` lines), and run `./prove check 45-01-ex2`.

The search tactics help while you work and are refused in the answer (`exact?`, `apply?`, `rw?`, `simp?`, `show_term`, `try?`): leave the names you found. Library names are the point of this item, so the check requires that each proof name a current name of the fact the stale line stood for. It looks for that name in the proof, and accepts any current name of the fact, including the one `exact?` prints. A proof that never names one, a case split for example, is refused for that reason. Aim for a repair with no deprecation warning: a name the library still accepts but has replaced will break on a later version. The check does not refuse such a warning yet, so read the build's output yourself.

Repo path: `chapters/45-proofs-in-an-ai-world/exercises/01-ex2-repair-a-stale-proof/StaleProof.lean`

Done when: `./prove check 45-01-ex2` prints "goal met: pass".
