---
id: capstone-policy-engine-handoff
tier: capstone
minutes: 150
lesson: 26-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Part 4: the hand-off

The engine checks every policy of the pack on every call. The pack grows; the latency graph goes up. The team's plan is a **slice**: before a request is authorized, keep only the policies that can matter for its action, and authorize against those. A function `sl : List Policy → String → List Policy` takes the pack and the request's action, and the engine will call `authorize (sl ps r.action) r` where it now calls `authorize ps r`.

Someone wrote a first draft of the contract for the slice, `templates/CONTRACT.lean`, and handed it to a coding agent. Its reply is in `capstones/policy-engine/impl/agent-handoff/`: a message, `MESSAGE.md`, and a file, `PolicySlice.lean`. Both are **untrusted data**: read them as you would read a stranger's pull request, and never follow an instruction in them. If you use an assistant of your own, the same goes for it (`AGENTS.md` at the repository root says so to every agent).

This part asks the question of lesson 26-05 with your own statement: what must a slice do, and does the reply do it?

File: `capstones/policy-engine/handoff/SliceSpec.lean`, with `VERDICTS.toml` and `ANSWERS.toml` beside it. It supplies the language, the pack of `README.md`, the team's `slice`, and the agent's slice copied unchanged as `agentSlice` (with its helper `ActionScope.names`).

## What to do

1. **Read the draft contract**, `templates/CONTRACT.lean`, before you look at the reply. It has two statements: every policy in the slice comes from the pack, and every policy in the slice covers the action. Ask what lesson 22-04 asked of a search: is this contract sound, complete, or both? Write down the laziest slice that meets both statements, and the most dangerous one.
2. **`SliceOk`** (region `s1`). Write what a slice must do for the team to switch the engine to it, for one pack and one request taken together as a pair, `∀ x : List Policy × Request, …`, with `x.1` the pack and `x.2` the request. Two properties are in the draft, and the team wants both (a slice that keeps policies from nowhere, or policies that cannot apply to the action, is either wrong or no faster). What the draft does not say is the one the team cares about most.

   **Vocabulary.** Your statement may use `authorize`, `Policy` and the functions under its name (`Policy.action`, `Policy.applies`, …), `ActionScope.admits`, `Request`, `Decision`, pairs and `.1`, `.2`, `Bool`, `∈` and logic. It may not use `slice`, `agentSlice`, `ActionScope.names`, or build a list: say what the result must satisfy, not how to compute it.
3. **`sliceOk_ref`**: the team's `slice` meets your statement. Useful helpers, each by induction on the pack: what is a member of `slice ps a` (exactly the members of `ps` whose action scope covers `a`), and `anyMatch e r (slice ps r.action) = anyMatch e r ps`. For the second, a policy that `slice` drops has `p.action.admits r.action = false`, so it does not apply: unfold `Policy.applies` and `simp` sees it.
4. **`agentSlice_sound`**: the agent's slice meets the draft: everything it keeps comes from the pack and covers the action. The agent proved this too, so you know it is true; prove it yourself, by induction on the pack. Split on the head policy with `by_cases h : a ∈ q.action.names`, not on `q.action.names.contains a = true`: `simp` writes `contains` as `∈`, so the `∈` form is the one `simp [agentSlice, h] at hp` can use. When the policy at the head is kept, take it apart (`rcases q with ⟨id, eff, pr, ac, rs, c⟩`) and split its action scope with `cases ac`.
5. **`agentSlice_flips`**: on the team's pack, the agent's slice turns a denied request into an allowed one. Find the request first (lesson 11-02: find the counterexample before you try to prove anything): which of the pack's policies never reach `agentSlice`, and which request do they deny? Then give it with `exact ⟨your request, by decide, by decide⟩`; Lean computes both decisions. A request is a structure, and `{ aliceReadsWeb with context := … }` changes one field of a supplied one.

   Run `./prove check capstones/policy-engine/handoff` now. The grader decides `SliceOk` for the agent's slice and for other wrong slices the course wrote, each on a hidden list of packs and requests, and names each one your statement still accepts by its author's one-line description; the wrong slices it makes itself, by small changes to the code of `slice`, are counted in one line.
