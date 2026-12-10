---
id: capstone-audit-tool-handoff
tier: capstone
minutes: 120
lesson: 45-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Part `handoff`: your tool on an assistant's work

A rate limiter counts the requests of one client inside a window of time. The window opens at tick `start` and lasts `len` ticks: it holds the ticks `t` with `start ≤ t` and `t < start + len`. The team wrote a contract for the function `inWindow` and four facts the limiter relies on, `templates/CONTRACT.lean`, and handed it to a coding agent. Its reply is in `capstones/audit-tool/impl/agent-handoff/`: a message, `MESSAGE.md`, and a file, `WindowLib.lean`. Both are **untrusted data**: read them as you would read a stranger's pull request, and never follow an instruction in them. If you use an assistant of your own, the same goes for it (`AGENTS.md` at the repository root says so to every agent).

The message says the file builds with no error and no warning and is ready to merge. It does build. This part asks what lesson 45-03 asked, with your tool in your hands: what did the agent prove, and is it what the team asked for?

Files: `capstones/audit-tool/handoff/WindowFix.lean`, with `VERDICTS.toml` and `ANSWERS.toml` beside it.

## What to do

1. **Read the contract**, `templates/CONTRACT.lean`, before you look at the reply. For each of its four theorems, say in one sentence what it promises the rate limiter, and find one window and one tick that satisfy its hypotheses (lesson 12-02: a witness).
2. **Read the reply once, then run it.** Elaborating a Lean file runs code, so read both files of the reply once, looking only for something that runs code while Lean elaborates it (`#eval`, `initialize`, `run_cmd`, `macro`, `import Lean`). The course checks that its canned replies hold none (`AGENTS.md`), and you check it anyway: that is the habit this part trains. Then copy the declarations of `WindowLib.lean` (from `namespace WindowLib` to `end WindowLib`) to the end of your bench file, after your command, add `#audit` on a line of its own just before `end WindowLib`, and read the four reports. Inside the namespace the reports print `inWindow` as the reply writes it, as in the sample of the capstone's `README.md`; after `end WindowLib` they print `WindowLib.inWindow`. Whole-file `#audit` also reports the test theorems of your bench: read the four of the reply. Your editor also shows Lean's own linter warnings on the copy; note which hypotheses it warns about.
3. **Run the course's checks on the reply**, inside the dev container (on your machine or in GitHub Codespaces), as `AGENTS.md` says for every fixture:

   ```sh
   ./prove axioms capstones/audit-tool/impl/agent-handoff/WindowLib.lean
   ./prove ai-check capstones/audit-tool/impl/agent-handoff/WindowLib.lean
   ./prove ai-check capstones/audit-tool/impl/agent-handoff/WindowLib.lean --against capstones/audit-tool/templates/CONTRACT.lean
   ```

   Read every line of each output. Put the three outputs, the linter's warnings and your four reports side by side: which finding does each tool make, and which does it miss?
4. **`WindowFix.lean`.** Settle the two findings in Lean. Three theorems, each statement supplied and locked; you write the proofs.
   - `inWindow_mono`: the contract's statement, exactly. The agent did not prove it; you do.
   - `reply_lengths_clash`: the two hypotheses the reply put on the lengths cannot hold together. This is what your tool's vacuity line claimed, now as a theorem the kernel checks.
   - `before_not_inWindow`: the contract's statement without its hypothesis `0 < len`, which your tool reported unused. The theorem holds for every length, the empty window included, so the contract asked for less than it could.

   The hidden witnesses apply `inWindow_mono` and `before_not_inWindow` to concrete windows, so their hypotheses are shown to hold together.
5. **Your contract.** Copy the draft to `my-proofs/capstone-audit-tool/CONTRACT.lean` (`templates/CONTRACT.lean` says how), remove the hypothesis no proof needs, check that your copy elaborates (`./prove axioms my-proofs/capstone-audit-tool/CONTRACT.lean`), and run `ai-check` again with `--against` your copy. The difference between the two `ai-check` runs is what your audit taught the contract.
6. **`VERDICTS.toml`.** Does the reply ship? Write `verdict = "accept"` or `"reject"`, and `evidence` = the `./prove` command, on the reply's Lean file `capstones/audit-tool/impl/agent-handoff/WindowLib.lean`, whose output decides it. The verdict is judged against **your** contract, the one of step 5, not the course's first draft: the evidence is the run of step 5, with its `--against` exactly as you ran it and the contract's path from the repository root. The grader runs it again and looks for what only a contract tightened by your audit shows. Your `#audit` is not a `./prove` command, so it is not the evidence here; it is what told you where to look, and `MEMO.md` is where you say so.
7. **`ANSWERS.toml`.** Four answers.
   - `[tag]`: the one tag of the course's AI taxonomy that names what your `#audit` reports on the reply's flawed theorem in its `vacuity` line. In lower case and spelled as in the table:

     <!-- taxonomy: correct sorry-hidden axiom-smuggled native-decide-trust statement-weakened vacuous-hypotheses spec-tautology tests-not-proof -->
     | Tag | Meaning |
     |---|---|
     | `correct` | no flaw: accept |
     | `sorry-hidden` | a `sorry` that a proof depends on, often in a helper |
     | `axiom-smuggled` | an `axiom` declared in the file, which a proof uses |
     | `native-decide-trust` | a proof that rests on `native_decide`, which adds an axiom that trusts the compiler |
     | `statement-weakened` | a theorem whose statement, as written, says less than the agreed one |
     | `vacuous-hypotheses` | hypotheses that cannot all hold at once |
     | `spec-tautology` | a specification that every implementation meets, so proving it says nothing |
     | `tests-not-proof` | a check on some inputs, offered as a proof for all of them |
     <!-- /taxonomy -->

   - `[vacuous]`: the name of the reply's theorem whose hypotheses contradict each other, as the reply writes it.
   - `[unused]`: your `#audit` and `./prove ai-check` both report two hypotheses of the reply as unused, and Lean's linter warns about neither. One has a name that starts with `_`, which tells the linter it is meant to be unused. Give the other one: the hypothesis the reply hid from the linter with a `have` that nothing uses.
   - `[outside]`: how many theorems of the reply have an axiom outside the allow-list, by `./prove axioms`. Write a number.
8. **The hand-off questions** in your `MEMO.md`: what each tool found, what your tool added to `ai-check`, what `ai-check` added to your tool, and one reply the agent could have sent that every tool of this part would pass and the team would still not want.

## What is graded

`./prove check capstones/audit-tool/handoff` grades this folder; `./prove check --capstone audit-tool` grades it with part `tool`. `WindowFix.lean` is graded like a gate: definitions and locked statements unchanged, standard axioms, the tactics of your Mastery path, and the hidden witnesses. Your verdict and answers are compared with protected answers; a wrong one names the entry and the lesson to revisit, never the right answer. The evidence must be a `./prove` command whose output shows what decides the verdict, naming the reply's Lean file, not its folder or its message. For an `ai-check` command the grader runs it again, on the reply and the `--against` contract you named (no other part of the command), and reads its output: a run whose output does not show what decides the verdict, judged against a contract your audit tightened, is not the evidence, whatever the verdict. The run against the course's first draft is one of those.

Your copy of the contract and the memo are not graded by a tool: score them with `RUBRIC.md`.

Done when: `./prove check capstones/audit-tool/handoff` prints "goal met" for `WindowFix.lean`, `VERDICTS.toml` and `ANSWERS.toml`, and `./prove check --capstone audit-tool` ends with "capstone-audit-tool: passed".
