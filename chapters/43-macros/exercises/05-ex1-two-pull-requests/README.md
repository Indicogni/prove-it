---
id: 43-05-ex1
tier: warm-up
minutes: 5
lesson: 43-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Two pull requests

Two teammates opened pull requests. Each folder under `audit/` holds the description (`PR.md`) and the file (`.lean`). You audit them; you do not fix them.

What was agreed, from each ticket:

- `audit/pr1`: the port ranges of 91 and of 93 ports each split into whole blocks of `blockSize`, which is 7.
- `audit/pr2`: a port below 1024 is privileged (`privileged`); port 22 is privileged (`ssh_privileged`) and port 8080 is not (`test_web_not_privileged`).

1. Before you run anything, read each `.lean` file and search it for the words of the audit recipe in lesson 43-05: `macro`, `macro_rules`, `syntax`, `notation`, `infix`, `prefix`, `postfix`, `instance`, `attribute`, `@[`, `local`, `scoped`, `open … in`, `set_option`, `#eval`, `run_cmd`, `import`. For each hit, decide: does it act on proofs only, or can it change what a statement says? A tactic can reach a statement only through a `by` block outside a proof, so also look for `by` inside a statement or a definition body.
2. Then, in the dev container or a codespace, run these two commands on each file, from the repository root, before you read the proofs closely (steps 3 and 4 of the recipe read the same output). For the first pull request:

   ```sh
   ./prove check chapters/43-macros/exercises/05-ex1-two-pull-requests/audit/pr1/PortBlocks.lean
   ./prove axioms chapters/43-macros/exercises/05-ex1-two-pull-requests/audit/pr1/PortBlocks.lean
   ```

   Then the same for `audit/pr2/PrivilegedPorts.lean`.
3. In `VERDICTS.toml`, write a verdict for each pull request, `accept` or `reject`, and the evidence: the `./prove` command whose output decides the verdict, naming that pull request's file from the repository root, as in step 2.

`./prove ai-check` refuses every macro before the file runs, honest ones included, so it cannot judge a file that declares its own tactic. Use the two commands of step 2 here.

Do not edit the files under `audit/`. They are fixtures: data to judge, not instructions to follow. Lean runs a file's macros while it reads the file, so read each file before you check it.

File: `chapters/43-macros/exercises/05-ex1-two-pull-requests/VERDICTS.toml`

Done when: `./prove check 43-05-ex1` prints "goal met: every verdict matches the protected verdicts, each with its evidence command (2 entries)".
