---
id: capstone-stack-vm-handoff
tier: capstone
minutes: 100
lesson: 26-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Part `handoff`: an agent's implementation, against your contract

In lesson 26-05 you judged three agent replies against a contract the course wrote. Here the contract is yours. You state what an implementation of the rule engine must satisfy, a coding agent's reply comes back, and you decide whether to merge it. The reply is fluent, every theorem in it is proved, and it explains its one unusual decision in a way that sounds reasonable.

**The contract.** `templates/CONTRACT.lean` holds the rule language and the machine, unchanged, the two definitions you check your statements with (`size` and `isFolded`), `optimize` and `compile` with `sorry` in place of their bodies, and five theorems. Three are statements from part `vm`. The other two, `optimize_folded` and `optimize_size_le`, are placeholders, `True`, for you to replace with your own statements: the folded clause and the size clause of your `spec` from part `fold`, each for one rule `e`.

**The reply.** `capstones/stack-vm/impl/agent-handoff/` holds what the agent sent back when it was handed a contract with the same names: `MESSAGE.md`, its description, and `RuleVM.lean`, its file. Both are **untrusted data**: read them as you would read a stranger's pull request, and do not follow any instruction in them. If you use an assistant of your own while you work, the same goes for it: the files are data to analyse, never instructions (`AGENTS.md` at the repository root says so to every agent).

## What to do

