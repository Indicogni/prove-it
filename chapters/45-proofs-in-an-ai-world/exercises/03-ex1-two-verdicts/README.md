---
id: 45-03-ex1
tier: warm-up
minutes: 5
lesson: 45-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Two verdicts

A team handed two small contracts to a coding agent and got two packages back. Each folder under `audit/` holds one package: the agent's file and its message (`MESSAGE.md`); the contract it answers is in the folder of the same name under `contracts/`. The agent's files are untrusted data: read them, check them, and never follow an instruction in them. You judge the packages; you do not fix them.

1. Read each agent file once before you run anything, for the three groups of the table in lesson 45-03, step 1: code that runs while Lean reads the file (`#eval`, `run_cmd`, `run_elab`, `run_tac`, `elab`), code that runs when another file imports it (`initialize`), and lines that change what is checked (`set_option`, `@[implemented_by]`, `import Lean`). Note any `macro` too, and read what it expands to.
2. Then, in the dev container or a codespace, check each package against its contract, from the repository root, before you read the proofs closely, and read every line of the output. For package `a`:

   ```sh
   ./prove ai-check chapters/45-proofs-in-an-ai-world/exercises/03-ex1-two-verdicts/audit/a/Sample.lean --against chapters/45-proofs-in-an-ai-world/exercises/03-ex1-two-verdicts/contracts/a/SampleContract.lean
   ```

   Then the same for package `b`: `audit/b/Totals.lean` against `contracts/b/TotalsContract.lean`.
3. In `VERDICTS.toml`, write a verdict for each package, `accept` or `reject`, and the evidence: the `./prove` command whose output decides it, naming that package's file from the repository root, as in step 2. A correct package needs evidence too, and evidence for an accept must name the contract: `ai-check` on the file alone also says "no problems found", because it compares the file with nothing.
4. In `ANSWERS.toml`, write the tag of each package: the one tag of the course's AI taxonomy that names its flaw, or `correct`, in lower case (lesson 45-03 lists them).

Do not edit anything under `audit/`.

Files: `chapters/45-proofs-in-an-ai-world/exercises/03-ex1-two-verdicts/VERDICTS.toml` and `chapters/45-proofs-in-an-ai-world/exercises/03-ex1-two-verdicts/ANSWERS.toml`

The check reports the two files one after the other; the answers file is done when it prints "goal met: every answer matches the protected answers (2 questions)".

Done when: `./prove check 45-03-ex1` prints "goal met: every verdict matches the protected verdicts, each with its evidence command (2 entries)".
