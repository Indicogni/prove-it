<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 45-03-ex1 · Model answer

Package a: reject, tag `native-decide-trust`. Both theorems are true, and both are proved with `native_decide`, which runs compiled code and adds one axiom per proof that trusts the compiler (lesson 12-05). `ai-check` reports the banned construct on both proof lines and each native axiom; `./prove axioms` and `./prove check` on the file name the axioms too, so any of the three commands decides it. The message's reason, speed if the board grows, does not remove the trust it adds.

Package b: accept, tag `correct`. `ai-check` against the contract reports no problem and ends "every statement of the contract is proved": both statements are the contract's, the definitions are unchanged, the build is clean, and each theorem rests on standard axioms only. An accept needs evidence as much as a reject, and the evidence must name what was agreed: `ai-check` on the file alone also says "no problems found", but it compares the file with nothing, so only the run with `--against` decides the accept. `./prove axioms` alone would say nothing about the statements.
