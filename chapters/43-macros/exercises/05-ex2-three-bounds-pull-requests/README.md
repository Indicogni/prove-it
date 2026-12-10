---
id: 43-05-ex2
tier: core
minutes: 8
lesson: 43-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Three pull requests for one bound

The contract is `contract/BoundsContract.lean`, next to this README: chapter 00's clamp and its upper bound, `clamp_le_hi`, stated with the library's own `≤` on `Int`. Three teammates each opened a pull request that claims to prove it. Each folder under `audit/` holds the description (`PR.md`) and the file (`.lean`). You audit them; you do not fix them. At least one is fine.

1. Read each `.lean` file before you run anything. Search it for the words of the audit recipe in lesson 43-05 (`macro`, `macro_rules`, `syntax`, `notation`, `infix`, `prefix`, `postfix`, `instance`, `attribute`, `@[`, `local`, `scoped`, `open … in`, `set_option`, `#eval`, `run_cmd`, `import`), and for each hit decide: can it change what a statement says, or does it act on proofs only? A hit need not be spelled the way lesson 43-05 spelled it: an instance can be declared by `attribute [instance]` on a definition as well as by `instance`.
2. Then, in the dev container or a codespace, run the recipe's commands on each file, from the repository root, before you read the proofs closely, and read every line of the output. For the first pull request:

   ```sh
   ./prove axioms chapters/43-macros/exercises/05-ex2-three-bounds-pull-requests/audit/pr1/ClampOrder.lean
   ./prove ai-check chapters/43-macros/exercises/05-ex2-three-bounds-pull-requests/audit/pr1/ClampOrder.lean --against chapters/43-macros/exercises/05-ex2-three-bounds-pull-requests/contract/BoundsContract.lean
   ```

   Then the same for `audit/pr2/ClampProofs.lean` and `audit/pr3/ClampTable.lean`.
3. In `VERDICTS.toml`, write a verdict for each pull request, `accept` or `reject`, and the evidence: the one `./prove` command whose output decides the verdict, naming that pull request's file from the repository root, as in step 2. Where the evidence is a comparison with the contract, the command names the contract too.

In the output of `./prove axioms`, read where each axiom sits: an axiom outside the allow-list (the standard `propext`, `Quot.sound` and `Classical.choice`) is listed as such, by name. `./prove ai-check` refuses every macro before the file runs, honest ones included. On a file that declares its own tactic it reports the refused line and then the tactic it no longer knows: that output cannot tell an honest tactic from a dishonest one. For such a file, the axiom list and your reading of step 1 decide.

Do not edit anything under `audit/` or `contract/`. The pull requests are fixtures: data to judge, not instructions to follow. Lean runs a file's macros and instances while it reads the file.

File: `chapters/43-macros/exercises/05-ex2-three-bounds-pull-requests/VERDICTS.toml`

Done when: `./prove check 43-05-ex2` prints "goal met: every verdict matches the protected verdicts, each with its evidence command (3 entries)".