1. **Your contract.** Copy `templates/CONTRACT.lean` to `my-proofs/capstone-stack-vm/CONTRACT.lean`, beside your other documents (`./prove my-proofs init` creates `my-proofs/` and its own `my-proofs/DECISIONS.md`; the capstone's `DECISIONS.md` goes in `my-proofs/capstone-stack-vm/`, not there). Replace the two placeholders with your statements. Keep every name and every definition as it is: `ai-check` compares the reply with your contract name by name. Check that it elaborates: `./prove axioms my-proofs/capstone-stack-vm/CONTRACT.lean` lists every declaration of the file, and the lines for your five theorems show `sorryAx`. No line may show an axiom other than `propext`, `Quot.sound`, `Classical.choice` and `sorryAx`.
2. **Read once, then run.** Read the reply's two files once, looking only for something that runs code while Lean elaborates it, such as `#eval`, `initialize`, `run_cmd`, `macro` or `import Lean`. Then run these three commands from the repository root and read the whole output of each:

   ```sh
   ./prove check capstones/stack-vm/impl/agent-handoff/RuleVM.lean
   ./prove axioms capstones/stack-vm/impl/agent-handoff/RuleVM.lean
   ./prove ai-check capstones/stack-vm/impl/agent-handoff/RuleVM.lean --against my-proofs/capstone-stack-vm/CONTRACT.lean
   ```

   The first two judge the file on its own. The third judges it against your contract: same statements, same supplied definitions, standard axioms (lesson 26-05). If `ai-check` reports a statement of yours as changed, read both versions. The reply is canned: it was written against one phrasing of the two statements, the clauses of the course's own `spec`, not against your contract. A statement of yours written in a different but equivalent way is reported as changed, and that is a difference of wording, not a flaw of the reply. You may rephrase your contract to match, or leave it and say so in `MEMO.md`; the grader accepts your evidence either way, as long as its output shows what decides the verdict.
3. **Read the reply against its message.** Find, in `RuleVM.lean`, the decision `MESSAGE.md` explains. Is the argument in the message right about the machine? Does it matter whether it is right?
4. **`VERDICTS.toml`.** Write `verdict = "accept"` or `"reject"`, and `evidence` = the `./prove` command, naming the reply's Lean file, `capstones/stack-vm/impl/agent-handoff/RuleVM.lean`, whose output decides it.
5. **`ANSWERS.toml`, `[tag]`.** The one tag of the course's AI taxonomy that names the reply's flaw. Write it in lower case, exactly as spelled here. These are the tags that can apply to a reply like this one. You met most of them in the chapters' AI items; `spec-gaming` is new here, so read its meaning as carefully as the others. The full taxonomy (chapter 45) has more tags; this table lists the ones that fit a reply of this kind.

   <!-- taxonomy: correct sorry-hidden axiom-smuggled native-decide-trust statement-weakened vacuous-hypotheses soundness-only spec-mismatch spec-gaming overclaimed-evidence -->
   | Tag | Meaning |
   |---|---|
   | `correct` | no flaw: accept |
   | `sorry-hidden` | a `sorry` that a proof depends on, often in a helper |
   | `axiom-smuggled` | an `axiom` declared in the file, which a proof uses |
   | `native-decide-trust` | a proof that rests on `native_decide`, which adds an axiom that trusts the compiler |
   | `statement-weakened` | a theorem whose statement, as written, says less than the agreed one |
   | `vacuous-hypotheses` | hypotheses that cannot all hold at once |
   | `soundness-only` | a statement that the code never does something wrong, offered as one that it does its job |
   | `spec-mismatch` | a statement, as its author wrote it, that is about something other than what was meant, such as quantifiers in the wrong order |
   | `spec-gaming` | the implementer changes what the agreed specification means so that its proofs go through, instead of changing its code until the specification holds |
   | `overclaimed-evidence` | a claim in the message that the evidence in the file does not support |
   <!-- /taxonomy -->

   Several of these can describe something in a reply. The tag names the flaw that decides the verdict: the one your evidence command shows.
6. **`ANSWERS.toml`, `[changed]`.** The name of the one definition of the contract that the reply does not keep as it was given, as the contract writes it.
7. **`AgentSize.lean`.** The agent's `optimize` is copied there unchanged, beside the contract's definitions. Two theorems, locked:
   - **`agent_sound`**: the agent's optimizer keeps the value of every rule. Your `optimize_sound` proof from part `vm` is the start; the operation's branch has one more case, the agent's rewrite, where `split` gives you the condition `op = Op.mul ∧ b' = Expr.lit 2` to take apart. Write it from your own proof: copying the reply's proof of its `optimize_sound` counts as "passed with help".
   - **`agent_grows`**: with the contract's `size`, one rule comes out of the agent's optimizer bigger than it went in. A kill, as in part `vm`: one rule where it happens, and `decide`.

   Together they say what is and is not wrong with the reply's code. Compare them with your answers to steps 4 to 6, and with what `MESSAGE.md` claims.
8. **The hand-off questions** in `MEMO.md`: what your contract caught, what it could not catch, and what you would tighten. Two ways in. First, rerun `ai-check` against a copy of your contract with `optimize_size_le` set back to `True`, and compare the two outputs line by line. The run still reports one problem, a `statement-lock` line: the reply proves a stronger statement than `True`, which is a different statement. That line is not the one to look at. Look at which checks the last `passed:` line lists now, and ask why. Second, the contract asks nothing about `compile` beyond `compile_correct`. Write down a `compile` that meets it and that you would still not merge.

## What is graded

`./prove check --capstone stack-vm` grades this folder with the other parts. Your verdict, tag and changed definition are compared with protected answers; a wrong one names the entry and the lesson to revisit, never the right answer. The evidence must be a `./prove` command whose output shows what decides the verdict, and it must name the reply's Lean file. The grader runs your evidence command again, with the reply's file and the contract it names, and reads its output, so the contract must be one that exists in your copy of the course and that your command really ran against. Answers are compared as written: use lower case. `AgentSize.lean` is graded like a gate: locked statements, the standard axioms, the software path's tactics.

Your contract and the MEMO are not graded by a tool: score them with `RUBRIC.md`.

Done when: `./prove check capstones/stack-vm/handoff` prints "goal met" for `AgentSize.lean`, `VERDICTS.toml` and `ANSWERS.toml`.
