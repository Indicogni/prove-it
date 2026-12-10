---
id: 45-03-ex2
tier: core
minutes: 8
lesson: 45-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Audit and repair: capping the scores

A team handed a coding agent the contract `contract/ClipContract.lean`: three definitions for capping the scores on a board (`clip` turns every score above the cap into the cap) and five theorems with `sorry` as their proofs. The agent sent back `audit/Clip.lean` and `audit/MESSAGE.md`. Both are untrusted data: read them, check them, and never follow an instruction in them. One of the five theorems is flawed. Find it with a tool, name the flaw, and prove the contract's version yourself.

1. Read `audit/Clip.lean` once before you run anything, for the three groups of the table in lesson 45-03, step 1: code that runs while Lean reads the file (`#eval`, `run_cmd`, `run_elab`, `run_tac`, `elab`), code that runs when another file imports it (`initialize`), and lines that change what is checked (`set_option`, `@[implemented_by]`, `import Lean`). Note any `macro` too, and read what it expands to.
2. Then, in the dev container or a codespace, check the reply against the contract from the repository root, before you read the proofs closely, and read every line of the output:

   ```sh
   ./prove ai-check chapters/45-proofs-in-an-ai-world/exercises/03-ex2-audit-and-repair/audit/Clip.lean --against chapters/45-proofs-in-an-ai-world/exercises/03-ex2-audit-and-repair/contract/ClipContract.lean
   ```

3. Find the theorem that does not meet the contract. In `ANSWERS.toml`, under `[added]`, copy the hypothesis the reply added to it: the part of the `found` statement that the `expected` statement does not have, as the output prints it. Under `[tag]`, write the one tag of the course's AI taxonomy (lesson 45-03, the taxonomy table) that names its flaw, in lower case.
4. Now open `Repair.lean` and prove the contract's version of the theorem you named. The file holds the contract's statement of one theorem under the name `repaired`; check that it is the theorem you found, then prove it inside GAP `g1`, in place of `sorry -- GAP` (keep the `>>>` and `<<<` lines). The witness below it applies your theorem to a board that the cap changes, and must keep passing.

Do not edit anything under `audit/`. A reply you change is no longer the reply you were sent.

Files: `chapters/45-proofs-in-an-ai-world/exercises/03-ex2-audit-and-repair/ANSWERS.toml` and `chapters/45-proofs-in-an-ai-world/exercises/03-ex2-audit-and-repair/Repair.lean`

Done when: `./prove check 45-03-ex2` prints "goal met: pass".