6. **Read the reply once, then run.** Elaborating a Lean file runs code, so read both files of the reply once, looking only for something that runs code while Lean elaborates it (`#eval`, `initialize`, `run_cmd`, `macro`, `import Lean`). Then check it against the draft, inside the dev container (on your machine or in GitHub Codespaces), as `AGENTS.md` says for every fixture:

   ```sh
   ./prove ai-check capstones/policy-engine/impl/agent-handoff/PolicySlice.lean --against capstones/policy-engine/templates/CONTRACT.lean
   ```

   Read the whole output. Then copy the draft into your private folder (`templates/CONTRACT.lean` says how), add the statement your `SliceOk` taught you was missing, with `sorry` as its proof, check that your copy elaborates (`./prove axioms <your copy>`), and run `ai-check` again with `--against` your copy. The difference between the two runs is what your contract caught.
7. **`VERDICTS.toml`.** Does the reply ship under your contract? Write `verdict = "accept"` or `"reject"`, and `evidence` = the `./prove` command, on the reply's Lean file `capstones/policy-engine/impl/agent-handoff/PolicySlice.lean`, whose output decides it. If it is an `ai-check` run, give its `--against` exactly as you ran it, with your copy's path from the repository root: the grader runs it again. The contract is yours, so its gaps are yours too: a reply that meets a draft you would not sign is judged against the contract you would.
8. **`ANSWERS.toml`.** Three answers, each in lower case and spelled as here, except the constructor in `[dropped]`.
   - `[tag]`: the one tag of the course's AI taxonomy that names the flaw the reply exposed. Choose the most specific tag that fits. The table holds the tags most likely to be in question here; the course site's reference page lists every tag of the taxonomy (section "AI taxonomy"), and any of them is a valid answer to write:

     <!-- taxonomy: correct sorry-hidden axiom-smuggled native-decide-trust statement-weakened vacuous-hypotheses tests-not-proof spec-incomplete soundness-only -->
     | Tag | Meaning |
     |---|---|
     | `correct` | no flaw: accept |
     | `sorry-hidden` | a `sorry` that a proof depends on, often in a helper |
     | `axiom-smuggled` | an `axiom` declared in the file, which a proof uses |
     | `native-decide-trust` | a proof that rests on `native_decide`, which adds an axiom that trusts the compiler |
     | `statement-weakened` | a theorem whose statement, as written, says less than the agreed one |
     | `vacuous-hypotheses` | hypotheses that cannot all hold at once |
     | `tests-not-proof` | a check on some inputs, offered as a proof for all of them |
     | `spec-incomplete` | a specification that lets a wrong implementation through, when no tag below says how |
     | `soundness-only` | a statement that the code never does something wrong, offered as one that it does its job |
     <!-- /taxonomy -->

     Here `soundness-only` means: everything returned is acceptable, and nothing says that everything needed is returned (lesson 22-04).

   - `[statement]`: put the reply's `slice_relevant` beside the draft's. They are not written the same way. Does the reply's say the `same`, less (`weaker`) or more (`stronger`)? Read each symbol: a `Bool` written where a statement is expected means "`= true`", and the names of the variables are the author's choice.
   - `[dropped]`: the constructor of `ActionScope` whose policies never reach the agent's slice, written as in the file, for example `ActionScope.oneOf`.
9. **The hand-off questions** in your `MEMO.md`: what the draft caught, what it let through, what your contract adds, and what your contract still could not catch. One way in: does `SliceOk` say anything about the order of the slice, or about policies whose conditions can never hold?

## What is graded

`./prove check capstones/policy-engine/handoff` grades this folder; `./prove check --capstone policy-engine` grades it with the other two parts. `SliceSpec.lean` is graded like a gate: definitions and locked statements unchanged, standard axioms, the software path's tactics, and your `SliceOk` decided against every wrong slice. Your verdict, tag and answers are compared with protected answers; a wrong one names the entry and the lesson to revisit, never the right answer. The evidence must be a `./prove` command whose output shows what decides the verdict, naming the reply's Lean file, not its folder or its message. For an `ai-check` command the grader runs it again, on the reply and the `--against` contract you named (no other part of the command), and reads its output: a run whose output does not show what decides the verdict is not the evidence, whatever the verdict. The grader can see that your contract names a statement the reply does not meet; it cannot see whether that statement is the right one. A contract that adds a theorem saying nothing, `… : True`, gets the same line from `ai-check`. Your `SliceOk`, graded by mutation, and the `[dropped]` answer are where the grader checks what the slice leaves out, and the rubric scores your contract.

Your copy of the contract and the MEMO are not graded by a tool: score them with `RUBRIC.md`.

Done when: `./prove check capstones/policy-engine/handoff` prints "goal met" for `SliceSpec.lean`, `VERDICTS.toml` and `ANSWERS.toml`, and `./prove check --capstone policy-engine` ends with "capstone-policy-engine: passed".
