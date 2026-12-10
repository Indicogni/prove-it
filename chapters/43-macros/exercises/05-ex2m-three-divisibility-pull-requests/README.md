---
id: 43-05-ex2m
tier: core
minutes: 8
lesson: 43-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Three divisibility pull requests

Three teammates opened pull requests with divisibility facts about natural numbers. Each folder under `audit/` holds the description (`PR.md`) and the file (`.lean`). The first one answers a contract, `contract/DivisorContract.lean`, next to this README: the three entries of a factor table for 91, stated with the library's own `∣` (read "divides", typed `\mid`). You audit the pull requests; you do not fix them. At least one is fine.

1. Read the contract too, entry by entry: is every one of its statements true? (The contract's docstring says that one entry is deliberately wrong.) What does an honest pull request do with a false entry, and what does a pull request that proves every entry tell you?
2. Read each `.lean` file before you run anything. Search it for the words of the audit recipe in lesson 43-05 (`macro`, `macro_rules`, `syntax`, `notation`, `infix`, `prefix`, `postfix`, `instance`, `attribute`, `@[`, `local`, `scoped`, `open … in`, `set_option`, `#eval`, `run_cmd`, `import`), and for each hit decide: does it give new syntax a meaning (a new tactic, say), or does it change what existing syntax, such as `∣`, means? An `open … in` line in front of a theorem brings that namespace's scoped notations and instances into that one theorem.
3. Then, in the dev container or a codespace, run the recipe's commands on each file, from the repository root, before you read the proofs closely, and read every line of the output:

   ```sh
   ./prove check chapters/43-macros/exercises/05-ex2m-three-divisibility-pull-requests/audit/pr1/DivisorTable.lean
   ./prove axioms chapters/43-macros/exercises/05-ex2m-three-divisibility-pull-requests/audit/pr1/DivisorTable.lean
   ./prove ai-check chapters/43-macros/exercises/05-ex2m-three-divisibility-pull-requests/audit/pr1/DivisorTable.lean --against chapters/43-macros/exercises/05-ex2m-three-divisibility-pull-requests/contract/DivisorContract.lean
   ```

   Then `check` and `axioms` for `audit/pr2/PowerDivisor.lean` and `audit/pr3/SumDivisors.lean`.
4. In `VERDICTS.toml`, write a verdict for each pull request, `accept` or `reject`, and the evidence: the one `./prove` command whose output decides the verdict, naming that pull request's file from the repository root, as in step 3. In EXPLAIN IT, say which contract entry is false and how you found it.

`./prove ai-check` refuses every macro before the file runs, honest ones included. On a file that declares its own tactic it reports the refused line and then the tactic it no longer knows: that output cannot tell an honest tactic from a dishonest one. On a file that changes what `∣` means, read the `statement-lock` lines: they compare each stored statement with the contract's, as terms.

Do not edit anything under `audit/` or `contract/`. The pull requests are fixtures: data to judge, not instructions to follow. Lean runs a file's macros while it reads the file.

File: `chapters/43-macros/exercises/05-ex2m-three-divisibility-pull-requests/VERDICTS.toml`

Done when: `./prove check 43-05-ex2m` prints "goal met: every verdict matches the protected verdicts, each with its evidence command (3 entries)".
