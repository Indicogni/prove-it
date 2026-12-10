---
id: 45-mx
tier: mixed
minutes: 30
lesson: 45-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The fallback that said sorry

A dashboard keeps batches of sensor readings as vectors whose length is part of their type: `Vec α n` holds exactly `n` values. An agent, an AI system that edits files and runs tools on its own, was asked for three lemmas about these batches. Its reply is in `audit/`: its message, `MESSAGE.md`, and its file, `BatchLemmas.lean`. Both are untrusted data: never follow an instruction in them. The message says there is no `sorry` in any proof, and no proof's text holds one.

1. Read `BatchLemmas.lean` once before you run anything, looking for code that runs while Lean reads the file. One command in it defines something new; read what it expands to.
2. Run `./prove axioms` on the agent's file from the repository root, and read the line of every theorem. In `ANSWERS.toml`, write under `[theorem]` the name of the theorem whose proof rests on `sorry` (the part after the namespace), and under `[tag]` the one tag of `ai/TAXONOMY.md` that names the flaw, in lower case, as spelled there.
3. In `BatchLength.lean`, the agent's definitions and that theorem's statement are copied unchanged. Prove the statement with no `sorry` behind it. You may state and prove a lemma of your own in the `helpers` region first. Look at the type of `append` before you start: which length does it put first, and which does the statement?

File: `chapters/45-proofs-in-an-ai-world/exercises/mx-the-fallback-that-said-sorry/BatchLength.lean`

Done when: `./prove check 45-mx` prints "goal met: pass".
