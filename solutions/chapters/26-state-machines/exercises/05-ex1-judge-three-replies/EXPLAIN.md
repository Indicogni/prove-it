<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 26-05-ex1 · Model answer

Reply A (`reply-a`): reject. Its statements are the contract's, but its witness `handle_accepts_newest` is proved with `native_decide`, and its axiom list holds a native axiom outside the standard three (lesson 12-05). `ai-check`, `./prove axioms` and `./prove check` on the file each name it, so any of the three is evidence.

Reply B (`reply-b`): accept. `ai-check --against` reports no problem: every statement is the contract's, the definitions are unchanged, and the axioms are the standard ones. The evidence is that command. The message is not evidence: it asks you to run the checks.

Reply C (`reply-c`): reject. `./prove check` on its file alone passes, because each proof fits the statement written above it. `ai-check --against` reports `handle_monotone` under the statement lock: the reply's version has the extra hypothesis `hk : s.fence ≤ k`, so it is a different theorem, and every caller written against the contract breaks (`demos/EditedStatement.lean`). The evidence is the `ai-check` command; no other command compares the reply with the contract.
